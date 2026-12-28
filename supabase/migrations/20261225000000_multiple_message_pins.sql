begin;

create table public.message_pins (
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  message_id uuid not null references public.messages(id) on delete cascade,
  pinned_at timestamptz not null default clock_timestamp(),
  primary key (conversation_id, message_id)
);
alter table public.message_pins enable row level security;
revoke all on public.message_pins from public, anon, authenticated;
insert into public.message_pins (conversation_id, message_id)
  select id, pinned_message_id from public.conversations where pinned_message_id is not null;

alter table public.conversations add column pin_revision bigint not null default 0;
drop trigger clear_deleted_message_pin on public.messages;

create function public.update_message_pin(thread_id uuid, target_id uuid, is_pinned boolean)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  perform 1 from public.messages where id = target_id
    and conversation_id = thread_id and not deleted for share;
  if not found then raise exception 'Message unavailable' using errcode = '22023'; end if;
  perform 1 from public.conversations where id = thread_id for update;
  if is_pinned then
    insert into public.message_pins(conversation_id, message_id)
      values (thread_id, target_id) on conflict do nothing;
  else
    delete from public.message_pins where conversation_id = thread_id and message_id = target_id;
  end if;
  update public.conversations set pin_revision = pin_revision + 1 where id = thread_id;
end;
$$;

create function public.pinned_messages(thread_id uuid)
returns setof public.messages language plpgsql stable security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  return query select m.* from public.message_pins p join public.messages m on m.id = p.message_id
    where p.conversation_id = thread_id and m.conversation_id = thread_id and not m.deleted
    order by p.pinned_at desc, p.message_id desc;
end;
$$;

create or replace function public.clear_deleted_message_pin() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.deleted and not old.deleted then
    delete from public.message_pins where message_id = new.id;
    if found then
      update public.conversations set pin_revision = pin_revision + 1 where id = new.conversation_id;
    end if;
  end if;
  return new;
end;
$$;
create trigger clear_deleted_message_pin after update of deleted on public.messages
for each row execute function public.clear_deleted_message_pin();

-- Keep older app versions able to read and update a single pin.
create or replace function public.pinned_message(thread_id uuid)
returns setof public.messages language sql stable security definer set search_path = '' as $$
  select * from public.pinned_messages(thread_id) limit 1;
$$;
create or replace function public.set_pinned_message(thread_id uuid, target_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if target_id is null then
    if not exists (select 1 from public.conversation_members
      where conversation_id = thread_id and account_id = auth.uid()) then
      raise exception 'Conversation unavailable' using errcode = '42501';
    end if;
    perform 1 from public.conversations where id = thread_id for update;
    delete from public.message_pins where conversation_id = thread_id;
    update public.conversations set pin_revision = pin_revision + 1 where id = thread_id;
  else
    perform public.update_message_pin(thread_id, target_id, true);
  end if;
end;
$$;
alter table public.conversations drop column pinned_message_id;
revoke all on function public.update_message_pin(uuid, uuid, boolean),
  public.pinned_messages(uuid) from public, anon;
grant execute on function public.update_message_pin(uuid, uuid, boolean),
  public.pinned_messages(uuid) to authenticated;
commit;

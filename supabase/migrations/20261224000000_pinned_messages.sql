begin;

alter table public.conversations add column pinned_message_id uuid
  references public.messages(id) on delete set null;

-- One shared pin per conversation. Only current members may read or change it.
create function public.set_pinned_message(thread_id uuid, target_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  if target_id is not null then
    perform 1 from public.messages where id = target_id
      and conversation_id = thread_id and not deleted for share;
    if not found then
      raise exception 'Message unavailable' using errcode = '22023';
    end if;
  end if;
  perform 1 from public.conversations where id = thread_id for update;
  update public.conversations set pinned_message_id = target_id where id = thread_id;
end;
$$;

create function public.pinned_message(thread_id uuid)
returns setof public.messages language plpgsql stable security definer
set search_path = '' as $$
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  return query select m.* from public.messages m
    join public.conversations c on c.pinned_message_id = m.id
    where c.id = thread_id and m.conversation_id = thread_id and not m.deleted;
end;
$$;

create function public.clear_deleted_message_pin() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.deleted and not old.deleted then
    update public.conversations set pinned_message_id = null
      where pinned_message_id = new.id;
  end if;
  return new;
end;
$$;
create trigger clear_deleted_message_pin after update of deleted on public.messages
for each row execute function public.clear_deleted_message_pin();

revoke all on function public.set_pinned_message(uuid, uuid),
  public.pinned_message(uuid), public.clear_deleted_message_pin() from public, anon;
grant execute on function public.set_pinned_message(uuid, uuid),
  public.pinned_message(uuid) to authenticated;

commit;

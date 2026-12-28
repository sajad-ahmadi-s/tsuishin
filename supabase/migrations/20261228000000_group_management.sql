begin;

-- Membership can end while messages and their attachments remain in history.
alter table public.messages
  drop constraint messages_conversation_id_sender_id_fkey,
  add constraint messages_conversation_fkey foreign key (conversation_id)
    references public.conversations(id) on delete cascade,
  add constraint messages_sender_profile_fkey foreign key (sender_id)
    references public.profiles(id) on delete cascade;
alter table public.direct_attachments
  drop constraint direct_attachments_conversation_id_owner_id_fkey,
  add constraint attachments_conversation_fkey foreign key (conversation_id)
    references public.conversations(id) on delete cascade,
  add constraint direct_attachments_owner_profile_fkey foreign key (owner_id)
    references public.profiles(id) on delete cascade;

create function public.require_conversation_sender()
returns trigger language plpgsql security definer set search_path = '' as $$
declare sender uuid;
begin
  if tg_table_name = 'messages' then sender := new.sender_id;
  else sender := new.owner_id; end if;
  perform 1 from public.conversations where id = new.conversation_id for update;
  if not exists (select 1 from public.conversation_members
    where conversation_id = new.conversation_id and account_id = sender)
  then raise exception 'Conversation unavailable' using errcode = '42501'; end if;
  return new;
end;
$$;
revoke all on function public.require_conversation_sender() from public, anon, authenticated;
create trigger require_message_sender before insert on public.messages
  for each row execute function public.require_conversation_sender();
create trigger require_attachment_owner before insert on public.direct_attachments
  for each row execute function public.require_conversation_sender();

create table public.group_admins (
  conversation_id uuid not null,
  account_id uuid not null,
  primary key (conversation_id, account_id),
  foreign key (conversation_id, account_id)
    references public.conversation_members(conversation_id, account_id) on delete cascade
);
alter table public.group_admins enable row level security;
revoke all on public.group_admins from public, anon, authenticated;

create function public.group_members_v2(thread_id uuid)
returns table(account_id uuid, display_name text, avatar_url text, is_owner boolean, is_admin boolean)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.conversations c join public.conversation_members m
    on m.conversation_id = c.id where c.id = thread_id and c.is_group and m.account_id = auth.uid())
  then raise exception 'Group unavailable' using errcode = '42501'; end if;
  return query select p.id, p.display_name, p.avatar_url, p.id = c.group_owner,
    exists (select 1 from public.group_admins a where a.conversation_id = c.id and a.account_id = p.id)
  from public.conversations c join public.conversation_members m on m.conversation_id = c.id
    join public.profiles p on p.id = m.account_id where c.id = thread_id
  order by (p.id = c.group_owner) desc, p.display_name, p.id;
end;
$$;

-- Serialize membership changes on the group row, including ownership transfer.
create function public.manage_group_member(thread_id uuid, target_id uuid, action text)
returns void language plpgsql security definer set search_path = '' as $$
declare actor uuid := auth.uid(); owner_id uuid; actor_admin boolean; target_admin boolean;
begin
  select group_owner into owner_id from public.conversations
    where id = thread_id and is_group for update;
  if actor is null or owner_id is null or not exists (
    select 1 from public.conversation_members where conversation_id = thread_id and account_id = actor
  ) then raise exception 'Group unavailable' using errcode = '42501'; end if;
  select exists(select 1 from public.group_admins where conversation_id = thread_id and account_id = actor)
    into actor_admin;
  select exists(select 1 from public.group_admins where conversation_id = thread_id and account_id = target_id)
    into target_admin;
  if action = 'leave' then
    if actor = owner_id then raise exception 'Transfer ownership first' using errcode = '22023'; end if;
    delete from public.conversation_members where conversation_id = thread_id and account_id = actor;
  elsif action = 'add' then
    if actor <> owner_id and not actor_admin then raise exception 'Forbidden' using errcode = '42501'; end if;
    if target_id is null or not exists(select 1 from public.profiles where id = target_id)
      or (select count(*) from public.conversation_members where conversation_id = thread_id) >= 100
    then raise exception 'Invalid member' using errcode = '22023'; end if;
    insert into public.conversation_members(conversation_id, account_id) values(thread_id, target_id)
      on conflict do nothing;
  elsif action = 'remove' then
    if target_id = owner_id or (actor <> owner_id and (not actor_admin or target_admin)) then
      raise exception 'Forbidden' using errcode = '42501'; end if;
    delete from public.conversation_members where conversation_id = thread_id and account_id = target_id;
  elsif action in ('promote', 'demote', 'transfer') then
    if actor <> owner_id or target_id = owner_id or not exists (
      select 1 from public.conversation_members where conversation_id = thread_id and account_id = target_id
    ) then raise exception 'Forbidden' using errcode = '42501'; end if;
    if action = 'promote' then
      insert into public.group_admins values(thread_id, target_id) on conflict do nothing;
    elsif action = 'demote' then
      delete from public.group_admins where conversation_id = thread_id and account_id = target_id;
    else
      update public.conversations set group_owner = target_id where id = thread_id;
      delete from public.group_admins where conversation_id = thread_id and account_id = target_id;
      insert into public.group_admins values(thread_id, actor) on conflict do nothing;
    end if;
  else raise exception 'Invalid action' using errcode = '22023';
  end if;
  -- Notify existing members through the conversation subscription.
  update public.conversations set group_name = group_name where id = thread_id;
end;
$$;

revoke all on function public.group_members_v2(uuid), public.manage_group_member(uuid, uuid, text)
  from public, anon, authenticated;
grant execute on function public.group_members_v2(uuid), public.manage_group_member(uuid, uuid, text)
  to authenticated;
commit;

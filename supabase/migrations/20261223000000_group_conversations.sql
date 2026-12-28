begin;

alter table public.conversations
  alter column participant_low drop not null,
  alter column participant_high drop not null,
  add column is_group boolean not null default false,
  add column group_name text,
  add column group_photo text,
  add column group_owner uuid references public.profiles(id),
  add constraint conversation_kind check (
    (not is_group and participant_low is not null and participant_high is not null
      and group_name is null and group_owner is null and group_photo is null)
    or (is_group and participant_low is null and participant_high is null
      and group_owner is not null and group_name is not null
      and char_length(btrim(group_name)) between 1 and 80)
  );

create policy group_conversations on public.conversations for select to authenticated
using (is_group and exists (
  select 1 from public.conversation_members m
  where m.conversation_id = conversations.id and m.account_id = (select auth.uid())
));

-- A group message is read when every other current member has read it.
create or replace function public.direct_peer_read(thread_id uuid) returns bigint
language plpgsql security definer set search_path = '' as $$
declare result bigint;
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  if (select is_group from public.conversations where id = thread_id) then
    select min(read_sequence) into result from public.conversation_members
      where conversation_id = thread_id and account_id <> auth.uid();
  else
    select max(read_sequence) into result from public.conversation_members
      where conversation_id = thread_id and account_id <> auth.uid();
  end if;
  return coalesce(result, 0);
end;
$$;

create function public.create_group(group_title text, member_ids uuid[])
returns uuid language plpgsql security definer set search_path = '' as $$
declare actor uuid := auth.uid(); result uuid;
begin
  if actor is null or not exists (select 1 from public.profiles where id = actor)
    or group_title is null or char_length(btrim(group_title)) not between 1 and 80
    or member_ids is null or cardinality(member_ids) not between 1 and 99
    or exists (select 1 from unnest(member_ids) as u(id)
      where u.id is null or u.id = actor or not exists (select 1 from public.profiles p where p.id = u.id))
    or (select count(distinct u.id) from unnest(member_ids) as u(id)) <> cardinality(member_ids)
  then raise exception 'Invalid group' using errcode = '22023'; end if;
  insert into public.conversations(is_group, group_name, group_owner)
    values (true, btrim(group_title), actor) returning id into result;
  insert into public.conversation_members(conversation_id, account_id)
    select result, id from unnest(array_append(member_ids, actor)) id;
  return result;
end;
$$;

create function public.group_inbox()
returns table(id uuid, display_name text, avatar_url text, preview text,
  activity_at timestamptz, unread_count bigint)
language sql stable security invoker set search_path = '' as $$
  select c.id, c.group_name, c.group_photo, last_message.body, c.activity_at,
    (select count(*) from public.messages m where m.conversation_id = c.id
      and m.sequence > member.read_sequence and m.sender_id <> (select auth.uid())
      and not m.deleted)
  from public.conversations c
  join public.conversation_members member on member.conversation_id = c.id
    and member.account_id = (select auth.uid())
  left join lateral (select case when deleted then '' else body end as body
    from public.messages where conversation_id = c.id order by sequence desc limit 1
  ) last_message on true
  where c.is_group order by c.activity_at desc, c.id desc;
$$;

create function public.group_details(thread_id uuid)
returns table(account_id uuid, display_name text, avatar_url text, is_owner boolean)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.conversations c
    join public.conversation_members m on m.conversation_id = c.id
    where c.id = thread_id and c.is_group and m.account_id = auth.uid())
  then raise exception 'Group unavailable' using errcode = '42501'; end if;
  return query select p.id, p.display_name, p.avatar_url, p.id = c.group_owner
    from public.conversation_members m join public.profiles p on p.id = m.account_id
    join public.conversations c on c.id = m.conversation_id
    where c.id = thread_id order by (p.id = c.group_owner) desc, p.display_name, p.id;
end;
$$;

create function public.update_group(thread_id uuid, group_title text, new_members uuid[])
returns void language plpgsql security definer set search_path = '' as $$
begin
  perform 1 from public.conversations where id = thread_id and is_group
    and group_owner = auth.uid() for update;
  if not found then raise exception 'Group unavailable' using errcode = '42501'; end if;
  if group_title is null or char_length(btrim(group_title)) not between 1 and 80
    or new_members is null or cardinality(new_members) > 99
    or exists (select 1 from unnest(new_members) as u(id) where u.id is null
      or not exists (select 1 from public.profiles p where p.id = u.id))
    or (select count(*) from public.conversation_members where conversation_id = thread_id)
      + (select count(distinct u.id) from unnest(new_members) as u(id) where not exists
        (select 1 from public.conversation_members m where m.conversation_id = thread_id and m.account_id = u.id)) > 100
  then raise exception 'Invalid group update' using errcode = '22023'; end if;
  update public.conversations set group_name = btrim(group_title) where id = thread_id;
  insert into public.conversation_members(conversation_id, account_id)
    select thread_id, id from (select distinct unnest(new_members) as id) chosen
    on conflict do nothing;
end;
$$;

insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values ('group-photos', 'group-photos', false, 5242880,
  array['image/jpeg','image/png','image/webp']);

create function public.can_edit_group_photo(path text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.conversations c where c.is_group
    and c.id::text = split_part(path, '/', 1) and c.group_owner = auth.uid()
    and split_part(path, '/', 2) <> '' and array_length(string_to_array(path, '/'), 1) = 2);
$$;

create policy group_photo_upload on storage.objects for insert to authenticated
with check (bucket_id = 'group-photos' and public.can_edit_group_photo(name));
create policy group_photo_delete on storage.objects for delete to authenticated
using (bucket_id = 'group-photos' and public.can_edit_group_photo(name));
create policy group_photo_read on storage.objects for select to authenticated
using (bucket_id = 'group-photos' and (public.can_edit_group_photo(name) or exists (
  select 1 from public.conversations c where c.group_photo = 'storage://group-photos/' || name
    and exists (select 1 from public.conversation_members m
      where m.conversation_id = c.id and m.account_id = (select auth.uid()))
)));

create function public.set_group_photo(thread_id uuid, object_path text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.conversations where id = thread_id
    and is_group and group_owner = auth.uid())
  then raise exception 'Group unavailable' using errcode = '42501'; end if;
  if object_path is not null and (
    not public.can_edit_group_photo(object_path)
    or split_part(object_path, '/', 1) <> thread_id::text
    or not exists (select 1 from storage.objects where bucket_id = 'group-photos' and name = object_path)
  ) then raise exception 'Invalid group photo' using errcode = '22023'; end if;
  update public.conversations set group_photo = case when object_path is null then null
    else 'storage://group-photos/' || object_path end where id = thread_id;
end;
$$;

revoke execute on function public.create_group(text, uuid[]), public.group_inbox(),
  public.group_details(uuid), public.update_group(uuid, text, uuid[]),
  public.can_edit_group_photo(text), public.set_group_photo(uuid, text)
  from public, anon, authenticated;
grant execute on function public.create_group(text, uuid[]), public.group_inbox(),
  public.group_details(uuid), public.update_group(uuid, text, uuid[]),
  public.can_edit_group_photo(text), public.set_group_photo(uuid, text) to authenticated;
commit;

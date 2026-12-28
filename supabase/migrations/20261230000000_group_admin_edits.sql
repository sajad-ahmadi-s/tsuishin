begin;

-- Called only by the group RPCs and the storage path check below.
create function public.can_edit_group_details(thread_id uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.conversations c
    join public.conversation_members m on m.conversation_id = c.id
    where c.id = thread_id and c.is_group and m.account_id = auth.uid()
      and (c.group_owner = m.account_id or exists (
        select 1 from public.group_admins a
        where a.conversation_id = c.id and a.account_id = m.account_id
      ))
  );
$$;
revoke all on function public.can_edit_group_details(uuid) from public, anon, authenticated;

-- Existing group-photos storage policies call this function.
create or replace function public.can_edit_group_photo(path text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.conversations c
    where c.id::text = split_part(path, '/', 1)
      and split_part(path, '/', 2) <> ''
      and array_length(string_to_array(path, '/'), 1) = 2
      and public.can_edit_group_details(c.id)
  );
$$;

create or replace function public.update_group(thread_id uuid, group_title text, new_members uuid[])
returns void language plpgsql security definer set search_path = '' as $$
declare owner_id uuid;
begin
  select group_owner into owner_id from public.conversations
    where id = thread_id and is_group for update;
  -- Only owners may add members through the legacy combined update.
  if not found or not public.can_edit_group_details(thread_id)
    or (owner_id <> auth.uid() and cardinality(new_members) > 0)
  then raise exception 'Group unavailable' using errcode = '42501'; end if;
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

create or replace function public.set_group_photo(thread_id uuid, object_path text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform 1 from public.conversations where id = thread_id and is_group for update;
  if not found or not public.can_edit_group_details(thread_id)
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

commit;

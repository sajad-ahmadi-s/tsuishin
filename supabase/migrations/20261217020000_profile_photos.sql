begin;

insert into storage.buckets(id, name, public, file_size_limit, allowed_mime_types)
values ('profile-photos', 'profile-photos', false, 5242880,
  array['image/jpeg','image/png','image/webp']);

create policy profile_photo_upload on storage.objects for insert to authenticated
  with check (bucket_id = 'profile-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy profile_photo_read on storage.objects for select to authenticated
  using (bucket_id = 'profile-photos' and (
    (storage.foldername(name))[1] = (select auth.uid())::text
    or exists (select 1 from public.profiles
      where avatar_url = 'storage://profile-photos/' || name)
  ));

create policy profile_photo_delete on storage.objects for delete to authenticated
  using (bucket_id = 'profile-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text);

create function public.set_profile_photo(object_path text) returns void
language plpgsql security definer set search_path = ''
as $$
declare
  actor uuid := auth.uid();
begin
  if actor is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if object_path is not null and (
    split_part(object_path, '/', 1) <> actor::text
    or not exists (select 1 from storage.objects
      where bucket_id = 'profile-photos' and name = object_path)
  ) then
    raise exception 'Invalid profile photo' using errcode = '42501';
  end if;
  update public.profiles set avatar_url = case when object_path is null then null
    else 'storage://profile-photos/' || object_path end where id = actor;
  if not found then
    raise exception 'Profile unavailable' using errcode = 'P0002';
  end if;
end;
$$;
revoke execute on function public.set_profile_photo(text) from public, anon, authenticated;
grant execute on function public.set_profile_photo(text) to authenticated;

commit;

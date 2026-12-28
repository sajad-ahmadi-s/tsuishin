-- Synthetic authorization checks. All rows are rolled back.
begin;
-- Simulate the Storage API's deletion setting for synthetic metadata only.
-- Row-level security stays enabled and all fixture changes are rolled back.
set local storage.allow_delete_query = 'true';

insert into auth.users(id) values
  ('f0000000-0000-4000-8000-000000000001'),
  ('f0000000-0000-4000-8000-000000000002');
insert into public.profiles(id, display_name) values
  ('f0000000-0000-4000-8000-000000000001', 'Photo policy fixture A'),
  ('f0000000-0000-4000-8000-000000000002', 'Photo policy fixture B');

do $$
begin
  if not exists (select 1 from storage.buckets where id = 'profile-photos'
    and not public and file_size_limit = 5242880
    and allowed_mime_types = array['image/jpeg','image/png','image/webp']) then
    raise exception 'Private photo bucket restrictions are missing';
  end if;
end;
$$;

set local role authenticated;
select set_config('request.jwt.claim.sub', 'f0000000-0000-4000-8000-000000000001', true);

insert into storage.objects(bucket_id, name)
  values ('profile-photos', 'f0000000-0000-4000-8000-000000000001/fixture.png');

do $$
begin
  begin
    insert into storage.objects(bucket_id, name)
      values ('profile-photos', 'f0000000-0000-4000-8000-000000000002/forbidden.png');
    raise exception 'Cross-account upload was allowed';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.profiles set avatar_url = 'https://example.invalid/forbidden';
    raise exception 'Unvalidated direct photo updates were allowed';
  exception when insufficient_privilege then null;
  end;
end;
$$;
select public.set_profile_photo('f0000000-0000-4000-8000-000000000001/fixture.png');

select set_config('request.jwt.claim.sub', 'f0000000-0000-4000-8000-000000000002', true);
do $$
declare
  removed integer;
begin
  if not exists (select 1 from storage.objects where bucket_id = 'profile-photos'
      and name = 'f0000000-0000-4000-8000-000000000001/fixture.png') then
    raise exception 'Current profile photo is unavailable to signed-in directory users';
  end if;
  begin
    perform public.set_profile_photo('f0000000-0000-4000-8000-000000000001/fixture.png');
    raise exception 'Cross-account photo assignment was allowed';
  exception when insufficient_privilege then null;
  end;
  delete from storage.objects where bucket_id = 'profile-photos'
    and name = 'f0000000-0000-4000-8000-000000000001/fixture.png';
  get diagnostics removed = row_count;
  if removed <> 0 then raise exception 'Cross-account photo deletion was allowed'; end if;
end;
$$;

select set_config('request.jwt.claim.sub', 'f0000000-0000-4000-8000-000000000001', true);
select public.set_profile_photo(null);

select set_config('request.jwt.claim.sub', 'f0000000-0000-4000-8000-000000000002', true);
do $$
begin
  if exists (select 1 from storage.objects where bucket_id = 'profile-photos'
    and name = 'f0000000-0000-4000-8000-000000000001/fixture.png') then
    raise exception 'Removed profile photo is still readable by another account';
  end if;
end;
$$;

select set_config('request.jwt.claim.sub', 'f0000000-0000-4000-8000-000000000001', true);
delete from storage.objects where bucket_id = 'profile-photos'
  and name = 'f0000000-0000-4000-8000-000000000001/fixture.png';

reset role;
rollback;
select 'Profile photo authorization checks passed' as result;

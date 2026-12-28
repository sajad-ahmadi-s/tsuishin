-- Synthetic fixtures only. All changes are rolled back.
begin;
insert into auth.users(id, email) values
 ('f4300000-0000-4000-8000-000000000001', 'owner@example.test'),
 ('f4300000-0000-4000-8000-000000000002', 'viewer@example.test');
insert into public.profiles(id, display_name) values
 ('f4300000-0000-4000-8000-000000000001', 'Owner'),
 ('f4300000-0000-4000-8000-000000000002', 'Viewer');
set local role authenticated;
select set_config('request.jwt.claim.sub','f4300000-0000-4000-8000-000000000001',true);
select public.save_profile_details(date '1995-05-01', 'Hello', false, false, false);
do $$ begin
  if not exists (select 1 from public.read_profile_details(
    'f4300000-0000-4000-8000-000000000001')
    where email = 'owner@example.test' and birth_date = date '1995-05-01' and bio = 'Hello') then
    raise exception 'Owner cannot read own details';
  end if;
  begin
    perform public.save_profile_details(current_date + 1, null, false, false, false);
    raise exception 'Future birthday accepted';
  exception when invalid_parameter_value then null; end;
end $$;
select set_config('request.jwt.claim.sub','f4300000-0000-4000-8000-000000000002',true);
do $$ begin
  if not exists (select 1 from public.read_profile_details(
    'f4300000-0000-4000-8000-000000000001')
    where email is null and birth_date is null and bio is null) then
    raise exception 'Private details exposed';
  end if;
  begin
    perform 1 from public.profile_details;
    raise exception 'Direct table access allowed';
  exception when insufficient_privilege then null; end;
end $$;
select set_config('request.jwt.claim.sub','f4300000-0000-4000-8000-000000000001',true);
select public.save_profile_details(date '1995-05-01', 'Hello', false, true, true);
select set_config('request.jwt.claim.sub','f4300000-0000-4000-8000-000000000002',true);
do $$ begin
  if not exists (select 1 from public.read_profile_details(
    'f4300000-0000-4000-8000-000000000001')
    where email is null and birth_date = date '1995-05-01' and bio = 'Hello'
      and not share_birth_date and not share_bio) then
    raise exception 'Selective sharing failed';
  end if;
end $$;
rollback;
select 'Profile privacy checks passed' as result;

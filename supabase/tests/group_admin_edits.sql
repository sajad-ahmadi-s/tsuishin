-- Group editing follows current membership, including after demotion.
begin;
insert into auth.users(id) values
 ('f6800000-0000-4000-8000-000000000001'),
 ('f6800000-0000-4000-8000-000000000002'),
 ('f6800000-0000-4000-8000-000000000003'),
 ('f6800000-0000-4000-8000-000000000004');
insert into public.profiles(id, display_name) values
 ('f6800000-0000-4000-8000-000000000001', 'Owner'),
 ('f6800000-0000-4000-8000-000000000002', 'Admin'),
 ('f6800000-0000-4000-8000-000000000003', 'Member'),
 ('f6800000-0000-4000-8000-000000000004', 'Outsider');
set local role authenticated;
select set_config('request.jwt.claim.sub', 'f6800000-0000-4000-8000-000000000001', true);
select set_config('fixture.group', public.create_group('Study', array[
 'f6800000-0000-4000-8000-000000000002'::uuid,
 'f6800000-0000-4000-8000-000000000003'::uuid])::text, true);
select public.manage_group_member(current_setting('fixture.group')::uuid,
 'f6800000-0000-4000-8000-000000000002', 'promote');

select public.update_group(current_setting('fixture.group')::uuid, 'Owner edit', '{}');
select set_config('request.jwt.claim.sub', 'f6800000-0000-4000-8000-000000000002', true);
do $$
declare gid uuid := current_setting('fixture.group')::uuid;
begin
  perform public.update_group(gid, 'Admin edit', '{}');
  if not exists (select 1 from public.conversations where id = gid and group_name = 'Admin edit')
    then raise exception 'Rename failed'; end if;
  if not public.can_edit_group_photo(gid::text || '/photo.jpg')
    or public.can_edit_group_photo(gid::text || '/nested/photo.jpg')
    or public.can_edit_group_photo(gen_random_uuid()::text || '/photo.jpg')
    then raise exception 'Incorrect photo permission'; end if;
  perform public.set_group_photo(gid, null);
  begin
    perform public.update_group(gid, 'Mixed edit', array['f6800000-0000-4000-8000-000000000004'::uuid]);
    raise exception 'Admin added members through combined update';
  exception when insufficient_privilege then null; end;
end;
$$;
select set_config('request.jwt.claim.sub', 'f6800000-0000-4000-8000-000000000001', true);
select public.manage_group_member(current_setting('fixture.group')::uuid,
 'f6800000-0000-4000-8000-000000000002', 'demote');
do $$
declare gid uuid := current_setting('fixture.group')::uuid;
begin
  for i in 2..4 loop
    perform set_config('request.jwt.claim.sub', 'f6800000-0000-4000-8000-00000000000' || i, true);
    if public.can_edit_group_photo(gid::text || '/photo.jpg')
      then raise exception 'Unauthorized upload'; end if;
    begin
      perform public.update_group(gid, 'Forbidden', '{}');
      raise exception 'Unauthorized rename';
    exception when insufficient_privilege then null; end;
    begin
      perform public.set_group_photo(gid, null);
      raise exception 'Unauthorized removal';
    exception when insufficient_privilege then null; end;
  end loop;
end;
$$;
rollback;

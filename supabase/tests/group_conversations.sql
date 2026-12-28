-- Synthetic group authorization and shared-timeline checks, always rolled back.
begin;
insert into auth.users(id) values
 ('f6000000-0000-4000-8000-000000000001'),
 ('f6000000-0000-4000-8000-000000000002'),
 ('f6000000-0000-4000-8000-000000000003'),
 ('f6000000-0000-4000-8000-000000000004');
insert into public.profiles(id, display_name) values
 ('f6000000-0000-4000-8000-000000000001', 'Group owner'),
 ('f6000000-0000-4000-8000-000000000002', 'Group member'),
 ('f6000000-0000-4000-8000-000000000003', 'New member'),
 ('f6000000-0000-4000-8000-000000000004', 'Outsider');
set local role authenticated;
select set_config('request.jwt.claim.sub', 'f6000000-0000-4000-8000-000000000001', true);
select set_config('fixture.group', public.create_group('Study', array[
 'f6000000-0000-4000-8000-000000000002'::uuid])::text, true);
select public.send_direct(current_setting('fixture.group')::uuid,
 'f6100000-0000-4000-8000-000000000001', 'Hello group');
do $$
begin
  if not exists (select 1 from public.group_inbox() where id = current_setting('fixture.group')::uuid)
    or exists (select 1 from public.direct_inbox() where id = current_setting('fixture.group')::uuid)
  then raise exception 'Group inbox classification failed'; end if;
end; $$;
select set_config('request.jwt.claim.sub', 'f6000000-0000-4000-8000-000000000002', true);
do $$
begin
  if not exists (select 1 from public.group_inbox()
    where id = current_setting('fixture.group')::uuid and unread_count = 1)
  then raise exception 'Group unread count failed'; end if;
  begin
    perform public.update_group(current_setting('fixture.group')::uuid, 'Forbidden', array[]::uuid[]);
    raise exception 'Member edited group';
  exception when insufficient_privilege then null; end;
end; $$;
select set_config('request.jwt.claim.sub', 'f6000000-0000-4000-8000-000000000001', true);
select public.update_group(current_setting('fixture.group')::uuid, 'Renamed',
 array['f6000000-0000-4000-8000-000000000003'::uuid]);
select set_config('request.jwt.claim.sub', 'f6000000-0000-4000-8000-000000000003', true);
do $$
begin
  if (select count(*) from public.group_details(current_setting('fixture.group')::uuid)) <> 3
  then raise exception 'Added member cannot see group'; end if;
end; $$;
select set_config('request.jwt.claim.sub', 'f6000000-0000-4000-8000-000000000004', true);
do $$
begin
  if exists (select 1 from public.group_inbox() where id = current_setting('fixture.group')::uuid)
    or exists (select 1 from public.messages where conversation_id = current_setting('fixture.group')::uuid)
  then raise exception 'Outsider can read group'; end if;
  begin
    perform public.send_direct(current_setting('fixture.group')::uuid,
      'f6100000-0000-4000-8000-000000000002', 'Forbidden');
    raise exception 'Outsider can send to group';
  exception when insufficient_privilege then null; end;
  begin
    perform public.group_details(current_setting('fixture.group')::uuid);
    raise exception 'Outsider can read group details';
  exception when insufficient_privilege then null; end;
end; $$;
reset role;
rollback;

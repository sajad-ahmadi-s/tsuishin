-- Synthetic membership and history checks, always rolled back.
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
do $$ begin
  begin
    perform public.manage_group_member(current_setting('fixture.group')::uuid,
      'f6800000-0000-4000-8000-000000000001', 'leave');
    raise exception 'Owner left without transfer';
  exception when invalid_parameter_value then null; end;
end $$;
select set_config('request.jwt.claim.sub', 'f6800000-0000-4000-8000-000000000003', true);
select public.send_direct(current_setting('fixture.group')::uuid,
 'f6810000-0000-4000-8000-000000000001', 'Keep this history');
do $$ begin
  begin
    perform public.manage_group_member(current_setting('fixture.group')::uuid,
      'f6800000-0000-4000-8000-000000000002', 'remove');
    raise exception 'Member removed admin';
  exception when insufficient_privilege then null; end;
end $$;
select set_config('request.jwt.claim.sub', 'f6800000-0000-4000-8000-000000000002', true);
select public.manage_group_member(current_setting('fixture.group')::uuid,
 'f6800000-0000-4000-8000-000000000003', 'remove');
select public.manage_group_member(current_setting('fixture.group')::uuid,
 'f6800000-0000-4000-8000-000000000004', 'add');
do $$ begin
  if not exists(select 1 from public.messages where id = 'f6810000-0000-4000-8000-000000000001')
    then raise exception 'Removed member history was lost'; end if;
  begin
    perform public.manage_group_member(current_setting('fixture.group')::uuid,
      'f6800000-0000-4000-8000-000000000004', 'transfer');
    raise exception 'Admin transferred ownership';
  exception when insufficient_privilege then null; end;
end $$;
select set_config('request.jwt.claim.sub', 'f6800000-0000-4000-8000-000000000003', true);
do $$ begin
  if exists(select 1 from public.messages where conversation_id = current_setting('fixture.group')::uuid)
    then raise exception 'Removed member can read'; end if;
  begin
    perform public.send_direct(current_setting('fixture.group')::uuid,
      'f6810000-0000-4000-8000-000000000002', 'Forbidden');
    raise exception 'Removed member can send';
  exception when insufficient_privilege then null; end;
end $$;
select set_config('request.jwt.claim.sub', 'f6800000-0000-4000-8000-000000000001', true);
select public.manage_group_member(current_setting('fixture.group')::uuid,
 'f6800000-0000-4000-8000-000000000004', 'transfer');
select public.manage_group_member(current_setting('fixture.group')::uuid,
 'f6800000-0000-4000-8000-000000000001', 'leave');
select set_config('request.jwt.claim.sub', 'f6800000-0000-4000-8000-000000000004', true);
do $$ begin
  if not exists(select 1 from public.group_members_v2(current_setting('fixture.group')::uuid)
    where account_id = auth.uid() and is_owner) then raise exception 'Transfer failed'; end if;
end $$;
reset role;
rollback;

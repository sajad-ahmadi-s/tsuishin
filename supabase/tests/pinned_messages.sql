-- Synthetic authorization checks. All changes are rolled back.
begin;
insert into auth.users(id) values
 ('f7000000-0000-4000-8000-000000000001'),
 ('f7000000-0000-4000-8000-000000000002'),
 ('f7000000-0000-4000-8000-000000000003');
insert into public.profiles(id, display_name) values
 ('f7000000-0000-4000-8000-000000000001', 'Pin owner'),
 ('f7000000-0000-4000-8000-000000000002', 'Pin member'),
 ('f7000000-0000-4000-8000-000000000003', 'Pin outsider');
set local role authenticated;
select set_config('request.jwt.claim.sub', 'f7000000-0000-4000-8000-000000000001', true);
select set_config('fixture.thread', public.open_direct('f7000000-0000-4000-8000-000000000002')::text, true);
select public.send_direct(current_setting('fixture.thread')::uuid,
 'f7100000-0000-4000-8000-000000000001', 'Pinned text');
select public.set_pinned_message(current_setting('fixture.thread')::uuid,
 'f7100000-0000-4000-8000-000000000001');
select set_config('request.jwt.claim.sub', 'f7000000-0000-4000-8000-000000000002', true);
do $$ begin
  if not exists (select 1 from public.pinned_message(current_setting('fixture.thread')::uuid)
    where id = 'f7100000-0000-4000-8000-000000000001') then
    raise exception 'Member cannot read pin';
  end if;
  begin
    perform public.set_pinned_message(current_setting('fixture.thread')::uuid,
      'f7100000-0000-4000-8000-000000000099');
    raise exception 'Invalid message accepted';
  exception when invalid_parameter_value then null; end;
end $$;
select set_config('request.jwt.claim.sub', 'f7000000-0000-4000-8000-000000000003', true);
do $$ begin
  begin
    perform public.pinned_message(current_setting('fixture.thread')::uuid);
    raise exception 'Outsider read accepted';
  exception when insufficient_privilege then null; end;
  begin
    perform public.set_pinned_message(current_setting('fixture.thread')::uuid, null);
    raise exception 'Outsider write accepted';
  exception when insufficient_privilege then null; end;
end $$;
select set_config('request.jwt.claim.sub', 'f7000000-0000-4000-8000-000000000001', true);
select public.delete_direct_message(current_setting('fixture.thread')::uuid,
 'f7100000-0000-4000-8000-000000000001');
do $$ begin
  if exists (select 1 from public.pinned_message(current_setting('fixture.thread')::uuid)) then
    raise exception 'Deleted message remains pinned';
  end if;
end $$;
rollback;

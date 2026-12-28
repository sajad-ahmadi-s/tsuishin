-- Synthetic membership and multi-pin checks, rolled back.
begin;
insert into auth.users(id) values
 ('f8000000-0000-4000-8000-000000000001'),
 ('f8000000-0000-4000-8000-000000000002'),
 ('f8000000-0000-4000-8000-000000000003');
insert into public.profiles(id, display_name) values
 ('f8000000-0000-4000-8000-000000000001', 'Pin owner'),
 ('f8000000-0000-4000-8000-000000000002', 'Pin member'),
 ('f8000000-0000-4000-8000-000000000003', 'Pin outsider');
set local role authenticated;
select set_config('request.jwt.claim.sub', 'f8000000-0000-4000-8000-000000000001', true);
select set_config('fixture.thread', public.open_direct('f8000000-0000-4000-8000-000000000002')::text, true);
select public.send_direct(current_setting('fixture.thread')::uuid, 'f8100000-0000-4000-8000-000000000001', 'First');
select public.send_direct(current_setting('fixture.thread')::uuid, 'f8100000-0000-4000-8000-000000000002', 'Second');
select public.update_message_pin(current_setting('fixture.thread')::uuid, 'f8100000-0000-4000-8000-000000000001', true);
select public.update_message_pin(current_setting('fixture.thread')::uuid, 'f8100000-0000-4000-8000-000000000002', true);
select set_config('request.jwt.claim.sub', 'f8000000-0000-4000-8000-000000000002', true);
do $$ begin
  if (select count(*) from public.pinned_messages(current_setting('fixture.thread')::uuid)) <> 2 then
    raise exception 'Expected two pins';
  end if;
  perform public.update_message_pin(current_setting('fixture.thread')::uuid, 'f8100000-0000-4000-8000-000000000001', false);
  if (select count(*) from public.pinned_messages(current_setting('fixture.thread')::uuid)) <> 1 then
    raise exception 'Expected one pin';
  end if;
end $$;
select set_config('request.jwt.claim.sub', 'f8000000-0000-4000-8000-000000000003', true);
do $$ begin
  begin
    perform public.update_message_pin(current_setting('fixture.thread')::uuid, 'f8100000-0000-4000-8000-000000000001', true);
    raise exception 'Outsider write accepted';
  exception when insufficient_privilege then null; end;
  begin
    perform public.pinned_messages(current_setting('fixture.thread')::uuid);
    raise exception 'Outsider read accepted';
  exception when insufficient_privilege then null; end;
end $$;
select set_config('request.jwt.claim.sub', 'f8000000-0000-4000-8000-000000000001', true);
select public.delete_direct_message(current_setting('fixture.thread')::uuid, 'f8100000-0000-4000-8000-000000000002');
do $$ begin
  if exists (select 1 from public.pinned_messages(current_setting('fixture.thread')::uuid)) then
    raise exception 'Deleted pin remains';
  end if;
end $$;
rollback;

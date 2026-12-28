-- All synthetic rows and messages are rolled back.
begin;
insert into auth.users(id) values
 ('f1000000-0000-4000-8000-000000000001'),
 ('f1000000-0000-4000-8000-000000000002'),
 ('f1000000-0000-4000-8000-000000000003');
insert into public.profiles(id, display_name) values
 ('f1000000-0000-4000-8000-000000000001', 'Reply fixture A'),
 ('f1000000-0000-4000-8000-000000000002', 'Reply fixture B'),
 ('f1000000-0000-4000-8000-000000000003', 'Reply fixture outsider');

do $$
begin
  if has_function_privilege('anon', 'public.send_direct_reply(uuid,uuid,text,uuid)', 'execute') then
    raise exception 'Anonymous reply sending is allowed';
  end if;
end;
$$;

set local role authenticated;
select set_config('request.jwt.claim.sub', 'f1000000-0000-4000-8000-000000000001', true);
select set_config('fixture.thread', public.open_direct('f1000000-0000-4000-8000-000000000002')::text, true);
select set_config('fixture.other_thread', public.open_direct('f1000000-0000-4000-8000-000000000003')::text, true);
select public.send_direct(current_setting('fixture.thread')::uuid,
 'f2000000-0000-4000-8000-000000000001', repeat('追', 200));
select public.send_direct(current_setting('fixture.other_thread')::uuid,
 'f2000000-0000-4000-8000-000000000002', 'Private target');

select set_config('request.jwt.claim.sub', 'f1000000-0000-4000-8000-000000000002', true);
do $$
declare
  first_reply public.messages;
  retried public.messages;
begin
  first_reply := public.send_direct_reply(current_setting('fixture.thread')::uuid,
    'f2000000-0000-4000-8000-000000000003', 'Reply',
    'f2000000-0000-4000-8000-000000000001');
  if first_reply.reply_to_id <> 'f2000000-0000-4000-8000-000000000001'
    or first_reply.reply_sender_id <> 'f1000000-0000-4000-8000-000000000001'
    or char_length(first_reply.reply_body) <> 160 then
    raise exception 'Reply metadata is incorrect';
  end if;
  retried := public.send_direct_reply(current_setting('fixture.thread')::uuid,
    'f2000000-0000-4000-8000-000000000003', 'Reply',
    'f2000000-0000-4000-8000-000000000001');
  if retried.sequence <> first_reply.sequence then
    raise exception 'Retry created another message';
  end if;
  begin
    perform public.send_direct_reply(current_setting('fixture.thread')::uuid,
      'f2000000-0000-4000-8000-000000000004', 'Forbidden',
      'f2000000-0000-4000-8000-000000000002');
    raise exception 'Cross-conversation reply was allowed';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.send_direct(current_setting('fixture.thread')::uuid,
      'f2000000-0000-4000-8000-000000000003', 'Reply');
    raise exception 'Retry changed the reply target';
  exception when unique_violation then null;
  end;
  begin
    perform public.send_direct_reply(current_setting('fixture.thread')::uuid,
      'f2000000-0000-4000-8000-000000000003', 'Changed',
      'f2000000-0000-4000-8000-000000000001');
    raise exception 'Retry changed the message body';
  exception when unique_violation then null;
  end;
end;
$$;

select set_config('request.jwt.claim.sub', 'f1000000-0000-4000-8000-000000000003', true);
do $$
begin
  begin
    perform public.send_direct_reply(current_setting('fixture.thread')::uuid,
      'f2000000-0000-4000-8000-000000000005', 'Forbidden',
      'f2000000-0000-4000-8000-000000000001');
    raise exception 'Outsider reply was allowed';
  exception when insufficient_privilege then null;
  end;
end;
$$;
reset role;
rollback;
select 'Reply authorization and idempotency checks passed' as result;

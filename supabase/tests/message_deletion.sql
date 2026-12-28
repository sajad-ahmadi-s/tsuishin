-- Synthetic fixtures only. Every change is rolled back.
begin;
insert into auth.users(id) values
 ('f5000000-0000-4000-8000-000000000001'),
 ('f5000000-0000-4000-8000-000000000002'),
 ('f5000000-0000-4000-8000-000000000003');
insert into public.profiles(id,display_name) values
 ('f5000000-0000-4000-8000-000000000001','Deletion fixture A'),
 ('f5000000-0000-4000-8000-000000000002','Deletion fixture B'),
 ('f5000000-0000-4000-8000-000000000003','Deletion fixture outsider');
do $$ begin
  if has_function_privilege('anon','public.delete_direct_message(uuid,uuid)','execute') then
    raise exception 'Anonymous deletion allowed';
  end if;
end; $$;
set local role authenticated;
select set_config('request.jwt.claim.sub','f5000000-0000-4000-8000-000000000001',true);
select set_config('fixture.thread',public.open_direct('f5000000-0000-4000-8000-000000000002')::text,true);
select set_config('fixture.other',public.open_direct('f5000000-0000-4000-8000-000000000003')::text,true);
select public.send_direct(current_setting('fixture.thread')::uuid,
 'f6000000-0000-4000-8000-000000000001','Private text');
select public.send_direct(current_setting('fixture.other')::uuid,
 'f6000000-0000-4000-8000-000000000003','Other thread');
select set_config('fixture.sequence',(select sequence::text from public.messages
 where id='f6000000-0000-4000-8000-000000000001'),true);
select set_config('request.jwt.claim.sub','f5000000-0000-4000-8000-000000000002',true);
select public.send_direct_reply(current_setting('fixture.thread')::uuid,
 'f6000000-0000-4000-8000-000000000002','Reply','f6000000-0000-4000-8000-000000000001');
select public.set_direct_reaction(current_setting('fixture.thread')::uuid,
 'f6000000-0000-4000-8000-000000000001','👍',true);
do $$ begin
  begin
    perform public.delete_direct_message(current_setting('fixture.thread')::uuid,
      'f6000000-0000-4000-8000-000000000001');
    raise exception 'Peer deletion allowed';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.messages set deleted=true,body='' where id='f6000000-0000-4000-8000-000000000001';
    raise exception 'Direct mutation allowed';
  exception when insufficient_privilege then null;
  end;
end; $$;
select set_config('request.jwt.claim.sub','f5000000-0000-4000-8000-000000000003',true);
do $$ begin
  begin
    perform public.delete_direct_message(current_setting('fixture.thread')::uuid,
      'f6000000-0000-4000-8000-000000000001');
    raise exception 'Outsider deletion allowed';
  exception when insufficient_privilege then null;
  end;
  if exists(select 1 from public.messages where conversation_id=current_setting('fixture.thread')::uuid) then
    raise exception 'Outsider can read tombstones';
  end if;
end; $$;
select set_config('request.jwt.claim.sub','f5000000-0000-4000-8000-000000000001',true);
select set_config('fixture.activity',(select activity_at::text from public.conversations
 where id=current_setting('fixture.thread')::uuid),true);
select public.delete_direct_message(current_setting('fixture.thread')::uuid,
 'f6000000-0000-4000-8000-000000000001');
select public.delete_direct_message(current_setting('fixture.thread')::uuid,
 'f6000000-0000-4000-8000-000000000001');
do $$ declare target public.messages; quoted public.messages;
begin
  select * into target from public.messages where id='f6000000-0000-4000-8000-000000000001';
  select * into quoted from public.messages where id='f6000000-0000-4000-8000-000000000002';
  if target.deleted is distinct from true or target.body is distinct from ''
    or target.sequence is distinct from current_setting('fixture.sequence')::bigint then
    raise exception 'Deletion did not preserve cursor or redact content';
  end if;
  if quoted.reply_deleted is distinct from true or quoted.reply_body is distinct from ''
    or quoted.reply_to_id is distinct from target.id then
    raise exception 'Quote content not redacted';
  end if;
  if exists(select 1 from public.message_reactions where message_id=target.id) then
    raise exception 'Deleted message retains reactions';
  end if;
  if (select activity_at from public.conversations where id=current_setting('fixture.thread')::uuid)
    is distinct from current_setting('fixture.activity')::timestamptz then
    raise exception 'Deletion reordered inbox';
  end if;
  begin
    perform public.send_direct(current_setting('fixture.thread')::uuid,
      target.id,'Private text');
    raise exception 'Retry resurrected a deleted message';
  exception when unique_violation then null;
  end;
  begin
    perform public.send_direct_reply(current_setting('fixture.thread')::uuid,
      'f6000000-0000-4000-8000-000000000004','New reply',target.id);
    raise exception 'Reply to deleted message allowed';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.set_direct_reaction(current_setting('fixture.thread')::uuid,target.id,'👍',true);
    raise exception 'Reaction to deleted message allowed';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.delete_direct_message(current_setting('fixture.thread')::uuid,
      'f6000000-0000-4000-8000-000000000003');
    raise exception 'Cross-thread deletion allowed';
  exception when insufficient_privilege then null;
  end;
end; $$;
reset role;
rollback;
select 'Message deletion authorization and redaction checks passed' as result;

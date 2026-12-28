-- Synthetic authorization and idempotency checks; all changes are rolled back.
begin;
insert into auth.users(id) values
 ('f3000000-0000-4000-8000-000000000001'),
 ('f3000000-0000-4000-8000-000000000002'),
 ('f3000000-0000-4000-8000-000000000003');
insert into public.profiles(id,display_name) values
 ('f3000000-0000-4000-8000-000000000001','Reaction fixture A'),
 ('f3000000-0000-4000-8000-000000000002','Reaction fixture B'),
 ('f3000000-0000-4000-8000-000000000003','Reaction fixture outsider');

do $$
begin
  if has_function_privilege('anon','public.set_direct_reaction(uuid,uuid,text,boolean)','execute')
    or has_function_privilege('anon','public.direct_reactions(uuid,uuid[])','execute') then
    raise exception 'Anonymous reactions are allowed';
  end if;
end;
$$;
set local role authenticated;
select set_config('request.jwt.claim.sub','f3000000-0000-4000-8000-000000000001',true);
select set_config('fixture.thread',public.open_direct('f3000000-0000-4000-8000-000000000002')::text,true);
select set_config('fixture.other',public.open_direct('f3000000-0000-4000-8000-000000000003')::text,true);
select public.send_direct(current_setting('fixture.thread')::uuid,
 'f4000000-0000-4000-8000-000000000001','Target');
select public.send_direct(current_setting('fixture.other')::uuid,
 'f4000000-0000-4000-8000-000000000002','Private target');
select set_config('fixture.activity',(select activity_at::text from public.conversations
  where id=current_setting('fixture.thread')::uuid),true);
select public.set_direct_reaction(current_setting('fixture.thread')::uuid,
 'f4000000-0000-4000-8000-000000000001','👍',true);
select public.set_direct_reaction(current_setting('fixture.thread')::uuid,
 'f4000000-0000-4000-8000-000000000001','👍',true);
do $$
declare summary record;
begin
  select * into summary from public.direct_reactions(current_setting('fixture.thread')::uuid,
    array['f4000000-0000-4000-8000-000000000001'::uuid]);
  if summary.reaction_count is distinct from 1 or summary.selected is distinct from true then
    raise exception 'Repeated selection created duplicate reactions';
  end if;
  if (select activity_at from public.conversations where id=current_setting('fixture.thread')::uuid)
      <> current_setting('fixture.activity')::timestamptz then
    raise exception 'Reaction reordered the conversation';
  end if;
  begin
    perform public.set_direct_reaction(current_setting('fixture.thread')::uuid,
      'f4000000-0000-4000-8000-000000000002','👍',true);
    raise exception 'Cross-conversation reaction was allowed';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.set_direct_reaction(current_setting('fixture.thread')::uuid,
      'f4000000-0000-4000-8000-000000000001','unsupported',true);
    raise exception 'Unsupported emoji was allowed';
  exception when invalid_parameter_value then null;
  end;
  begin
    insert into public.message_reactions values(current_setting('fixture.thread')::uuid,
      'f4000000-0000-4000-8000-000000000001','f3000000-0000-4000-8000-000000000002','❤️');
    raise exception 'Forged actor write was allowed';
  exception when insufficient_privilege then null;
  end;
end;
$$;
select set_config('request.jwt.claim.sub','f3000000-0000-4000-8000-000000000002',true);
select public.set_direct_reaction(current_setting('fixture.thread')::uuid,
 'f4000000-0000-4000-8000-000000000001','👍',true);
do $$
declare summary record;
begin
  select * into summary from public.direct_reactions(current_setting('fixture.thread')::uuid,
    array['f4000000-0000-4000-8000-000000000001'::uuid]);
  if summary.reaction_count is distinct from 2 or summary.selected is distinct from true then
    raise exception 'Two-user reaction counts are incorrect';
  end if;
end;
$$;
select set_config('request.jwt.claim.sub','f3000000-0000-4000-8000-000000000001',true);
select public.set_direct_reaction(current_setting('fixture.thread')::uuid,
 'f4000000-0000-4000-8000-000000000001','👍',false);
select public.set_direct_reaction(current_setting('fixture.thread')::uuid,
 'f4000000-0000-4000-8000-000000000001','👍',false);
do $$
declare summary record;
begin
  select * into summary from public.direct_reactions(current_setting('fixture.thread')::uuid,
    array['f4000000-0000-4000-8000-000000000001'::uuid]);
  if summary.reaction_count is distinct from 1 or summary.selected is distinct from false then
    raise exception 'Removing a reaction affected another actor';
  end if;
end;
$$;
select set_config('request.jwt.claim.sub','f3000000-0000-4000-8000-000000000003',true);
do $$
begin
  begin
    perform public.set_direct_reaction(current_setting('fixture.thread')::uuid,
      'f4000000-0000-4000-8000-000000000001','👍',true);
    raise exception 'Outsider reaction write was allowed';
  exception when insufficient_privilege then null;
  end;
  begin
    perform * from public.direct_reactions(current_setting('fixture.thread')::uuid,
      array['f4000000-0000-4000-8000-000000000001'::uuid]);
    raise exception 'Outsider reaction read was allowed';
  exception when insufficient_privilege then null;
  end;
  if exists(select 1 from public.message_reactions
    where conversation_id=current_setting('fixture.thread')::uuid) then
    raise exception 'Reaction rows leaked to an outsider';
  end if;
end;
$$;
reset role;
rollback;
select 'Reaction authorization and idempotency checks passed' as result;

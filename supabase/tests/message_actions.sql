-- Synthetic fixtures only. All changes are rolled back.
begin;
insert into auth.users(id) values
 ('fa000000-0000-4000-8000-000000000001'),
 ('fa000000-0000-4000-8000-000000000002'),
 ('fa000000-0000-4000-8000-000000000003');
insert into public.profiles(id,display_name) values
 ('fa000000-0000-4000-8000-000000000001','Action A'),
 ('fa000000-0000-4000-8000-000000000002','Action B'),
 ('fa000000-0000-4000-8000-000000000003','Action C');
do $$ begin
  if has_function_privilege('anon','public.forward_direct_message(uuid,uuid,uuid,uuid)','execute') then
    raise exception 'Anonymous forwarding allowed';
  end if;
end; $$;
set local role authenticated;
select set_config('request.jwt.claim.sub','fa000000-0000-4000-8000-000000000001',true);
select set_config('fixture.source',public.open_direct('fa000000-0000-4000-8000-000000000002')::text,true);
select set_config('fixture.target',public.open_direct('fa000000-0000-4000-8000-000000000003')::text,true);
select set_config('request.jwt.claim.sub','fa000000-0000-4000-8000-000000000002',true);
select public.send_direct(current_setting('fixture.source')::uuid,
 'fb000000-0000-4000-8000-000000000001','Original content');
do $$ begin
  begin
    perform public.forward_direct_message(current_setting('fixture.source')::uuid,
      'fb000000-0000-4000-8000-000000000001',current_setting('fixture.target')::uuid,
      'fb000000-0000-4000-8000-000000000002');
    raise exception 'Forwarding into a nonmember destination allowed';
  exception when insufficient_privilege then null;
  end;
end; $$;
select set_config('request.jwt.claim.sub','fa000000-0000-4000-8000-000000000003',true);
do $$ begin
  begin
    perform public.forward_direct_message(current_setting('fixture.source')::uuid,
      'fb000000-0000-4000-8000-000000000001',current_setting('fixture.target')::uuid,
      'fb000000-0000-4000-8000-000000000002');
    raise exception 'Forwarding a nonmember source allowed';
  exception when insufficient_privilege then null;
  end;
end; $$;
select set_config('request.jwt.claim.sub','fa000000-0000-4000-8000-000000000001',true);
select public.forward_direct_message(current_setting('fixture.source')::uuid,
 'fb000000-0000-4000-8000-000000000001',current_setting('fixture.target')::uuid,
 'fb000000-0000-4000-8000-000000000002');
select set_config('fixture.copy_sequence',(select sequence::text from public.messages
 where id='fb000000-0000-4000-8000-000000000002'),true);
select public.set_direct_reaction(current_setting('fixture.target')::uuid,
 'fb000000-0000-4000-8000-000000000002','🚀',true);
do $$ begin
  if not exists (select 1 from public.direct_reactions(current_setting('fixture.target')::uuid,
    array['fb000000-0000-4000-8000-000000000002'::uuid]) where emoji = '🚀') then
    raise exception 'Rocket reaction failed';
  end if;
end; $$;
select public.set_direct_reaction(current_setting('fixture.target')::uuid,
 'fb000000-0000-4000-8000-000000000002','👩🏽‍💻',true);
do $$ begin
  if not exists (select 1 from public.direct_reactions(current_setting('fixture.target')::uuid,
    array['fb000000-0000-4000-8000-000000000002'::uuid]) where emoji = '👩🏽‍💻') then
    raise exception 'Technologist reaction failed';
  end if;
end; $$;
select public.set_direct_reaction(current_setting('fixture.target')::uuid,
 'fb000000-0000-4000-8000-000000000002','🇯🇵',true);
do $$ declare item public.messages; matches bigint;
begin
  select * into item from public.messages where id='fb000000-0000-4000-8000-000000000002';
  if item.body is distinct from 'Original content' or item.forwarded_from is distinct from 'Action B'
    or item.sender_id is distinct from auth.uid() then raise exception 'Forwarded snapshot incorrect'; end if;
  select count(*) into matches from public.direct_reactions(current_setting('fixture.target')::uuid,array[item.id]);
  if matches is distinct from 1 or not exists (
    select 1 from public.direct_reactions(current_setting('fixture.target')::uuid,array[item.id])
    where emoji = '🇯🇵'
  ) then raise exception 'Reaction replacement failed'; end if;
  begin
    perform public.set_direct_reaction(current_setting('fixture.target')::uuid,item.id,'text',true);
    raise exception 'Arbitrary text accepted as emoji';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.set_direct_reaction(current_setting('fixture.target')::uuid,item.id,'❤️❤️',true);
    raise exception 'Multiple emoji accepted as a single reaction';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.set_direct_reaction(current_setting('fixture.source')::uuid,item.id,'🚀',true);
    raise exception 'Cross-thread reaction allowed';
  exception when invalid_parameter_value then null;
  end;
end; $$;
select set_config('request.jwt.claim.sub','fa000000-0000-4000-8000-000000000002',true);
select public.delete_direct_message(current_setting('fixture.source')::uuid,
 'fb000000-0000-4000-8000-000000000001');
select set_config('request.jwt.claim.sub','fa000000-0000-4000-8000-000000000001',true);
select public.forward_direct_message(current_setting('fixture.source')::uuid,
 'fb000000-0000-4000-8000-000000000001',current_setting('fixture.target')::uuid,
 'fb000000-0000-4000-8000-000000000002');
do $$ declare item public.messages;
begin
  select * into item from public.messages where id='fb000000-0000-4000-8000-000000000002';
  if item.sequence is distinct from current_setting('fixture.copy_sequence')::bigint
    or item.body is distinct from 'Original content' then raise exception 'Retry duplicated or altered copy'; end if;
  begin
    perform public.forward_direct_message(current_setting('fixture.source')::uuid,
      'fb000000-0000-4000-8000-000000000001',current_setting('fixture.target')::uuid,
      'fb000000-0000-4000-8000-000000000003');
    raise exception 'New forward of deleted source allowed';
  exception when invalid_parameter_value then null;
  end;
end; $$;
select public.delete_direct_message(current_setting('fixture.target')::uuid,
 'fb000000-0000-4000-8000-000000000002');
do $$ declare item public.messages;
begin
  select * into item from public.messages where id='fb000000-0000-4000-8000-000000000002';
  if item.body is distinct from '' or item.forwarded_from is not null then
    raise exception 'Deleted copy retained attribution or text'; end if;
end; $$;
reset role;
rollback;
select 'Full reaction and forwarding permission checks passed' as result;

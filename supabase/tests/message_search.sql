-- Synthetic fixtures only. All rows and changes are rolled back.
begin;
insert into auth.users(id) values
 ('f7000000-0000-4000-8000-000000000001'),
 ('f7000000-0000-4000-8000-000000000002'),
 ('f7000000-0000-4000-8000-000000000003');
insert into public.profiles(id,display_name) values
 ('f7000000-0000-4000-8000-000000000001','Search fixture A'),
 ('f7000000-0000-4000-8000-000000000002','Search fixture B'),
 ('f7000000-0000-4000-8000-000000000003','Search fixture outsider');
do $$ begin
  if has_function_privilege('anon','public.search_direct_messages(uuid,text,bigint)','execute') then
    raise exception 'Anonymous search allowed';
  end if;
end; $$;
set local role authenticated;
select set_config('request.jwt.claim.sub','f7000000-0000-4000-8000-000000000001',true);
select set_config('fixture.thread',public.open_direct('f7000000-0000-4000-8000-000000000002')::text,true);
select set_config('fixture.other',public.open_direct('f7000000-0000-4000-8000-000000000003')::text,true);
do $$ begin
  for item in 1..65 loop
    perform public.send_direct(current_setting('fixture.thread')::uuid,
      md5('tsuishin search fixture '||item)::uuid,'Needle '||item);
  end loop;
end; $$;
select public.send_direct(current_setting('fixture.thread')::uuid,
 'f8000000-0000-4000-8000-000000000001','100%_literal 追伸');
select public.send_direct(current_setting('fixture.other')::uuid,
 'f8000000-0000-4000-8000-000000000002','Needle secret in another thread');
select public.delete_direct_message(current_setting('fixture.thread')::uuid,
 md5('tsuishin search fixture 1')::uuid);
do $$ declare page bigint[]; next_page bigint[]; final_page bigint[]; matches bigint;
begin
  select array_agg(sequence order by sequence desc) into page
    from public.search_direct_messages(current_setting('fixture.thread')::uuid,' NEEDLE ',null);
  if cardinality(page) is distinct from 31 then raise exception 'Incorrect first page'; end if;
  select array_agg(sequence order by sequence desc) into next_page
    from public.search_direct_messages(current_setting('fixture.thread')::uuid,'Needle',page[30]);
  if cardinality(next_page) is distinct from 31 or next_page[1] is distinct from page[31] then
    raise exception 'Search cursor skipped or duplicated a result';
  end if;
  select array_agg(sequence order by sequence desc) into final_page
    from public.search_direct_messages(current_setting('fixture.thread')::uuid,'Needle',next_page[30]);
  if cardinality(final_page) is distinct from 4 then raise exception 'Incorrect last page'; end if;
  if exists(select 1 from public.search_direct_messages(current_setting('fixture.thread')::uuid,'Needle',null)
    where conversation_id <> current_setting('fixture.thread')::uuid or deleted) then
    raise exception 'Search leaked other-thread or deleted data';
  end if;
  select count(*) into matches from public.search_direct_messages(current_setting('fixture.thread')::uuid,'%_',null);
  if matches is distinct from 1 then raise exception 'Search interpreted literal wildcards'; end if;
  select count(*) into matches from public.search_direct_messages(current_setting('fixture.thread')::uuid,'追伸',null);
  if matches is distinct from 1 then raise exception 'Unicode matching failed'; end if;
  begin
    perform * from public.search_direct_messages(current_setting('fixture.thread')::uuid,' ',null);
    raise exception 'Empty query allowed';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform * from public.search_direct_messages(current_setting('fixture.thread')::uuid,repeat('x',129),null);
    raise exception 'Overlong query allowed';
  exception when invalid_parameter_value then null;
  end;
end; $$;
select set_config('request.jwt.claim.sub','f7000000-0000-4000-8000-000000000002',true);
do $$ declare matches bigint;
begin
  select count(*) into matches from public.search_direct_messages(current_setting('fixture.thread')::uuid,'Needle',null);
  if matches is distinct from 31 then raise exception 'Peer search unavailable'; end if;
  begin
    perform * from public.search_direct_messages(current_setting('fixture.other')::uuid,'Needle',null);
    raise exception 'Peer searched a nonmember thread';
  exception when insufficient_privilege then null;
  end;
end; $$;
select set_config('request.jwt.claim.sub','f7000000-0000-4000-8000-000000000003',true);
do $$ begin
  begin
    perform * from public.search_direct_messages(current_setting('fixture.thread')::uuid,'Needle',null);
    raise exception 'Outsider search allowed';
  exception when insufficient_privilege then null;
  end;
end; $$;
reset role;
rollback;
select 'Search scope, cursor and authorization checks passed' as result;

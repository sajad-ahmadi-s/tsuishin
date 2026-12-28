begin;
insert into auth.users(id) values ('fa100000-0000-4000-8000-000000000001'),('fa100000-0000-4000-8000-000000000002'),('fa100000-0000-4000-8000-000000000003');
insert into public.profiles(id,display_name) values ('fa100000-0000-4000-8000-000000000001','Presence A'),('fa100000-0000-4000-8000-000000000002','Presence B'),('fa100000-0000-4000-8000-000000000003','Outsider');
do $$ begin
 if has_function_privilege('anon','public.direct_presence(uuid)','execute') or
 has_table_privilege('authenticated','public.presence_sessions','select') then raise exception 'Presence exposed'; end if;
end $$;
set local role authenticated;
select set_config('request.jwt.claim.sub','fa100000-0000-4000-8000-000000000001',true);
select set_config('fixture.thread',public.open_direct('fa100000-0000-4000-8000-000000000002')::text,true);
do $$ declare p record; begin
 select * into p from public.direct_presence(current_setting('fixture.thread')::uuid);
 if p.visible is distinct from false or p.last_seen is not null then raise exception 'Default privacy leaked'; end if;
end $$;
select set_config('request.jwt.claim.sub','fa100000-0000-4000-8000-000000000002',true);
select public.set_presence_visibility(true);
select public.update_presence_session('fb100000-0000-4000-8000-000000000001',true,1);
select set_config('request.jwt.claim.sub','fa100000-0000-4000-8000-000000000001',true);
do $$ declare p record; begin
 select * into p from public.direct_presence(current_setting('fixture.thread')::uuid);
 if p.visible is distinct from true or p.online is distinct from true then raise exception 'Opt-in online unavailable'; end if;
end $$;
select set_config('request.jwt.claim.sub','fa100000-0000-4000-8000-000000000003',true);
do $$ begin
 begin perform * from public.direct_presence(current_setting('fixture.thread')::uuid); raise exception 'Outsider access';
 exception when insufficient_privilege then null; end;
end $$;
select set_config('request.jwt.claim.sub','fa100000-0000-4000-8000-000000000002',true);
select public.update_presence_session('fb100000-0000-4000-8000-000000000001',false,2);
select public.update_presence_session('fb100000-0000-4000-8000-000000000001',true,1);
select set_config('request.jwt.claim.sub','fa100000-0000-4000-8000-000000000001',true);
do $$ declare p record; begin
 select * into p from public.direct_presence(current_setting('fixture.thread')::uuid);
 if p.online is distinct from false or p.last_seen is null then raise exception 'Last seen unavailable'; end if;
end $$;
reset role;
update public.presence_sessions set active=true, last_active=clock_timestamp()-interval '5 minutes'
 where session_id='fb100000-0000-4000-8000-000000000001';
set local role authenticated;
select set_config('request.jwt.claim.sub','fa100000-0000-4000-8000-000000000001',true);
do $$ declare p record; begin
 select * into p from public.direct_presence(current_setting('fixture.thread')::uuid);
 if p.online is distinct from false or p.last_seen is null then raise exception 'Stale session shown online'; end if;
end $$;
select set_config('request.jwt.claim.sub','fa100000-0000-4000-8000-000000000002',true);
select public.update_presence_session('fb100000-0000-4000-8000-000000000002',true,1);
select set_config('request.jwt.claim.sub','fa100000-0000-4000-8000-000000000001',true);
do $$ declare p record; begin
 select * into p from public.direct_presence(current_setting('fixture.thread')::uuid);
 if p.online is distinct from true then raise exception 'Other active device missing'; end if;
end $$;
select set_config('request.jwt.claim.sub','fa100000-0000-4000-8000-000000000002',true);
select public.set_presence_visibility(false);
select set_config('request.jwt.claim.sub','fa100000-0000-4000-8000-000000000001',true);
do $$ declare p record; begin
 select * into p from public.direct_presence(current_setting('fixture.thread')::uuid);
 if p.visible is distinct from false or p.online is distinct from false or p.last_seen is not null then raise exception 'Revocation leaked status'; end if;
end $$;
reset role;
rollback;
select 'Presence privacy checks passed' as result;

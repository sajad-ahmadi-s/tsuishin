begin;
insert into auth.users(id) values ('fc000000-0000-4000-8000-000000000001'),('fc000000-0000-4000-8000-000000000002');
insert into public.profiles(id,display_name) values ('fc000000-0000-4000-8000-000000000001','Fixture A'),('fc000000-0000-4000-8000-000000000002','Fixture B');
set local role authenticated;
select set_config('request.jwt.claim.sub','fc000000-0000-4000-8000-000000000001',true);
select set_config('fixture.thread',public.open_direct('fc000000-0000-4000-8000-000000000002')::text,true);
select public.send_direct(current_setting('fixture.thread')::uuid,'fd000000-0000-4000-8000-000000000001','Fixture');
select public.set_direct_reaction(current_setting('fixture.thread')::uuid,'fd000000-0000-4000-8000-000000000001','👍',true);
select public.set_direct_reaction(current_setting('fixture.thread')::uuid,'fd000000-0000-4000-8000-000000000001','❤️',true);
do $$ begin
 if (select count(*) from public.message_reactions where message_id='fd000000-0000-4000-8000-000000000001') <> 1 or
 not exists(select 1 from public.message_reactions where message_id='fd000000-0000-4000-8000-000000000001' and emoji='❤️') then
 raise exception 'Reaction replacement failed'; end if;
end $$;
select set_config('request.jwt.claim.sub','fc000000-0000-4000-8000-000000000002',true);
select public.set_direct_reaction(current_setting('fixture.thread')::uuid,'fd000000-0000-4000-8000-000000000001','👍',true);
do $$ begin
 if (select count(*) from public.message_reactions where message_id='fd000000-0000-4000-8000-000000000001') <> 2 then
 raise exception 'Peer reaction lost'; end if;
end $$;
reset role;
rollback;
select 'Single reaction checks passed' as result;

begin;
insert into auth.users(id) values ('a0000000-0000-0000-0000-000000000011'),('b0000000-0000-0000-0000-000000000011');
insert into public.profiles(id,display_name) values ('a0000000-0000-0000-0000-000000000011','One'),('b0000000-0000-0000-0000-000000000011','Two');
set local role authenticated;
set local request.jwt.claim.sub='a0000000-0000-0000-0000-000000000011';
do $$
declare chat uuid:=public.open_direct('b0000000-0000-0000-0000-000000000011');
begin
 if has_function_privilege('authenticated','public.deliver_scheduled_texts()','execute') or
 has_table_privilege('authenticated','public.push_devices','select') then raise exception 'unsafe grants';end if;
 insert into public.scheduled_texts(conversation_id,body,deliver_at) values
 (chat,'queued',now()+interval '1 hour'),(chat,'cancel',now()+interval '1 day');
 delete from public.scheduled_texts where body='cancel';
 if (select count(*) from public.scheduled_texts)<>1 then raise exception 'cancel failed';end if;
 for i in 1..30 loop
 if not public.reserve_language_request() then raise exception 'early throttle'; end if;
 end loop;
 if public.reserve_language_request() then raise exception 'missing throttle';end if;
 perform set_config('request.jwt.claim.sub','b0000000-0000-0000-0000-000000000011',true);
 if exists(select from public.scheduled_texts) then raise exception 'leaked private schedule';end if;
end;
$$;
reset role;
update public.scheduled_texts set deliver_at=now()-interval '1 minute' where account_id='a0000000-0000-0000-0000-000000000011';
select public.deliver_scheduled_texts();
select public.deliver_scheduled_texts();
do $$
begin
 if (select count(*) from public.messages where sender_id='a0000000-0000-0000-0000-000000000011' and body='queued')<>1
 then raise exception 'delivery count';end if;
end;
$$;
rollback;

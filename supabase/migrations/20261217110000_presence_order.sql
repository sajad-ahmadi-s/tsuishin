begin;
alter table public.presence_sessions add column revision bigint not null default 0;
drop function public.update_presence_session(uuid,boolean);
create function public.update_presence_session(device_session uuid, is_active boolean, session_revision bigint) returns void
language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null or device_session is null or is_active is null or session_revision is null or session_revision < 1 then
   raise exception 'Invalid session update' using errcode='22023'; end if;
 perform 1 from public.presence_settings where account_id=auth.uid() and visible for update;
 if not found then return; end if;
 insert into public.presence_sessions(account_id,session_id,last_active,active,revision)
 values(auth.uid(),device_session,clock_timestamp(),is_active,session_revision)
 on conflict(account_id,session_id) do update set last_active=excluded.last_active,
   active=excluded.active,revision=excluded.revision
 where public.presence_sessions.revision < excluded.revision;
end; $$;
revoke execute on function public.update_presence_session(uuid,boolean,bigint) from public,anon,authenticated;
grant execute on function public.update_presence_session(uuid,boolean,bigint) to authenticated;
commit;

begin;
create table public.presence_settings (
  account_id uuid primary key references public.profiles(id) on delete cascade,
  visible boolean not null default false
);
create table public.presence_sessions (
  account_id uuid not null references public.profiles(id) on delete cascade,
  session_id uuid not null,
  last_active timestamptz not null default clock_timestamp(),
  active boolean not null default true,
  primary key(account_id,session_id)
);
alter table public.presence_settings enable row level security;
alter table public.presence_sessions enable row level security;
revoke all on public.presence_settings, public.presence_sessions from public,anon,authenticated;

create function public.own_presence_visibility() returns boolean
language sql stable security definer set search_path='' as $$
  select coalesce((select visible from public.presence_settings where account_id=auth.uid()),false)
$$;
create function public.set_presence_visibility(enabled boolean) returns boolean
language plpgsql security definer set search_path='' as $$
begin
  if auth.uid() is null or enabled is null then raise exception 'Unauthorized' using errcode='42501'; end if;
  insert into public.presence_settings(account_id,visible) values(auth.uid(),enabled)
    on conflict(account_id) do update set visible=excluded.visible;
  if not enabled then delete from public.presence_sessions where account_id=auth.uid(); end if;
  return enabled;
end; $$;
create function public.update_presence_session(device_session uuid, is_active boolean) returns void
language plpgsql security definer set search_path='' as $$
begin
  if auth.uid() is null or device_session is null or is_active is null then
    raise exception 'Unauthorized' using errcode='42501'; end if;
  perform 1 from public.presence_settings where account_id=auth.uid() and visible for update;
  if not found then return; end if;
  insert into public.presence_sessions(account_id,session_id,last_active,active)
  values(auth.uid(),device_session,clock_timestamp(),is_active)
  on conflict(account_id,session_id) do update set last_active=excluded.last_active,active=excluded.active;
end; $$;
create function public.direct_presence(thread_id uuid) returns table(visible boolean, online boolean, last_seen timestamptz)
language plpgsql stable security definer set search_path='' as $$
declare peer uuid; allowed boolean;
begin
  select case when participant_low=auth.uid() then participant_high else participant_low end into peer
    from public.conversations where id=thread_id and auth.uid() in (participant_low,participant_high);
  if not found then raise exception 'Conversation unavailable' using errcode='42501'; end if;
  select coalesce((select ps.visible from public.presence_settings ps where ps.account_id=peer),false) into allowed;
  if not allowed then return query select false,false,null::timestamptz; return; end if;
  return query select true,
    coalesce(bool_or(p.active and p.last_active > statement_timestamp()-interval '90 seconds'),false),
    max(case when p.active then least(p.last_active + interval '90 seconds',statement_timestamp()) else p.last_active end)
    from public.presence_sessions p where p.account_id=peer;
end; $$;
revoke execute on function public.own_presence_visibility(),public.set_presence_visibility(boolean),
 public.update_presence_session(uuid,boolean),public.direct_presence(uuid) from public,anon,authenticated;
grant execute on function public.own_presence_visibility(),public.set_presence_visibility(boolean),
 public.update_presence_session(uuid,boolean),public.direct_presence(uuid) to authenticated;
commit;

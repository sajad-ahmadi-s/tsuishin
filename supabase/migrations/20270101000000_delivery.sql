begin;
create extension if not exists pg_cron;

create table public.scheduled_texts (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null,
  account_id uuid not null default auth.uid(),
  body text not null check (char_length(btrim(body)) between 1 and 4000 and body !~ '^[[:space:]]*$'),
  deliver_at timestamptz not null,
  foreign key (conversation_id,account_id) references public.conversation_members on delete cascade
);
create index scheduled_due on public.scheduled_texts(deliver_at);
alter table public.scheduled_texts enable row level security;
revoke all on public.scheduled_texts from public, anon, authenticated;
grant select, insert(conversation_id,body,deliver_at), delete on public.scheduled_texts to authenticated;
create policy own_queue on public.scheduled_texts for all to authenticated
  using (account_id=(select auth.uid()))
  with check (account_id=(select auth.uid()) and deliver_at>now() and deliver_at<=now()+interval '366 days');

-- Run as the cron owner. Each queued id can produce only one message.
create function public.deliver_scheduled_texts() returns void language plpgsql
security invoker set search_path='' as $$
declare item public.scheduled_texts;
begin
  for item in select * from public.scheduled_texts where deliver_at<=now()
    order by deliver_at,id limit 100 for update skip locked loop
    perform 1 from public.conversations where id=item.conversation_id for update;
    insert into public.messages(id,conversation_id,sender_id,body)
      values(item.id,item.conversation_id,item.account_id,item.body) on conflict(id) do nothing;
    if found then
      update public.conversations set activity_at=now() where id=item.conversation_id;
    end if;
    delete from public.scheduled_texts where id=item.id;
  end loop;
end;
$$;
revoke all on function public.deliver_scheduled_texts() from public,anon,authenticated;
select cron.schedule('tsuishin-send','* * * * *','select public.deliver_scheduled_texts()');

-- Session-bound tokens stop receiving notifications when a session is revoked.
create table public.push_devices (
  token text primary key check (length(token) between 16 and 4096),
  account_id uuid not null references auth.users on delete cascade,
  session_id uuid not null unique references auth.sessions on delete cascade,
  muted uuid[] not null default '{}'
);
alter table public.push_devices enable row level security;
revoke all on public.push_devices from public,anon,authenticated;
grant select,delete on public.push_devices to service_role;
create function public.sync_push(device_token text, muted_chats uuid[]) returns void
language plpgsql security definer set search_path='' as $$
declare sid uuid := (auth.jwt()->>'session_id')::uuid;
begin
  if sid is null or auth.uid() is null then raise insufficient_privilege; end if;
  delete from public.push_devices where session_id=sid;
  if device_token is not null then
    insert into public.push_devices(token,account_id,session_id,muted)
      values(device_token,auth.uid(),sid,muted_chats)
      on conflict(token) do update set account_id=excluded.account_id,session_id=sid,muted=excluded.muted;
  end if;
end;
$$;
revoke all on function public.sync_push(text,uuid[]) from public,anon;
grant execute on function public.sync_push(text,uuid[]) to authenticated;
create table public.language_usage(
 account_id uuid primary key references auth.users on delete cascade,
 period_start timestamptz not null,
 requests integer not null
);
alter table public.language_usage enable row level security;
revoke all on public.language_usage from public,anon,authenticated;
create function public.reserve_language_request() returns boolean
language plpgsql security definer set search_path='' as $$
begin
 insert into public.language_usage as u values(auth.uid(),date_trunc('hour',now()),1)
 on conflict(account_id) do update set period_start=excluded.period_start,
 requests=case when u.period_start=excluded.period_start then u.requests+1 else 1 end
 where u.period_start<>excluded.period_start or u.requests<30;
 return found;
end;
$$;
revoke all on function public.reserve_language_request() from public,anon;
grant execute on function public.reserve_language_request() to authenticated;
commit;

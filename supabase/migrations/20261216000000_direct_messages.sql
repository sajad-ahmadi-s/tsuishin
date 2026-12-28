begin;

create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  display_name text not null check (char_length(btrim(display_name)) between 1 and 80),
  avatar_url text
);

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  participant_low uuid not null references public.profiles on delete cascade,
  participant_high uuid not null references public.profiles on delete cascade,
  activity_at timestamptz not null default clock_timestamp(),
  check (participant_low < participant_high),
  unique (participant_low, participant_high)
);

create table public.conversation_members (
  conversation_id uuid not null references public.conversations on delete cascade,
  account_id uuid not null references public.profiles on delete cascade,
  read_sequence bigint not null default 0,
  primary key (conversation_id, account_id)
);

create table public.messages (
  id uuid primary key,
  sequence bigint generated always as identity unique,
  conversation_id uuid not null references public.conversations on delete cascade,
  sender_id uuid not null,
  body text not null check (char_length(body) between 1 and 4000 and body !~ '^[[:space:]]*$'),
  sent_at timestamptz not null default clock_timestamp(),
  foreign key (conversation_id, sender_id)
    references public.conversation_members on delete cascade
);
create index messages_thread on public.messages (conversation_id, sequence desc);
create index conversation_members_account on public.conversation_members (account_id, conversation_id);

alter table public.profiles enable row level security;
alter table public.conversations enable row level security;
alter table public.conversation_members enable row level security;
alter table public.messages enable row level security;

revoke all on public.profiles, public.conversations, public.conversation_members, public.messages
  from public, anon, authenticated;
grant select on public.profiles, public.conversations, public.conversation_members, public.messages
  to authenticated;
create policy directory_read on public.profiles for select to authenticated
  using (auth.uid() is not null);
create policy own_membership on public.conversation_members for select to authenticated
  using (account_id = (select auth.uid()));
create policy participant_conversations on public.conversations for select to authenticated
  using ((select auth.uid()) in (participant_low, participant_high));
create policy participant_messages on public.messages for select to authenticated
  using (exists (
    select 1 from public.conversation_members member
    where member.conversation_id = messages.conversation_id
      and member.account_id = (select auth.uid())
  ));

create function public.open_direct(peer_id uuid) returns uuid
language plpgsql security definer set search_path = ''
as $$
declare
  actor uuid := auth.uid();
  direct_id uuid;
begin
  if actor is null or peer_id is null or peer_id = actor
    or (select count(*) from public.profiles where id in (actor, peer_id)) <> 2 then
    raise exception 'Invalid direct participants' using errcode = '22023';
  end if;

  insert into public.conversations (participant_low, participant_high)
  values (least(actor, peer_id), greatest(actor, peer_id))
  on conflict (participant_low, participant_high) do nothing
  returning id into direct_id;

  if direct_id is null then
    select id into strict direct_id from public.conversations
    where participant_low = least(actor, peer_id)
      and participant_high = greatest(actor, peer_id);
  end if;

  insert into public.conversation_members (conversation_id, account_id)
  values (direct_id, actor), (direct_id, peer_id)
  on conflict do nothing;
  return direct_id;
end;
$$;

create function public.send_direct(thread_id uuid, message_id uuid, message_body text)
returns public.messages
language plpgsql security definer set search_path = ''
as $$
declare
  actor uuid := auth.uid();
  saved public.messages;
begin
  if not exists (
    select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = actor
  ) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  perform 1 from public.conversations where id = thread_id for update;

  insert into public.messages (id, conversation_id, sender_id, body)
  values (message_id, thread_id, actor, message_body)
  on conflict (id) do nothing returning * into saved;
  if found then
    update public.conversations set activity_at = saved.sent_at where id = thread_id;
    return saved;
  end if;

  select * into strict saved from public.messages where id = message_id;
  if saved.conversation_id <> thread_id or saved.sender_id <> actor
    or saved.body <> message_body then
    raise exception 'Message ID already used' using errcode = '23505';
  end if;
  return saved;
end;
$$;

create function public.mark_direct_read(thread_id uuid, seen_sequence bigint)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  update public.conversation_members member
  set read_sequence = greatest(member.read_sequence, seen_sequence)
  where member.conversation_id = thread_id and member.account_id = auth.uid()
    and exists (select 1 from public.messages
      where conversation_id = thread_id and sequence = seen_sequence);
end;
$$;

create function public.direct_inbox()
returns table (
  id uuid, peer_id uuid, display_name text, avatar_url text,
  preview text, activity_at timestamptz, unread_count bigint
)
language sql stable security invoker set search_path = ''
as $$
  select thread.id, profile.id, profile.display_name, profile.avatar_url,
         last_message.body, thread.activity_at,
         (select count(*) from public.messages unread
          where unread.conversation_id = thread.id
            and unread.sequence > member.read_sequence
            and unread.sender_id <> (select auth.uid()))
  from public.conversations thread
  join public.conversation_members member on member.conversation_id = thread.id
    and member.account_id = (select auth.uid())
  join public.profiles profile on profile.id = case
    when thread.participant_low = (select auth.uid()) then thread.participant_high
    else thread.participant_low end
  left join lateral (
    select body from public.messages where conversation_id = thread.id
    order by sequence desc limit 1
  ) last_message on true
  order by thread.activity_at desc, thread.id desc;
$$;

revoke execute on function public.open_direct(uuid), public.send_direct(uuid, uuid, text),
  public.mark_direct_read(uuid, bigint), public.direct_inbox() from public, anon, authenticated;
grant execute on function public.open_direct(uuid), public.send_direct(uuid, uuid, text),
  public.mark_direct_read(uuid, bigint), public.direct_inbox() to authenticated;

alter publication supabase_realtime add table public.conversations, public.messages;
commit;

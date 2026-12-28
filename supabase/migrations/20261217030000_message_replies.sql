begin;
alter table public.messages
  add column reply_to_id uuid,
  add column reply_sequence bigint,
  add column reply_sender_id uuid,
  add column reply_body text;
alter table public.messages add constraint complete_reply_metadata check (
  (reply_to_id is null and reply_sequence is null and reply_sender_id is null and reply_body is null)
  or (reply_to_id is not null and reply_sequence is not null and reply_sender_id is not null and reply_body is not null)
);

create function public.send_direct_reply(
  thread_id uuid, message_id uuid, message_body text, reply_id uuid
) returns public.messages
language plpgsql security definer set search_path = ''
as $$
declare
  actor uuid := auth.uid();
  saved public.messages;
  target public.messages;
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = actor) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  perform 1 from public.conversations where id = thread_id for update;
  select * into saved from public.messages where id = message_id;
  if found then
    if saved.conversation_id <> thread_id or saved.sender_id <> actor
      or saved.body <> message_body or saved.reply_to_id is distinct from reply_id then
      raise exception 'Message ID already used' using errcode = '23505';
    end if;
    return saved;
  end if;
  if reply_id is not null then
    select * into target from public.messages
      where id = reply_id and conversation_id = thread_id;
    if not found then
      raise exception 'Reply unavailable' using errcode = '22023';
    end if;
  end if;
  insert into public.messages(
    id, conversation_id, sender_id, body, reply_to_id,
    reply_sequence, reply_sender_id, reply_body)
  values (message_id, thread_id, actor, message_body, reply_id,
    target.sequence, target.sender_id, case when reply_id is null then null else left(target.body, 160) end)
  returning * into saved;
  update public.conversations set activity_at = saved.sent_at where id = thread_id;
  return saved;
end;
$$;

create or replace function public.send_direct(thread_id uuid, message_id uuid, message_body text)
returns public.messages
language sql security invoker set search_path = ''
as $$
  select public.send_direct_reply(thread_id, message_id, message_body, null);
$$;

revoke execute on function public.send_direct_reply(uuid, uuid, text, uuid) from public, anon, authenticated;
grant execute on function public.send_direct_reply(uuid, uuid, text, uuid) to authenticated;
commit;

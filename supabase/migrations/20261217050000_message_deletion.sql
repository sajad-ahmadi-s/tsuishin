begin;
alter table public.messages
  add column deleted boolean not null default false,
  add column reply_deleted boolean not null default false;
alter table public.messages drop constraint messages_body_check;
alter table public.messages add constraint messages_body_check check (
  (deleted and body = '' and reply_to_id is null) or
  (not deleted and char_length(body) between 1 and 4000 and body !~ '^[[:space:]]*$')
);
create function public.delete_direct_message(thread_id uuid, target_id uuid)
returns void language plpgsql security definer set search_path = ''
as $$
declare target public.messages;
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  perform 1 from public.conversations where id = thread_id for update;
  select * into target from public.messages where id = target_id and conversation_id = thread_id;
  if not found or target.sender_id <> auth.uid() then
    raise exception 'Message unavailable' using errcode = '42501';
  end if;
  if target.deleted then return; end if;
  update public.messages set deleted = true, body = '',
    reply_to_id = null, reply_sequence = null, reply_sender_id = null,
    reply_body = null, reply_deleted = false where id = target_id;
  update public.messages set reply_body = '', reply_deleted = true
    where conversation_id = thread_id and reply_to_id = target_id;
  delete from public.message_reactions where message_id = target_id;
  -- Preserve ordering while notifying authorized subscribers, including inboxes.
  update public.conversations set activity_at = activity_at where id = thread_id;
end;
$$;
revoke execute on function public.delete_direct_message(uuid,uuid) from public,anon,authenticated;
grant execute on function public.delete_direct_message(uuid,uuid) to authenticated;

create or replace function public.send_direct_reply(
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
      where id = reply_id and conversation_id = thread_id and not deleted;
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

create or replace function public.set_direct_reaction(
  thread_id uuid, target_id uuid, reaction_emoji text, is_selected boolean
) returns void language plpgsql security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  perform 1 from public.conversations where id = thread_id for update;
  if reaction_emoji is null or reaction_emoji not in ('👍','❤️','😂','😮','😢','🙏')
    or is_selected is null or not exists (select 1 from public.messages
      where id = target_id and conversation_id = thread_id and not deleted) then
    raise exception 'Invalid reaction' using errcode = '22023';
  end if;
  if is_selected then
    insert into public.message_reactions(conversation_id,message_id,actor_id,emoji)
    values(thread_id,target_id,auth.uid(),reaction_emoji) on conflict do nothing;
  else
    delete from public.message_reactions where conversation_id = thread_id
      and message_id = target_id and actor_id = auth.uid() and emoji = reaction_emoji;
  end if;
  if found then
    -- Invalidate authorized clients for additions and removals without reordering.
    update public.conversations set activity_at = activity_at where id = thread_id;
  end if;
end;
$$;
commit;

begin;

-- Publish an independently stored copy so deleting either message cannot
-- remove the other conversation's file.
create function public.finish_forwarded_attachment(
  thread_id uuid, attachment_id uuid, source_thread uuid, source_id uuid
) returns public.messages language plpgsql security definer set search_path = '' as $$
declare
  actor uuid := auth.uid();
  original public.messages;
  source_file public.direct_attachments;
  target_file public.direct_attachments;
  saved public.messages;
  author text;
begin
  if actor is null or not exists (select 1 from public.conversation_members
      where conversation_id = thread_id and account_id = actor)
    or not exists (select 1 from public.conversation_members
      where conversation_id = source_thread and account_id = actor) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  perform 1 from public.conversations where id in (thread_id, source_thread)
    order by id for update;
  select * into target_file from public.direct_attachments where id = attachment_id for update;
  if not found or target_file.conversation_id <> thread_id or target_file.owner_id <> actor then
    raise exception 'Attachment unavailable' using errcode = '42501';
  end if;
  if target_file.message_id is not null then
    select * into saved from public.messages where id = target_file.message_id;
    if saved.forwarded_source_id is distinct from source_id then
      raise exception 'Attachment already published' using errcode = '23505';
    end if;
    return saved;
  end if;
  select * into original from public.messages where id = source_id
    and conversation_id = source_thread and not deleted;
  if not found then raise exception 'Message unavailable' using errcode = '22023'; end if;
  select * into source_file from public.direct_attachments a where a.message_id = source_id
    and conversation_id = source_thread and cleanup_requested_at is null;
  if not found or source_file.file_name <> target_file.file_name
    or source_file.content_type <> target_file.content_type
    or source_file.size_bytes <> target_file.size_bytes then
    raise exception 'Source attachment unavailable' using errcode = '22023';
  end if;
  select display_name into author from public.profiles where id = original.sender_id;
  select * into saved from public.finish_direct_attachment(thread_id, attachment_id);
  update public.messages set forwarded_from = coalesce(original.forwarded_from, author),
    forwarded_source_id = source_id where id = saved.id returning * into saved;
  return saved;
end; $$;

revoke all on function public.finish_forwarded_attachment(uuid, uuid, uuid, uuid)
  from public, anon, authenticated;
grant execute on function public.finish_forwarded_attachment(uuid, uuid, uuid, uuid)
  to authenticated;
-- Older clients must not publish a filename without its attachment.
create or replace function public.forward_direct_message(source_thread uuid, source_id uuid, target_thread uuid, message_id uuid)
returns public.messages language plpgsql security definer set search_path = ''
as $$
declare original public.messages; saved public.messages; author text;
begin
  if not exists(select 1 from public.conversation_members where conversation_id=source_thread and account_id=auth.uid())
    or not exists(select 1 from public.conversation_members where conversation_id=target_thread and account_id=auth.uid()) then
    raise exception 'Conversation unavailable' using errcode='42501';
  end if;
  perform 1 from public.conversations where id in (source_thread,target_thread) order by id for update;
  select * into saved from public.messages where id=message_id;
  if found then
    if saved.conversation_id <> target_thread or saved.sender_id <> auth.uid()
      or saved.forwarded_source_id is distinct from source_id then
      raise exception 'Message ID already used' using errcode='23505';
    end if;
    return saved;
  end if;
  select * into original from public.messages where id=source_id and conversation_id=source_thread and not deleted;
  if not found then raise exception 'Message unavailable' using errcode='22023'; end if;
  if exists (select 1 from public.direct_attachments a where a.message_id = source_id) then
    raise exception 'Attachment must be forwarded with its file' using errcode='22023';
  end if;
  select display_name into author from public.profiles where id=original.sender_id;
  insert into public.messages(id,conversation_id,sender_id,body,forwarded_from,forwarded_source_id)
    values(message_id,target_thread,auth.uid(),original.body,coalesce(original.forwarded_from,author),source_id)
    returning * into saved;
  update public.conversations set activity_at=saved.sent_at where id=target_thread;
  return saved;
end;
$$;
commit;

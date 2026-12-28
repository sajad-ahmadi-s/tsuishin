begin;
alter table public.messages add column forwarded_from text, add column forwarded_source_id uuid;
create function public.forward_direct_message(source_thread uuid, source_id uuid, target_thread uuid, message_id uuid)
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
  select display_name into author from public.profiles where id=original.sender_id;
  insert into public.messages(id,conversation_id,sender_id,body,forwarded_from,forwarded_source_id)
    values(message_id,target_thread,auth.uid(),original.body,coalesce(original.forwarded_from,author),source_id)
    returning * into saved;
  update public.conversations set activity_at=saved.sent_at where id=target_thread;
  return saved;
end;
$$;
revoke execute on function public.forward_direct_message(uuid,uuid,uuid,uuid) from public,anon,authenticated;
grant execute on function public.forward_direct_message(uuid,uuid,uuid,uuid) to authenticated;
-- Redact attribution when the forwarded copy itself is deleted.
create or replace function public.delete_direct_message(thread_id uuid, target_id uuid)
returns void language plpgsql security definer set search_path = ''
as $$
declare target public.messages;
begin
  if not exists(select 1 from public.conversation_members where conversation_id=thread_id and account_id=auth.uid()) then
    raise exception 'Conversation unavailable' using errcode='42501';
  end if;
  perform 1 from public.conversations where id=thread_id for update;
  select * into target from public.messages where id=target_id and conversation_id=thread_id;
  if not found or target.sender_id <> auth.uid() then raise exception 'Message unavailable' using errcode='42501'; end if;
  if target.deleted then return; end if;
  update public.messages set deleted=true,body='',reply_to_id=null,reply_sequence=null,
    reply_sender_id=null,reply_body=null,reply_deleted=false,forwarded_from=null where id=target_id;
  update public.messages set reply_body='',reply_deleted=true where conversation_id=thread_id and reply_to_id=target_id;
  delete from public.message_reactions where message_id=target_id;
  update public.conversations set activity_at=activity_at where id=thread_id;
end;
$$;
commit;

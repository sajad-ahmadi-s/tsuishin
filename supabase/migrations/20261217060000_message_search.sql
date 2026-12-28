begin;
create function public.search_direct_messages(
  thread_id uuid, search_text text, before_sequence bigint default null
) returns setof public.messages
language plpgsql stable security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  if search_text is null or char_length(btrim(search_text)) not between 1 and 128 then
    raise exception 'Invalid search text' using errcode = '22023';
  end if;
  return query select message.* from public.messages message
    where message.conversation_id = thread_id and not message.deleted
      and (before_sequence is null or message.sequence < before_sequence)
      and strpos(lower(message.body),lower(btrim(search_text))) > 0
    order by message.sequence desc limit 31;
end;
$$;
revoke execute on function public.search_direct_messages(uuid,text,bigint) from public,anon,authenticated;
grant execute on function public.search_direct_messages(uuid,text,bigint) to authenticated;
commit;

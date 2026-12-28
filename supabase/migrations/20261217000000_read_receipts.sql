begin;

create function public.direct_peer_read(thread_id uuid) returns bigint
language plpgsql security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  return coalesce((select max(read_sequence) from public.conversation_members
    where conversation_id = thread_id and account_id <> auth.uid()), 0);
end;
$$;

revoke execute on function public.direct_peer_read(uuid) from public, anon, authenticated;
grant execute on function public.direct_peer_read(uuid) to authenticated;

create or replace function public.mark_direct_read(thread_id uuid, seen_sequence bigint)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  update public.conversation_members member
  set read_sequence = seen_sequence
  where member.conversation_id = thread_id and member.account_id = auth.uid()
    and member.read_sequence < seen_sequence
    and exists (select 1 from public.messages
      where conversation_id = thread_id and sequence = seen_sequence);
  if found then
    -- Invalidate authorized conversation subscribers without changing its order.
    update public.conversations set activity_at = activity_at where id = thread_id;
  end if;
end;
$$;

commit;

begin;

-- Return attachment types only for the latest, visible message in each inbox.
create function public.direct_inbox_attachment_types()
returns table (conversation_id uuid, content_type text)
language sql stable security invoker set search_path = '' as $$
  select member.conversation_id, attachment.content_type
  from public.conversation_members member
  join lateral (
    select m.id, m.deleted from public.messages m
    where m.conversation_id = member.conversation_id
    order by m.sequence desc limit 1
  ) latest on not latest.deleted
  join public.direct_attachments attachment on attachment.message_id = latest.id
  where member.account_id = (select auth.uid());
$$;

revoke execute on function public.direct_inbox_attachment_types() from public, anon, authenticated;
grant execute on function public.direct_inbox_attachment_types() to authenticated;
commit;

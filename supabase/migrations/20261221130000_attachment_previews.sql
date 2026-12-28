begin;

alter table public.direct_attachments add column preview text
  check (preview is null or (length(preview) between 4 and 131072
    and preview ~ '^[A-Za-z0-9+/]*={0,2}$'));

create function public.set_direct_attachment_preview(
  thread_id uuid, attachment_id uuid, image_preview text
) returns void language plpgsql security definer set search_path = '' as $$
begin
  if image_preview is null or length(image_preview) not between 4 and 131072
      or image_preview !~ '^[A-Za-z0-9+/]*={0,2}$' then
    raise exception 'Invalid image preview' using errcode = '22023';
  end if;
  update public.direct_attachments a set preview = image_preview
  where a.id = attachment_id and a.conversation_id = thread_id
    and a.owner_id = auth.uid()
    and (a.message_id is null or a.preview = image_preview)
    and a.cleanup_requested_at is null and a.content_type like 'image/%'
    and exists (select 1 from public.conversation_members m
      where m.conversation_id = thread_id and m.account_id = auth.uid());
  if not found then
    raise exception 'Attachment unavailable' using errcode = '42501';
  end if;
end; $$;

revoke all on function public.set_direct_attachment_preview(uuid, uuid, text) from public, anon, authenticated;
grant execute on function public.set_direct_attachment_preview(uuid, uuid, text) to authenticated;
commit;

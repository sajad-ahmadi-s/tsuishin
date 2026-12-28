begin;

alter table public.direct_attachments
  add column width integer,
  add column height integer,
  add constraint direct_attachment_dimensions_valid check (
    (width is null and height is null) or
    (width is not null and height is not null and width between 1 and 100000 and height between 1 and 100000)
  );

create function public.set_direct_attachment_dimensions(
  thread_id uuid, attachment_id uuid, image_width integer, image_height integer
) returns void language plpgsql security definer set search_path = '' as $$
begin
  if image_width is null or image_height is null or
     image_width not between 1 and 100000 or image_height not between 1 and 100000 then
    raise exception 'Invalid image dimensions' using errcode = '22023';
  end if;
  update public.direct_attachments a
  set width = image_width, height = image_height
  where a.id = attachment_id and a.conversation_id = thread_id
    and a.owner_id = auth.uid()
    and (a.message_id is null or (a.width = image_width and a.height = image_height))
    and a.cleanup_requested_at is null and a.content_type like 'image/%'
    and exists (select 1 from public.conversation_members m
      where m.conversation_id = thread_id and m.account_id = auth.uid());
  if not found then
    raise exception 'Attachment unavailable' using errcode = '42501';
  end if;
end; $$;

revoke all on function public.set_direct_attachment_dimensions(uuid, uuid, integer, integer) from public, anon, authenticated;
grant execute on function public.set_direct_attachment_dimensions(uuid, uuid, integer, integer) to authenticated;
commit;

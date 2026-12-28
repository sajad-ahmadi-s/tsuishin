-- Publish a caption atomically with the attachment. The existing finish
-- function validates membership, ownership and the uploaded object.
create function public.finish_direct_attachment_with_caption(thread_id uuid, attachment_id uuid, caption text)
returns public.messages language plpgsql security definer set search_path = '' as $$
declare saved public.messages;
begin
  if caption is null or char_length(btrim(caption)) not between 1 and 4000 then
    raise exception 'Invalid caption' using errcode = '22023';
  end if;
  saved := public.finish_direct_attachment(thread_id, attachment_id);
  update public.messages set body = btrim(caption)
    where id = saved.id and sender_id = auth.uid()
    returning * into saved;
  return saved;
end; $$;
revoke all on function public.finish_direct_attachment_with_caption(uuid, uuid, text) from public, anon;
grant execute on function public.finish_direct_attachment_with_caption(uuid, uuid, text) to authenticated;

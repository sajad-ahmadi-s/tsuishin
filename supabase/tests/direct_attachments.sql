-- Synthetic fixtures only. All changes are rolled back.
begin;
insert into auth.users(id) values
 ('f4100000-0000-4000-8000-000000000001'),
 ('f4100000-0000-4000-8000-000000000002'),
 ('f4100000-0000-4000-8000-000000000003');
insert into public.profiles(id,display_name) values
 ('f4100000-0000-4000-8000-000000000001','Attachment A'),
 ('f4100000-0000-4000-8000-000000000002','Attachment B'),
 ('f4100000-0000-4000-8000-000000000003','Outsider');
set local role authenticated;
select set_config('request.jwt.claim.sub','f4100000-0000-4000-8000-000000000001',true);
select set_config('fixture.thread',public.open_direct('f4100000-0000-4000-8000-000000000002')::text,true);
select set_config('fixture.object',public.reserve_direct_attachment(current_setting('fixture.thread')::uuid,
 'f4200000-0000-4000-8000-000000000001','image.png','image/png',4),true);
select public.reserve_direct_attachment(current_setting('fixture.thread')::uuid,
 'f4200000-0000-4000-8000-000000000012','old.txt','text/plain',4);
reset role;
update public.direct_attachments set created_at = clock_timestamp() - interval '25 hours'
 where id = 'f4200000-0000-4000-8000-000000000012';
set local role authenticated;
do $$ begin
  if not exists (select 1 from public.direct_attachment_cleanup_candidates()
    where attachment_id = 'f4200000-0000-4000-8000-000000000012') then
    raise exception 'Abandoned upload not found';
  end if;
  if exists (select 1 from public.direct_attachment_cleanup_candidates()
    where attachment_id = 'f4200000-0000-4000-8000-000000000001') then
    raise exception 'Active upload selected for cleanup';
  end if;
  begin
    perform public.reserve_direct_attachment(current_setting('fixture.thread')::uuid,
      'f4200000-0000-4000-8000-000000000010','../unsafe.txt','text/plain',4);
    raise exception 'Path accepted as filename';
  exception when invalid_parameter_value then null; end;
  begin
    perform public.reserve_direct_attachment(current_setting('fixture.thread')::uuid,
      'f4200000-0000-4000-8000-000000000011',chr(92) || 'unsafe.txt','text/plain',4);
    raise exception 'Backslash accepted in filename';
  exception when invalid_parameter_value then null; end;
  if public.direct_attachment_published(current_setting('fixture.thread')::uuid,
    'f4200000-0000-4000-8000-000000000001') then
    raise exception 'Pending upload reported as sent';
  end if;
  begin
    perform public.finish_direct_attachment(current_setting('fixture.thread')::uuid,
      'f4200000-0000-4000-8000-000000000001');
    raise exception 'Missing object accepted';
  exception when invalid_parameter_value then null; end;
  begin
    perform public.reserve_direct_attachment(current_setting('fixture.thread')::uuid,
      'f4200000-0000-4000-8000-000000000001','different.png','image/png',4);
    raise exception 'Reservation identity reuse accepted';
  exception when unique_violation then null; end;
end $$;
insert into storage.objects(bucket_id,name,metadata)
values ('direct-attachments',current_setting('fixture.object'),'{"size":4,"mimetype":"image/png"}'::jsonb);
select set_config('request.jwt.claim.sub','f4100000-0000-4000-8000-000000000002',true);
do $$ begin
  if exists (select 1 from public.direct_attachment_cleanup_candidates()) then
    raise exception 'Another owner cleanup exposed';
  end if;
  if exists(select 1 from storage.objects where bucket_id='direct-attachments' and name=current_setting('fixture.object')) then
    raise exception 'Pending object exposed to peer';
  end if;
  begin
    perform public.finish_direct_attachment(current_setting('fixture.thread')::uuid,
      'f4200000-0000-4000-8000-000000000001');
    raise exception 'Peer finalized another upload';
  exception when insufficient_privilege then null; end;
end $$;
select set_config('request.jwt.claim.sub','f4100000-0000-4000-8000-000000000001',true);
select public.finish_direct_attachment(current_setting('fixture.thread')::uuid,'f4200000-0000-4000-8000-000000000001');
select public.finish_direct_attachment(current_setting('fixture.thread')::uuid,'f4200000-0000-4000-8000-000000000001');
do $$ begin
  if not public.direct_attachment_published(current_setting('fixture.thread')::uuid,
    'f4200000-0000-4000-8000-000000000001') then
    raise exception 'Published upload reported as pending';
  end if;
  if not exists (select 1 from public.direct_inbox_attachment_types()
    where conversation_id = current_setting('fixture.thread')::uuid and content_type = 'image/png') then
    raise exception 'Photo inbox preview unavailable';
  end if;
  if (select count(*) from public.messages where id='f4200000-0000-4000-8000-000000000001') <> 1 then
    raise exception 'Retry created duplicate attachment messages';
  end if;
end $$;
select set_config('request.jwt.claim.sub','f4100000-0000-4000-8000-000000000002',true);
do $$ begin
  if not exists(select 1 from public.direct_attachments a
    join public.messages m on m.id = a.message_id
    where a.object_path = current_setting('fixture.object') and not m.deleted) then
    raise exception 'Published profile attachment unavailable to peer';
  end if;
  if not exists(select 1 from storage.objects where bucket_id='direct-attachments' and name=current_setting('fixture.object')) then
    raise exception 'Published object unavailable to peer';
  end if;
end $$;
select set_config('request.jwt.claim.sub','f4100000-0000-4000-8000-000000000003',true);
do $$ begin
  if exists(select 1 from public.direct_attachments where object_path=current_setting('fixture.object')) then
    raise exception 'Profile attachment exposed to outsider';
  end if;
  if exists(select 1 from storage.objects where bucket_id='direct-attachments' and name=current_setting('fixture.object')) then
    raise exception 'Object exposed to outsider';
  end if;
  begin
    perform public.reserve_direct_attachment(current_setting('fixture.thread')::uuid,
      'f4200000-0000-4000-8000-000000000002','other.pdf','application/pdf',4);
    raise exception 'Outsider reserved upload';
  exception when insufficient_privilege then null; end;
end $$;
select set_config('request.jwt.claim.sub','f4100000-0000-4000-8000-000000000001',true);
select public.delete_direct_message(current_setting('fixture.thread')::uuid,'f4200000-0000-4000-8000-000000000001');
do $$ begin
  if exists(select 1 from storage.objects where bucket_id='direct-attachments' and name=current_setting('fixture.object')) then
    raise exception 'Deleted message object remains visible';
  end if;
  if exists(select 1 from public.direct_attachments where object_path=current_setting('fixture.object')) then
    raise exception 'Deleted profile attachment remains visible';
  end if;
  if exists (select 1 from public.direct_inbox_attachment_types()
    where conversation_id = current_setting('fixture.thread')::uuid) then
    raise exception 'Deleted attachment still has an inbox preview';
  end if;
end $$;
select set_config('fixture.cancel_object',public.reserve_direct_attachment(current_setting('fixture.thread')::uuid,
 'f4200000-0000-4000-8000-000000000003','cancel.pdf','application/pdf',4),true);
insert into storage.objects(bucket_id,name,metadata)
values ('direct-attachments',current_setting('fixture.cancel_object'),'{"size":5,"mimetype":"application/pdf"}'::jsonb);
do $$ begin
  begin
    perform public.finish_direct_attachment(current_setting('fixture.thread')::uuid,
      'f4200000-0000-4000-8000-000000000003');
    raise exception 'Mismatched upload size accepted';
  exception when invalid_parameter_value then null; end;
end $$;
select public.claim_direct_attachment_cleanup(current_setting('fixture.thread')::uuid,'f4200000-0000-4000-8000-000000000003');
do $$ begin
  begin
    perform public.cancel_direct_attachment(current_setting('fixture.thread')::uuid,
      'f4200000-0000-4000-8000-000000000003');
    raise exception 'Cancellation orphaned uploaded object';
  exception when object_not_in_prerequisite_state then null; end;
  if public.can_upload_direct_attachment(current_setting('fixture.cancel_object')) then
    raise exception 'Claimed attachment still accepts uploads';
  end if;
end $$;
select public.reserve_direct_attachment(current_setting('fixture.thread')::uuid,
 'f4200000-0000-4000-8000-000000000004','empty.pdf','application/pdf',4);
select public.claim_direct_attachment_cleanup(current_setting('fixture.thread')::uuid,'f4200000-0000-4000-8000-000000000004');
select public.cancel_direct_attachment(current_setting('fixture.thread')::uuid,'f4200000-0000-4000-8000-000000000004');
reset role;
rollback;
select 'Attachment authorization checks passed' as result;

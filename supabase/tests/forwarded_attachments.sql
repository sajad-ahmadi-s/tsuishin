-- Synthetic fixtures only. All changes are rolled back.
begin;
insert into auth.users(id) values
 ('f7600000-0000-4000-8000-000000000001'),
 ('f7600000-0000-4000-8000-000000000002'),
 ('f7600000-0000-4000-8000-000000000003');
insert into public.profiles(id, display_name) values
 ('f7600000-0000-4000-8000-000000000001','Forward A'),
 ('f7600000-0000-4000-8000-000000000002','Forward B'),
 ('f7600000-0000-4000-8000-000000000003','Forward C');
set local role authenticated;
select set_config('request.jwt.claim.sub','f7600000-0000-4000-8000-000000000001',true);
select set_config('fixture.source',public.open_direct('f7600000-0000-4000-8000-000000000002')::text,true);
select set_config('fixture.target',public.open_direct('f7600000-0000-4000-8000-000000000003')::text,true);
select set_config('fixture.original',public.reserve_direct_attachment(current_setting('fixture.source')::uuid,
 'f7700000-0000-4000-8000-000000000001','photo.png','image/png',4),true);
select set_config('fixture.copy',public.reserve_direct_attachment(current_setting('fixture.target')::uuid,
 'f7700000-0000-4000-8000-000000000002','photo.png','image/png',4),true);
insert into storage.objects(bucket_id,name,metadata) values
 ('direct-attachments',current_setting('fixture.original'),'{"size":4,"mimetype":"image/png"}'),
 ('direct-attachments',current_setting('fixture.copy'),'{"size":4,"mimetype":"image/png"}');
select public.finish_direct_attachment(current_setting('fixture.source')::uuid,'f7700000-0000-4000-8000-000000000001');
do $$ begin
  begin
    perform public.forward_direct_message(current_setting('fixture.source')::uuid,
      'f7700000-0000-4000-8000-000000000001',current_setting('fixture.target')::uuid,
      'f7700000-0000-4000-8000-000000000003');
    raise exception 'Filename-only forward accepted';
  exception when invalid_parameter_value then null; end;
end $$;
select set_config('request.jwt.claim.sub','f7600000-0000-4000-8000-000000000002',true);
do $$ begin
  begin
    perform public.finish_forwarded_attachment(current_setting('fixture.target')::uuid,
      'f7700000-0000-4000-8000-000000000002',current_setting('fixture.source')::uuid,
      'f7700000-0000-4000-8000-000000000001');
    raise exception 'Nonmember forward accepted';
  exception when insufficient_privilege then null; end;
end $$;
select set_config('request.jwt.claim.sub','f7600000-0000-4000-8000-000000000001',true);
select public.finish_forwarded_attachment(current_setting('fixture.target')::uuid,
 'f7700000-0000-4000-8000-000000000002',current_setting('fixture.source')::uuid,
 'f7700000-0000-4000-8000-000000000001');
select public.delete_direct_message(current_setting('fixture.source')::uuid,'f7700000-0000-4000-8000-000000000001');
select public.finish_forwarded_attachment(current_setting('fixture.target')::uuid,
 'f7700000-0000-4000-8000-000000000002',current_setting('fixture.source')::uuid,
 'f7700000-0000-4000-8000-000000000001');
select set_config('request.jwt.claim.sub','f7600000-0000-4000-8000-000000000003',true);
do $$ begin
  if not exists (select 1 from public.messages where id='f7700000-0000-4000-8000-000000000002'
    and forwarded_from='Forward A' and not deleted) then raise exception 'Forward missing'; end if;
  if not exists (select 1 from public.direct_attachments where message_id='f7700000-0000-4000-8000-000000000002'
    and object_path=current_setting('fixture.copy')) then raise exception 'Independent attachment missing'; end if;
  if exists (select 1 from public.direct_attachments where object_path=current_setting('fixture.original')) then
    raise exception 'Source attachment leaked'; end if;
end $$;
select set_config('request.jwt.claim.sub','f7600000-0000-4000-8000-000000000001',true);
select set_config('fixture.document',public.reserve_direct_attachment(current_setting('fixture.source')::uuid,
 'f7700000-0000-4000-8000-000000000004','report.pdf','application/pdf',4),true);
select set_config('fixture.document_copy',public.reserve_direct_attachment(current_setting('fixture.target')::uuid,
 'f7700000-0000-4000-8000-000000000005','report.pdf','application/pdf',4),true);
insert into storage.objects(bucket_id,name,metadata) values
 ('direct-attachments',current_setting('fixture.document'),'{"size":4,"mimetype":"application/pdf"}'),
 ('direct-attachments',current_setting('fixture.document_copy'),'{"size":4,"mimetype":"application/pdf"}');
select public.finish_direct_attachment(current_setting('fixture.source')::uuid,'f7700000-0000-4000-8000-000000000004');
select public.finish_forwarded_attachment(current_setting('fixture.target')::uuid,
 'f7700000-0000-4000-8000-000000000005',current_setting('fixture.source')::uuid,
 'f7700000-0000-4000-8000-000000000004');
select set_config('request.jwt.claim.sub','f7600000-0000-4000-8000-000000000003',true);
do $$ begin
  if not exists (select 1 from public.direct_attachments where message_id='f7700000-0000-4000-8000-000000000005'
    and content_type='application/pdf' and object_path=current_setting('fixture.document_copy')) then
    raise exception 'Forwarded document unavailable';
  end if;
end $$;
rollback;

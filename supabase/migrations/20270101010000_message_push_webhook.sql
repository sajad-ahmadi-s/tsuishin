begin;
create extension if not exists pg_net;

-- Keep the endpoint and shared secret project-specific. Fresh deployments
-- leave the hook inactive until the two Vault entries are provisioned.
create function public.notify_message_push() returns trigger
language plpgsql security definer set search_path='' as $$
declare
  endpoint text;
  webhook_secret text;
begin
  if new.deleted or not exists (
    select 1 from public.conversation_members m
    join public.push_devices d on d.account_id=m.account_id
    where m.conversation_id=new.conversation_id and m.account_id<>new.sender_id
      and not (new.conversation_id=any(d.muted))
  ) then return new; end if;
  select decrypted_secret into endpoint from vault.decrypted_secrets
    where name='tsuishin_push_url';
  select decrypted_secret into webhook_secret from vault.decrypted_secrets
    where name='tsuishin_push_webhook';
  if endpoint is null or webhook_secret is null then return new; end if;

  perform net.http_post(
    url:=endpoint,
    headers:=jsonb_build_object('Content-Type','application/json','x-push-secret',webhook_secret),
    body:=jsonb_build_object('type','INSERT','schema','public','table','messages',
                             'record',jsonb_build_object('id',new.id)),
    timeout_milliseconds:=15000
  );
  return new;
exception when others then
  -- An unavailable notification service must not abort the message insert.
  raise warning 'Push enqueue failed for message % (SQLSTATE %)',new.id,sqlstate;
  return new;
end;
$$;
revoke all on function public.notify_message_push() from public,anon,authenticated;
create trigger tsuishin_message_push after insert on public.messages
  for each row execute function public.notify_message_push();
commit;

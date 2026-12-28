begin;

-- Object names are server-generated and never exposed as public URLs.
insert into storage.buckets (id, name, public, file_size_limit)
values ('direct-attachments', 'direct-attachments', false, 20971520);

create table public.direct_attachments (
  id uuid primary key,
  conversation_id uuid not null,
  owner_id uuid not null,
  object_path text not null unique,
  file_name text not null check (
    char_length(btrim(file_name)) between 1 and 160
    and file_name !~ '[[:cntrl:]]'
    and position('/' in file_name) = 0 and position(chr(92) in file_name) = 0
  ),
  content_type text not null check (
    char_length(content_type) between 3 and 127
    and content_type ~ '^[a-zA-Z0-9!#$&^_.+-]+/[a-zA-Z0-9!#$&^_.+-]+$'
  ),
  size_bytes bigint not null check (size_bytes between 1 and 20971520),
  message_id uuid unique references public.messages(id) on delete cascade,
  cleanup_requested_at timestamptz,
  created_at timestamptz not null default clock_timestamp(),
  foreign key (conversation_id, owner_id)
    references public.conversation_members(conversation_id, account_id) on delete cascade
);

alter table public.direct_attachments enable row level security;
revoke all on public.direct_attachments from public, anon, authenticated;
grant select on public.direct_attachments to authenticated;

create policy direct_attachments_read on public.direct_attachments
for select to authenticated using (
  (message_id is null and owner_id = (select auth.uid()))
  or (message_id is not null and exists (
    select 1 from public.messages m
    where m.id = direct_attachments.message_id and not m.deleted
      and m.conversation_id = direct_attachments.conversation_id
  ))
);

-- Hold a row lock through the Storage insert transaction. This prevents a
-- concurrent cancellation from removing the reservation while upload commits.
create function public.can_upload_direct_attachment(path text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare allowed boolean;
begin
  select true into allowed from public.direct_attachments a
    where a.object_path = path and a.owner_id = auth.uid() and a.message_id is null
      and a.cleanup_requested_at is null
      and exists (select 1 from public.conversation_members member
        where member.conversation_id = a.conversation_id and member.account_id = auth.uid())
    for key share of a;
  return coalesce(allowed, false);
end; $$;
revoke execute on function public.can_upload_direct_attachment(text) from public, anon, authenticated;
grant execute on function public.can_upload_direct_attachment(text) to authenticated;

create policy direct_attachment_upload on storage.objects
for insert to authenticated with check (
  bucket_id = 'direct-attachments' and public.can_upload_direct_attachment(name)
);

create policy direct_attachment_download on storage.objects
for select to authenticated using (
  bucket_id = 'direct-attachments' and exists (
    select 1 from public.direct_attachments a where a.object_path = name
  )
);

-- Storage API removes the physical bytes; the reservation can then be cancelled.
create policy direct_attachment_cancel_upload on storage.objects
for delete to authenticated using (
  bucket_id = 'direct-attachments' and exists (
    select 1 from public.direct_attachments a
    where a.object_path = name and a.owner_id = (select auth.uid())
      and a.message_id is null and a.cleanup_requested_at is not null
  )
);

create function public.reserve_direct_attachment(
  thread_id uuid, attachment_id uuid, name text, mime text, bytes bigint
) returns text language plpgsql security definer set search_path = '' as $$
declare actor uuid := auth.uid(); saved public.direct_attachments; path text;
begin
  if actor is null or attachment_id is null or not exists (
    select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = actor
  ) then raise exception 'Conversation unavailable' using errcode = '42501'; end if;
  if name is null or char_length(btrim(name)) not between 1 and 160
    or name ~ '[[:cntrl:]]' or position('/' in name) > 0
    or position(chr(92) in name) > 0
    or mime is null or char_length(mime) not between 3 and 127
    or mime !~ '^[a-zA-Z0-9!#$&^_.+-]+/[a-zA-Z0-9!#$&^_.+-]+$'
    or bytes is null or bytes not between 1 and 20971520 then
    raise exception 'Invalid attachment' using errcode = '22023';
  end if;
  path := thread_id::text || '/' || actor::text || '/' || attachment_id::text;
  if exists (select 1 from public.messages where id = attachment_id)
    and not exists (select 1 from public.direct_attachments where id = attachment_id) then
    raise exception 'Attachment ID already used' using errcode = '23505';
  end if;
  insert into public.direct_attachments
    (id, conversation_id, owner_id, object_path, file_name, content_type, size_bytes)
  values (attachment_id, thread_id, actor, path, name, mime, bytes)
  on conflict (id) do nothing returning * into saved;
  if not found then
    select * into saved from public.direct_attachments where id = attachment_id;
    if saved.conversation_id is distinct from thread_id or saved.owner_id is distinct from actor
      or saved.file_name is distinct from name or saved.content_type is distinct from mime
      or saved.size_bytes is distinct from bytes then
      raise exception 'Attachment ID already used' using errcode = '23505';
    end if;
  end if;
  return path;
end; $$;

create function public.finish_direct_attachment(thread_id uuid, attachment_id uuid)
returns public.messages language plpgsql security definer set search_path = '' as $$
declare actor uuid := auth.uid(); a public.direct_attachments; saved public.messages;
begin
  if actor is null or not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = actor) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  perform 1 from public.conversations where id = thread_id for update;
  select * into a from public.direct_attachments where id = attachment_id for update;
  if not found or a.conversation_id <> thread_id or a.owner_id <> actor then
    raise exception 'Attachment unavailable' using errcode = '42501';
  end if;
  if a.message_id is not null then
    select * into strict saved from public.messages where id = a.message_id;
    return saved;
  end if;
  if a.cleanup_requested_at is not null then
    raise exception 'Attachment upload cancelled' using errcode = '55000';
  end if;
  if not exists (select 1 from storage.objects o where o.bucket_id = 'direct-attachments'
    and o.name = a.object_path and (o.metadata->>'size')::bigint = a.size_bytes
    and o.metadata->>'mimetype' = a.content_type) then
    raise exception 'Attachment upload unavailable' using errcode = '22023';
  end if;
  insert into public.messages (id, conversation_id, sender_id, body)
  values (a.id, thread_id, actor, a.file_name) returning * into saved;
  update public.direct_attachments set message_id = saved.id where id = a.id;
  update public.conversations set activity_at = saved.sent_at where id = thread_id;
  return saved;
end; $$;

-- Used only to resolve a cancellation that races a completed publication.
create function public.direct_attachment_published(thread_id uuid, attachment_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null or not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  return exists (select 1 from public.direct_attachments a
    join public.messages m on m.id = a.message_id
    where a.id = attachment_id and a.conversation_id = thread_id
      and a.owner_id = auth.uid() and not m.deleted);
end; $$;

-- Recover abandoned uploads and deleted-message objects when their owner returns.
create function public.direct_attachment_cleanup_candidates()
returns table (thread_id uuid, attachment_id uuid)
language sql security definer set search_path = '' as $$
  select a.conversation_id, a.id from public.direct_attachments a
  where a.owner_id = auth.uid()
    and exists (select 1 from public.conversation_members m
      where m.conversation_id = a.conversation_id and m.account_id = auth.uid())
    and ((a.message_id is null and a.created_at < clock_timestamp() - interval '24 hours')
      or exists (select 1 from public.messages m where m.id = a.message_id and m.deleted))
  order by a.created_at
  limit 50;
$$;

-- Claiming locks out new uploads before the Storage API deletes any bytes.
create function public.claim_direct_attachment_cleanup(thread_id uuid, attachment_id uuid)
returns text language plpgsql security definer set search_path = '' as $$
declare a public.direct_attachments;
begin
  select * into a from public.direct_attachments where id = attachment_id for update;
  if not found then
    if exists (select 1 from public.messages m join public.conversation_members member
      on member.conversation_id = m.conversation_id and member.account_id = auth.uid()
      where m.id = attachment_id and m.conversation_id = thread_id
        and m.sender_id = auth.uid() and m.deleted) then
      return null;
    end if;
    raise exception 'Attachment unavailable' using errcode = '42501';
  end if;
  if a.owner_id is distinct from auth.uid() or a.conversation_id <> thread_id
    or not exists (select 1 from public.conversation_members
      where conversation_id = thread_id and account_id = auth.uid())
    or (a.message_id is not null and not exists (select 1 from public.messages
      where id = a.message_id and conversation_id = thread_id and deleted)) then
    raise exception 'Attachment unavailable' using errcode = '42501';
  end if;
  update public.direct_attachments set cleanup_requested_at = coalesce(cleanup_requested_at, clock_timestamp())
    where id = a.id;
  return a.object_path;
end; $$;

create function public.cancel_direct_attachment(thread_id uuid, attachment_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare a public.direct_attachments;
begin
  select * into a from public.direct_attachments where id = attachment_id for update;
  if not found or a.owner_id is distinct from auth.uid() or a.conversation_id <> thread_id
    or a.cleanup_requested_at is null or (a.message_id is not null and not exists (
      select 1 from public.messages where id = a.message_id and conversation_id = thread_id and deleted
    )) or not exists (select 1 from public.conversation_members
      where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Attachment unavailable' using errcode = '42501';
  end if;
  if exists (select 1 from storage.objects where bucket_id = 'direct-attachments'
    and name = a.object_path) then
    raise exception 'Delete uploaded object before cancelling' using errcode = '55000';
  end if;
  delete from public.direct_attachments where id = a.id;
end; $$;

revoke execute on function public.reserve_direct_attachment(uuid, uuid, text, text, bigint),
  public.finish_direct_attachment(uuid, uuid), public.claim_direct_attachment_cleanup(uuid, uuid),
  public.cancel_direct_attachment(uuid, uuid), public.direct_attachment_published(uuid, uuid)
  from public, anon, authenticated;
grant execute on function public.reserve_direct_attachment(uuid, uuid, text, text, bigint),
  public.finish_direct_attachment(uuid, uuid), public.claim_direct_attachment_cleanup(uuid, uuid),
  public.cancel_direct_attachment(uuid, uuid), public.direct_attachment_published(uuid, uuid)
  to authenticated;
revoke execute on function public.direct_attachment_cleanup_candidates() from public, anon, authenticated;
grant execute on function public.direct_attachment_cleanup_candidates() to authenticated;
commit;

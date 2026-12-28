begin;

-- Equal endpoints represent a private self-chat. open_direct still rejects self.
alter table public.conversations drop constraint conversations_check,
  add constraint conversations_ordered check (participant_low <= participant_high);
create function public.open_saved_messages() returns uuid
language plpgsql security definer set search_path = '' as $$
declare actor uuid := auth.uid(); thread uuid;
begin
  if actor is null then raise insufficient_privilege; end if;
  insert into public.conversations(participant_low,participant_high) values(actor,actor)
    on conflict (participant_low,participant_high) do nothing;
  select id into strict thread from public.conversations
    where participant_low=actor and participant_high=actor;
  insert into public.conversation_members(conversation_id, account_id)
    values(thread,actor) on conflict do nothing;
  return thread;
end;
$$;

alter table public.messages add column edited_at timestamptz;
create function public.edit_chat_message(thread_id uuid, target_id uuid, new_body text)
returns public.messages language plpgsql security definer set search_path = '' as $$
declare result public.messages;
begin
  update public.messages m set body=btrim(new_body),edited_at=clock_timestamp()
  where m.id=target_id and m.conversation_id=thread_id and m.sender_id=auth.uid()
    and not m.deleted and m.forwarded_from is null
    and not exists(select from public.direct_attachments a where a.message_id=m.id)
    and exists(select from public.conversation_members c where c.account_id=auth.uid() and c.conversation_id=thread_id)
  returning m.* into result;
  if not found then raise insufficient_privilege; end if;
  return result;
end;
$$;

-- Invoker rights preserve the membership policies on messages and files.
create function public.search_all_chats(term text, category text, author uuid,
  since_time timestamptz, until_time timestamptz, cursor_sequence bigint)
returns setof public.messages language sql stable security invoker set search_path = '' as $$
  select m.* from public.messages m
  left join public.direct_attachments a on a.message_id=m.id
  where not m.deleted and (cursor_sequence is null or m.sequence<cursor_sequence)
    and (author is null or m.sender_id=author)
    and (since_time is null or m.sent_at>=since_time)
    and (until_time is null or m.sent_at<until_time)
    and char_length(term)<=128
    and (strpos(lower(m.body),lower(term))>0 or strpos(lower(a.file_name),lower(term))>0)
    and case category
      when 'all' then true
      when 'media' then a.content_type ~ '^(image|video)/'
      when 'files' then a.id is not null and a.content_type !~ '^(image|video)/'
      when 'links' then m.body ~* 'https?://'
      else false end
  order by m.sequence desc limit 31;
$$;

create table public.chat_typing(
  conversation_id uuid not null,
  account_id uuid not null,
  expires_at timestamptz not null,
  primary key(conversation_id,account_id),
  foreign key (conversation_id,account_id) references public.conversation_members on delete cascade
);
alter table public.chat_typing enable row level security;
revoke all on public.chat_typing from public,anon,authenticated;
grant select on public.chat_typing to authenticated;
create policy typing_members on public.chat_typing for select to authenticated
  using(exists(select from public.conversation_members c where c.conversation_id=chat_typing.conversation_id and c.account_id=(select auth.uid())));
create function public.set_chat_typing(thread_id uuid, active boolean) returns void
language sql security definer set search_path = '' as $$
  insert into public.chat_typing values(thread_id,auth.uid(),
    case when active then clock_timestamp()+interval '5 seconds' else '-infinity'::timestamptz end)
    on conflict(conversation_id,account_id) do update set expires_at=excluded.expires_at;
$$;
alter publication supabase_realtime add table public.chat_typing;
revoke execute on function public.open_saved_messages(),public.edit_chat_message(uuid,uuid,text),
  public.search_all_chats(text,text,uuid,timestamptz,timestamptz,bigint),public.set_chat_typing(uuid,boolean) from public,anon;
grant execute on function public.open_saved_messages(),public.edit_chat_message(uuid,uuid,text),
  public.search_all_chats(text,text,uuid,timestamptz,timestamptz,bigint),public.set_chat_typing(uuid,boolean) to authenticated;
commit;

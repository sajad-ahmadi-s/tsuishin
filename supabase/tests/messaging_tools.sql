begin;
insert into auth.users(id) values ('a0000000-0000-0000-0000-000000000011'),('b0000000-0000-0000-0000-000000000011');
insert into public.profiles(id,display_name) values ('a0000000-0000-0000-0000-000000000011','One'),('b0000000-0000-0000-0000-000000000011','Two');
set local role authenticated;
set local request.jwt.claim.sub='a0000000-0000-0000-0000-000000000011';
do $$
declare
  saved uuid := public.open_saved_messages();
  peer uuid := 'b0000000-0000-0000-0000-000000000011';
  chat uuid := public.open_direct(peer);
  note uuid := gen_random_uuid();
  shared uuid := gen_random_uuid();
  forwarded uuid := gen_random_uuid();
begin
  if saved <> public.open_saved_messages() then raise exception 'duplicate self-chat'; end if;
  perform public.send_direct(saved,note,'private memo');
  perform public.send_direct(chat,shared,'initial');
  perform public.edit_chat_message(chat,shared,'https://example.test/updated');
  if not exists(select from public.search_all_chats('updated','links',auth.uid(),null,null,null)
    where id=shared and edited_at is not null) then raise exception 'missing edit'; end if;
  if not exists(select from public.direct_inbox() where id=saved) then raise exception 'missing saved chat'; end if;
  perform public.forward_direct_message(chat,shared,saved,forwarded);
  if not exists(select from public.messages where id=forwarded and conversation_id=saved
      and body='https://example.test/updated') then raise exception 'forward failed'; end if;
  begin
    perform public.edit_chat_message(saved,forwarded,'modified copy');
    raise exception 'forward edit allowed';
  exception when insufficient_privilege then null;
  end;
  perform public.set_chat_typing(chat,true);
  perform public.set_chat_typing(chat,false);
  if exists(select from public.chat_typing where conversation_id=chat and expires_at>now())
    then raise exception 'typing did not clear'; end if;
  perform public.set_chat_typing(chat,true);
  perform public.set_chat_typing(saved,true);
  perform set_config('request.jwt.claim.sub',peer::text,true);
  if exists(select from public.search_all_chats('private','all',null,null,null,null) where id=note)
    or exists(select from public.chat_typing where conversation_id=saved) then raise exception 'private data exposed'; end if;
  if not exists(select from public.chat_typing where conversation_id=chat and expires_at>now()) then raise exception 'missing typing'; end if;
  begin
    perform public.edit_chat_message(chat,shared,'forged');
    raise exception 'peer edit allowed';
  exception when insufficient_privilege then null;
  end;
end;
$$;
rollback;

begin;
create table public.message_reactions (
  conversation_id uuid not null references public.conversations on delete cascade,
  message_id uuid not null references public.messages on delete cascade,
  actor_id uuid not null references public.profiles on delete cascade,
  emoji text not null check (emoji in ('👍','❤️','😂','😮','😢','🙏')),
  primary key (conversation_id, message_id, actor_id, emoji)
);
alter table public.message_reactions enable row level security;
revoke all on public.message_reactions from public, anon, authenticated;
grant select on public.message_reactions to authenticated;
create policy member_reaction_read on public.message_reactions
  for select to authenticated using (exists (
    select 1 from public.conversation_members member
    where member.conversation_id = message_reactions.conversation_id
      and member.account_id = (select auth.uid())
  ));

create function public.direct_reactions(thread_id uuid, message_ids uuid[])
returns table(message_id uuid, emoji text, reaction_count bigint, selected boolean)
language plpgsql stable security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  return query select reaction.message_id, reaction.emoji,
      count(*), bool_or(reaction.actor_id = auth.uid())
    from public.message_reactions reaction
    where reaction.conversation_id = thread_id and reaction.message_id = any(message_ids)
    group by reaction.message_id, reaction.emoji order by reaction.message_id, reaction.emoji;
end;
$$;

create function public.set_direct_reaction(
  thread_id uuid, target_id uuid, reaction_emoji text, is_selected boolean
) returns void language plpgsql security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.conversation_members
    where conversation_id = thread_id and account_id = auth.uid()) then
    raise exception 'Conversation unavailable' using errcode = '42501';
  end if;
  if reaction_emoji is null or reaction_emoji not in ('👍','❤️','😂','😮','😢','🙏')
    or is_selected is null or not exists (select 1 from public.messages
      where id = target_id and conversation_id = thread_id) then
    raise exception 'Invalid reaction' using errcode = '22023';
  end if;
  perform 1 from public.conversations where id = thread_id for update;
  if is_selected then
    insert into public.message_reactions(conversation_id,message_id,actor_id,emoji)
    values(thread_id,target_id,auth.uid(),reaction_emoji) on conflict do nothing;
  else
    delete from public.message_reactions where conversation_id = thread_id
      and message_id = target_id and actor_id = auth.uid() and emoji = reaction_emoji;
  end if;
  if found then
    -- Invalidate authorized clients for additions and removals without reordering.
    update public.conversations set activity_at = activity_at where id = thread_id;
  end if;
end;
$$;
revoke execute on function public.direct_reactions(uuid,uuid[]),
  public.set_direct_reaction(uuid,uuid,text,boolean) from public,anon,authenticated;
grant execute on function public.direct_reactions(uuid,uuid[]),
  public.set_direct_reaction(uuid,uuid,text,boolean) to authenticated;
commit;

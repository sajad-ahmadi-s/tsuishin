begin;
-- Keep one deterministic existing choice when upgrading accounts that had several.
delete from public.message_reactions a using public.message_reactions b
where a.conversation_id=b.conversation_id and a.message_id=b.message_id and a.actor_id=b.actor_id and a.emoji>b.emoji;
alter table public.message_reactions add constraint one_reaction_per_actor unique(conversation_id,message_id,actor_id);
create or replace function public.set_direct_reaction(thread_id uuid,target_id uuid,reaction_emoji text,is_selected boolean)
returns void language plpgsql security definer set search_path='' as $$
begin
 if not exists(select 1 from public.conversation_members where conversation_id=thread_id and account_id=auth.uid()) then
   raise exception 'Conversation unavailable' using errcode='42501'; end if;
 perform 1 from public.conversations where id=thread_id for update;
 if reaction_emoji is null or is_selected is null or not exists(select 1 from public.reaction_emojis where emoji=reaction_emoji)
   or not exists(select 1 from public.messages where id=target_id and conversation_id=thread_id and not deleted) then
   raise exception 'Invalid reaction' using errcode='22023'; end if;
 if is_selected then
   insert into public.message_reactions(conversation_id,message_id,actor_id,emoji)
   values(thread_id,target_id,auth.uid(),reaction_emoji)
   on conflict(conversation_id,message_id,actor_id) do update set emoji=excluded.emoji
     where message_reactions.emoji is distinct from excluded.emoji;
 else
   delete from public.message_reactions where conversation_id=thread_id and message_id=target_id
     and actor_id=auth.uid() and emoji=reaction_emoji;
 end if;
 if found then update public.conversations set activity_at=activity_at where id=thread_id; end if;
end; $$;
commit;

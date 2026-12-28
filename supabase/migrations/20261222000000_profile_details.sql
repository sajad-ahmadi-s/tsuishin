begin;

create table public.profile_details (
  account_id uuid primary key references public.profiles(id) on delete cascade,
  birth_date date check (birth_date >= date '1900-01-01'),
  bio text check (char_length(bio) <= 160),
  share_email boolean not null default false,
  share_birth_date boolean not null default false,
  share_bio boolean not null default false
);

alter table public.profile_details enable row level security;
revoke all on public.profile_details from public, anon, authenticated;

-- Return private fields to their owner and explicitly shared fields to
-- authenticated viewers. The email comes from the authentication account.
create function public.read_profile_details(target_id uuid)
returns table (
  email text, birth_date date, bio text,
  share_email boolean, share_birth_date boolean, share_bio boolean
) language plpgsql security definer set search_path = '' as $$
declare actor uuid := auth.uid();
begin
  if actor is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  return query
    select
      case when actor = target_id or coalesce(d.share_email, false) then u.email::text end,
      case when actor = target_id or coalesce(d.share_birth_date, false) then d.birth_date end,
      case when actor = target_id or coalesce(d.share_bio, false) then d.bio end,
      case when actor = target_id then coalesce(d.share_email, false) else false end,
      case when actor = target_id then coalesce(d.share_birth_date, false) else false end,
      case when actor = target_id then coalesce(d.share_bio, false) else false end
    from public.profiles p
    join auth.users u on u.id = p.id
    left join public.profile_details d on d.account_id = p.id
    where p.id = target_id;
end; $$;

create function public.save_profile_details(
  new_birth_date date, new_bio text, allow_email boolean,
  allow_birth_date boolean, allow_bio boolean
) returns void language plpgsql security definer set search_path = '' as $$
declare actor uuid := auth.uid();
begin
  if actor is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if (new_birth_date is not null and
      (new_birth_date < date '1900-01-01' or new_birth_date > current_date))
    or char_length(coalesce(new_bio, '')) > 160
    or allow_email is null or allow_birth_date is null or allow_bio is null then
    raise exception 'Invalid profile details' using errcode = '22023';
  end if;
  insert into public.profile_details(account_id, birth_date, bio, share_email, share_birth_date, share_bio)
  values (actor, new_birth_date, nullif(btrim(new_bio), ''), allow_email, allow_birth_date, allow_bio)
  on conflict (account_id) do update set
    birth_date = excluded.birth_date, bio = excluded.bio,
    share_email = excluded.share_email, share_birth_date = excluded.share_birth_date,
    share_bio = excluded.share_bio;
end; $$;

revoke execute on function public.read_profile_details(uuid) from public, anon, authenticated;
revoke execute on function public.save_profile_details(date,text,boolean,boolean,boolean) from public, anon, authenticated;
grant execute on function public.read_profile_details(uuid) to authenticated;
grant execute on function public.save_profile_details(date,text,boolean,boolean,boolean) to authenticated;

commit;

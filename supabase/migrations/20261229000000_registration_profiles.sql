begin;

-- A pending email signup must not appear in the contact directory.
create function public.create_confirmed_profile() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare
  profile_name text := btrim(new.raw_user_meta_data ->> 'display_name');
begin
  if char_length(profile_name) between 1 and 80 then
    insert into public.profiles (id, display_name) values (new.id, profile_name)
    on conflict (id) do nothing;
  end if;
  return new;
end;
$$;
revoke all on function public.create_confirmed_profile() from public;

create trigger create_confirmed_profile
after insert or update of email_confirmed_at on auth.users
for each row when (new.email_confirmed_at is not null)
execute function public.create_confirmed_profile();

commit;

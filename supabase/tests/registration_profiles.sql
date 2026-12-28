begin;

do $$
declare
  pending uuid := gen_random_uuid();
  immediate uuid := gen_random_uuid();
begin
  insert into auth.users(id,raw_user_meta_data,email_confirmed_at) values
    (pending, '{"display_name":"  Aya  "}', null),
    (immediate, '{"display_name":"Mina"}', now());
  if exists(select from public.profiles where id = pending) or
     not exists(select from public.profiles where id = immediate and display_name = 'Mina') then
    raise exception 'Initial confirmation handling failed';
  end if;
  update auth.users set email_confirmed_at = now() where id = pending;
  update auth.users set raw_user_meta_data = '{"display_name":"Overwrite"}',
    email_confirmed_at = now() where id = pending;
  if not exists(select from public.profiles where id = pending and display_name = 'Aya') then
    raise exception 'Confirmation must provision exactly once';
  end if;
end;
$$;

rollback;

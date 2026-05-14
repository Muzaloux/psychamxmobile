create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  requested_role text;
  requested_name text;
  requested_phone text;
begin
  requested_role := coalesce(new.raw_user_meta_data ->> 'role', 'user');
  if requested_role not in ('user', 'professional', 'admin') then
    requested_role := 'user';
  end if;

  requested_name := coalesce(
    new.raw_user_meta_data ->> 'fullName',
    new.raw_user_meta_data ->> 'name'
  );
  requested_phone := new.raw_user_meta_data ->> 'phone';

  insert into public.profiles (
    id,
    email,
    full_name,
    role,
    phone,
    is_verified
  )
  values (
    new.id,
    coalesce(new.email, new.raw_user_meta_data ->> 'email', ''),
    requested_name,
    requested_role,
    requested_phone,
    false
  )
  on conflict (id) do update set
    email = excluded.email,
    full_name = coalesce(public.profiles.full_name, excluded.full_name),
    role = coalesce(public.profiles.role, excluded.role),
    phone = coalesce(public.profiles.phone, excluded.phone);

  insert into public.user_moderation (user_id, violation_count, banned)
  values (new.id, 0, false)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_auth_user();

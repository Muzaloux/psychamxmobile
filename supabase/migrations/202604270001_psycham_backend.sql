create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  email text,
  role text not null default 'user' check (role in ('user', 'professional', 'admin')),
  phone text,
  avatar_url text,
  is_banned boolean not null default false,
  created_at timestamp with time zone not null default now()
);

create table if not exists public.professionals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete set null,
  full_name text not null,
  specialty text not null,
  bio text,
  experience_years int default 0,
  languages text[] default '{}',
  location text,
  phone text,
  price_xaf int not null default 0,
  verified boolean not null default false,
  availability jsonb not null default '{"slots":[]}'::jsonb,
  profile_image_url text,
  created_at timestamp with time zone not null default now()
);

create table if not exists public.professional_documents (
  id uuid primary key default gen_random_uuid(),
  professional_id uuid not null references public.professionals(id) on delete cascade,
  document_type text not null,
  file_url text not null,
  status text not null default 'pending',
  admin_notes text,
  created_at timestamp with time zone not null default now()
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  professional_id uuid not null references public.professionals(id) on delete cascade,
  session_date date not null,
  session_time text not null,
  session_type text not null check (session_type in ('chat', 'audio', 'video', 'physical')),
  status text not null default 'pending',
  price_xaf int not null default 0,
  created_at timestamp with time zone not null default now()
);

create table if not exists public.mood_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  mood text not null,
  note text,
  created_at timestamp with time zone not null default now()
);

create table if not exists public.feed_posts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  image_url text,
  source_url text,
  category text,
  created_at timestamp with time zone not null default now()
);

create table if not exists public.community_posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  anonymous_name text not null default 'Anonymous User',
  content text not null,
  mood_tag text,
  flagged boolean not null default false,
  flagged_words text[] default '{}',
  report_count int not null default 0,
  created_at timestamp with time zone not null default now()
);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.community_posts(id) on delete cascade,
  reported_by uuid not null references public.profiles(id) on delete cascade,
  reason text not null,
  created_at timestamp with time zone not null default now()
);

create table if not exists public.user_moderation (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references public.profiles(id) on delete cascade,
  violation_count int not null default 0,
  banned boolean not null default false,
  banned_reason text,
  banned_at timestamp with time zone
);

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and is_banned = false
  );
$$;

create or replace function public.current_user_not_banned()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and is_banned = false
  );
$$;

create or replace function public.increment_post_report_count(target_post_id uuid)
returns void
language sql
security definer
set search_path = public
as $$
  update public.community_posts
  set report_count = report_count + 1
  where id = target_post_id;
$$;

create or replace function public.record_community_violation()
returns public.user_moderation
language plpgsql
security definer
set search_path = public
as $$
declare
  updated_row public.user_moderation;
  next_count int;
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  insert into public.user_moderation (user_id, violation_count, banned)
  values (auth.uid(), 0, false)
  on conflict (user_id) do nothing;

  select violation_count + 1 into next_count
  from public.user_moderation
  where user_id = auth.uid();

  update public.user_moderation
  set
    violation_count = next_count,
    banned = next_count >= 3,
    banned_reason = case when next_count >= 3 then 'Repeated community safety violations' else banned_reason end,
    banned_at = case when next_count >= 3 then now() else banned_at end
  where user_id = auth.uid()
  returning * into updated_row;

  if updated_row.banned then
    update public.profiles set is_banned = true where id = auth.uid();
  end if;

  return updated_row;
end;
$$;

alter table public.profiles enable row level security;
alter table public.professionals enable row level security;
alter table public.professional_documents enable row level security;
alter table public.bookings enable row level security;
alter table public.mood_logs enable row level security;
alter table public.feed_posts enable row level security;
alter table public.community_posts enable row level security;
alter table public.reports enable row level security;
alter table public.user_moderation enable row level security;

create policy "profiles own read" on public.profiles for select using (id = auth.uid() or public.is_admin());
create policy "profiles own update" on public.profiles for update using (id = auth.uid()) with check (id = auth.uid());
create policy "profiles signup insert" on public.profiles for insert with check (id = auth.uid());
create policy "profiles admin update" on public.profiles for update using (public.is_admin()) with check (public.is_admin());

create policy "verified professionals readable" on public.professionals for select using (verified = true or user_id = auth.uid() or public.is_admin());
create policy "professionals own insert" on public.professionals for insert with check (user_id = auth.uid() and public.current_user_not_banned());
create policy "professionals own update" on public.professionals for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "professionals admin all" on public.professionals for all using (public.is_admin()) with check (public.is_admin());

create policy "documents own read" on public.professional_documents for select using (
  public.is_admin() or exists (select 1 from public.professionals p where p.id = professional_id and p.user_id = auth.uid())
);
create policy "documents own insert" on public.professional_documents for insert with check (
  exists (select 1 from public.professionals p where p.id = professional_id and p.user_id = auth.uid())
);
create policy "documents admin update" on public.professional_documents for update using (public.is_admin()) with check (public.is_admin());

create policy "bookings create own" on public.bookings for insert with check (user_id = auth.uid() and public.current_user_not_banned());
create policy "bookings own or assigned read" on public.bookings for select using (
  user_id = auth.uid()
  or public.is_admin()
  or exists (select 1 from public.professionals p where p.id = professional_id and p.user_id = auth.uid())
);
create policy "bookings admin update" on public.bookings for update using (public.is_admin()) with check (public.is_admin());

create policy "mood own insert" on public.mood_logs for insert with check (user_id = auth.uid() and public.current_user_not_banned());
create policy "mood own read" on public.mood_logs for select using (user_id = auth.uid());

create policy "feed public read" on public.feed_posts for select using (true);
create policy "feed admin write" on public.feed_posts for all using (public.is_admin()) with check (public.is_admin());

create policy "community auth read" on public.community_posts for select using (auth.uid() is not null);
create policy "community auth insert" on public.community_posts for insert with check (user_id = auth.uid() and public.current_user_not_banned());
create policy "community own update" on public.community_posts for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "community own delete" on public.community_posts for delete using (user_id = auth.uid() or public.is_admin());

create policy "reports create auth" on public.reports for insert with check (reported_by = auth.uid() and public.current_user_not_banned());
create policy "reports admin read" on public.reports for select using (public.is_admin());

create policy "moderation own read" on public.user_moderation for select using (user_id = auth.uid() or public.is_admin());
create policy "moderation own insert" on public.user_moderation for insert with check (user_id = auth.uid());
create policy "moderation admin update" on public.user_moderation for update using (public.is_admin()) with check (public.is_admin());
create policy "moderation admin all" on public.user_moderation for all using (public.is_admin()) with check (public.is_admin());

insert into storage.buckets (id, name, public)
values
  ('avatars', 'avatars', true),
  ('professional-documents', 'professional-documents', false),
  ('feed-images', 'feed-images', true)
on conflict (id) do nothing;

create policy "avatar public read" on storage.objects for select using (bucket_id = 'avatars');
create policy "avatar own upload" on storage.objects for insert with check (bucket_id = 'avatars' and auth.uid()::text = (storage.foldername(name))[1]);
create policy "feed images public read" on storage.objects for select using (bucket_id = 'feed-images');
create policy "feed images admin write" on storage.objects for all using (bucket_id = 'feed-images' and public.is_admin()) with check (bucket_id = 'feed-images' and public.is_admin());
create policy "professional docs own upload" on storage.objects for insert with check (bucket_id = 'professional-documents' and auth.uid()::text = (storage.foldername(name))[1]);
create policy "professional docs owner admin read" on storage.objects for select using (
  bucket_id = 'professional-documents' and (auth.uid()::text = (storage.foldername(name))[1] or public.is_admin())
);

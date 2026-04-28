-- Completes the shared PSYCHAM Supabase backend contract used by:
-- 1. Flutter mobile app: users/patients
-- 2. React web dashboard: professionals/admins

alter table public.profiles
  add column if not exists nickname text,
  add column if not exists is_verified boolean default false,
  add column if not exists community_guidelines_accepted boolean default false;

alter table public.professionals
  add column if not exists profession text,
  add column if not exists gender text,
  add column if not exists specialties text[] default '{}',
  add column if not exists session_types text[] default '{chat,voice,video}',
  add column if not exists profile_photo_url text;

update public.professionals
set
  profession = coalesce(profession, specialty),
  profile_photo_url = coalesce(profile_photo_url, profile_image_url),
  specialties = case
    when specialties is null or cardinality(specialties) = 0 then array_remove(array[specialty], null)
    else specialties
  end,
  session_types = case
    when session_types is null or cardinality(session_types) = 0 then array['chat', 'voice', 'video']
    else session_types
  end;

alter table public.bookings
  add column if not exists payment_status text default 'pending',
  add column if not exists booking_reference text;

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  professional_id uuid not null references public.professionals(id) on delete cascade,
  amount_xaf int not null,
  payment_method text not null,
  payment_phone text not null,
  status text not null default 'pending'
    check (status in ('pending', 'confirmed', 'failed', 'cancelled')),
  transaction_reference text,
  created_at timestamp with time zone default now(),
  confirmed_at timestamp with time zone
);

alter table public.bookings
  add column if not exists payment_id uuid references public.payments(id) on delete set null;

create table if not exists public.session_recaps (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  professional_id uuid not null references public.professionals(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  recap_text text,
  next_recommended_step text,
  next_scheduled_date date,
  created_at timestamp with time zone default now()
);

create index if not exists payments_user_id_idx on public.payments(user_id);
create index if not exists payments_professional_id_idx on public.payments(professional_id);
create index if not exists payments_booking_id_idx on public.payments(booking_id);
create unique index if not exists professionals_user_id_unique
  on public.professionals(user_id)
  where user_id is not null;
create unique index if not exists professional_documents_type_unique
  on public.professional_documents(professional_id, document_type);
create index if not exists bookings_payment_status_idx on public.bookings(payment_status);
create index if not exists session_recaps_booking_id_idx on public.session_recaps(booking_id);
create index if not exists session_recaps_user_id_idx on public.session_recaps(user_id);
create index if not exists session_recaps_professional_id_idx on public.session_recaps(professional_id);

alter table public.payments enable row level security;
alter table public.session_recaps enable row level security;

create or replace function public.is_professional()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid()
      and role = 'professional'
      and is_banned = false
  );
$$;

drop policy if exists "feed public read" on public.feed_posts;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'feed_posts'
      and policyname = 'feed authenticated read'
  ) then
    create policy "feed authenticated read"
      on public.feed_posts for select
      using (auth.uid() is not null);
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'bookings'
      and policyname = 'bookings user payment update'
  ) then
    create policy "bookings user payment update"
      on public.bookings for update
      using (user_id = auth.uid())
      with check (user_id = auth.uid());
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'bookings'
      and policyname = 'bookings assigned professional update'
  ) then
    create policy "bookings assigned professional update"
      on public.bookings for update
      using (
        exists (
          select 1 from public.professionals p
          where p.id = professional_id and p.user_id = auth.uid()
        )
      )
      with check (
        exists (
          select 1 from public.professionals p
          where p.id = professional_id and p.user_id = auth.uid()
        )
      );
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'payments'
      and policyname = 'payments user create own'
  ) then
    create policy "payments user create own"
      on public.payments for insert
      with check (user_id = auth.uid() and public.current_user_not_banned());
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'payments'
      and policyname = 'payments own assigned admin read'
  ) then
    create policy "payments own assigned admin read"
      on public.payments for select
      using (
        user_id = auth.uid()
        or public.is_admin()
        or exists (
          select 1 from public.professionals p
          where p.id = professional_id and p.user_id = auth.uid()
        )
      );
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'payments'
      and policyname = 'payments admin update'
  ) then
    create policy "payments admin update"
      on public.payments for update
      using (public.is_admin())
      with check (public.is_admin());
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'session_recaps'
      and policyname = 'session recaps own assigned admin read'
  ) then
    create policy "session recaps own assigned admin read"
      on public.session_recaps for select
      using (
        user_id = auth.uid()
        or public.is_admin()
        or exists (
          select 1 from public.professionals p
          where p.id = professional_id and p.user_id = auth.uid()
        )
      );
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'session_recaps'
      and policyname = 'session recaps professional create'
  ) then
    create policy "session recaps professional create"
      on public.session_recaps for insert
      with check (
        public.is_admin()
        or exists (
          select 1 from public.professionals p
          where p.id = professional_id and p.user_id = auth.uid()
        )
      );
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'session_recaps'
      and policyname = 'session recaps professional update'
  ) then
    create policy "session recaps professional update"
      on public.session_recaps for update
      using (
        public.is_admin()
        or exists (
          select 1 from public.professionals p
          where p.id = professional_id and p.user_id = auth.uid()
        )
      )
      with check (
        public.is_admin()
        or exists (
          select 1 from public.professionals p
          where p.id = professional_id and p.user_id = auth.uid()
        )
      );
  end if;
end $$;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('avatars', 'avatars', true, 5242880, array['image/jpeg', 'image/png', 'image/webp']),
  ('professional-documents', 'professional-documents', false, null, null),
  ('community-uploads', 'community-uploads', true, 5242880, array['image/jpeg', 'image/png', 'image/webp', 'application/pdf']),
  ('feed-images', 'feed-images', true, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'avatar own update'
  ) then
    create policy "avatar own update"
      on storage.objects for update
      using (bucket_id = 'avatars' and auth.uid()::text = (storage.foldername(name))[1])
      with check (bucket_id = 'avatars' and auth.uid()::text = (storage.foldername(name))[1]);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'avatar own delete'
  ) then
    create policy "avatar own delete"
      on storage.objects for delete
      using (bucket_id = 'avatars' and auth.uid()::text = (storage.foldername(name))[1]);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'professional docs own update'
  ) then
    create policy "professional docs own update"
      on storage.objects for update
      using (bucket_id = 'professional-documents' and auth.uid()::text = (storage.foldername(name))[1])
      with check (bucket_id = 'professional-documents' and auth.uid()::text = (storage.foldername(name))[1]);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'professional docs admin all'
  ) then
    create policy "professional docs admin all"
      on storage.objects for all
      using (bucket_id = 'professional-documents' and public.is_admin())
      with check (bucket_id = 'professional-documents' and public.is_admin());
  end if;
end $$;

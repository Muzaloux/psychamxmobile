-- PSYCHAM mobile upload buckets for avatars and anonymous community images.
-- Safe to run after the base schema; it updates buckets and creates missing policies.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('avatars', 'avatars', true, 5242880, array['image/jpeg', 'image/png', 'image/webp']),
  ('community-uploads', 'community-uploads', true, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'avatar public read'
  ) then
    create policy "avatar public read"
      on storage.objects for select
      using (bucket_id = 'avatars');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'avatar own upload'
  ) then
    create policy "avatar own upload"
      on storage.objects for insert
      with check (
        bucket_id = 'avatars'
        and auth.role() = 'authenticated'
        and auth.uid()::text = (storage.foldername(name))[1]
      );
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'avatar own update'
  ) then
    create policy "avatar own update"
      on storage.objects for update
      using (
        bucket_id = 'avatars'
        and auth.role() = 'authenticated'
        and auth.uid()::text = (storage.foldername(name))[1]
      )
      with check (
        bucket_id = 'avatars'
        and auth.role() = 'authenticated'
        and auth.uid()::text = (storage.foldername(name))[1]
      );
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'community uploads public read'
  ) then
    create policy "community uploads public read"
      on storage.objects for select
      using (bucket_id = 'community-uploads');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'community uploads own write'
  ) then
    create policy "community uploads own write"
      on storage.objects for insert
      with check (
        bucket_id = 'community-uploads'
        and auth.role() = 'authenticated'
        and auth.uid()::text = (storage.foldername(name))[1]
      );
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'community uploads own update'
  ) then
    create policy "community uploads own update"
      on storage.objects for update
      using (
        bucket_id = 'community-uploads'
        and auth.role() = 'authenticated'
        and auth.uid()::text = (storage.foldername(name))[1]
      )
      with check (
        bucket_id = 'community-uploads'
        and auth.role() = 'authenticated'
        and auth.uid()::text = (storage.foldername(name))[1]
      );
  end if;
end $$;

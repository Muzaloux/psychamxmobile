-- Dashboard-friendly storage policies for PSYCHAM buckets.
-- These are idempotent wrappers around the policy names commonly created in
-- Supabase Dashboard. Safe to run once after bucket creation.

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'Users can upload avatars'
  ) then
    create policy "Users can upload avatars"
      on storage.objects for insert
      with check (bucket_id = 'avatars' and auth.role() = 'authenticated');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'Users can view avatars'
  ) then
    create policy "Users can view avatars"
      on storage.objects for select
      using (bucket_id = 'avatars');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'Users can upload community files'
  ) then
    create policy "Users can upload community files"
      on storage.objects for insert
      with check (
        bucket_id = 'community-uploads'
        and auth.role() = 'authenticated'
      );
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'Users can view community files'
  ) then
    create policy "Users can view community files"
      on storage.objects for select
      using (bucket_id = 'community-uploads');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'Admins can upload feed images'
  ) then
    create policy "Admins can upload feed images"
      on storage.objects for insert
      with check (bucket_id = 'feed-images' and auth.role() = 'authenticated');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'Users can view feed images'
  ) then
    create policy "Users can view feed images"
      on storage.objects for select
      using (bucket_id = 'feed-images');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'Professionals can upload documents'
  ) then
    create policy "Professionals can upload documents"
      on storage.objects for insert
      with check (
        bucket_id = 'professional-documents'
        and auth.role() = 'authenticated'
      );
  end if;
end $$;

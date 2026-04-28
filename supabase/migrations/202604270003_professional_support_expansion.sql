alter table public.professionals
  add column if not exists profile_photo_url text,
  add column if not exists gender text default 'Prefer not to say',
  add column if not exists profession text,
  add column if not exists specialties text[] default '{}',
  add column if not exists session_types text[] default array['Chat Session', 'Voice Session', 'Video Session'];

update public.professionals
set
  profession = coalesce(profession, specialty),
  profile_photo_url = coalesce(profile_photo_url, profile_image_url),
  specialties = case
    when specialties = '{}' then array['anxiety', 'stress', 'emotional support']
    else specialties
  end
where true;

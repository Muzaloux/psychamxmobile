alter table public.profiles
  add column if not exists nickname text,
  add column if not exists is_verified boolean not null default false,
  add column if not exists community_guidelines_accepted boolean not null default false;

alter table public.community_posts
  add column if not exists category text default 'Reflection',
  add column if not exists file_url text,
  add column if not exists file_type text,
  add column if not exists like_count int not null default 0,
  add column if not exists comment_count int not null default 0;

create table if not exists public.community_comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.community_posts(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  anonymous_name text not null default 'Anonymous User',
  content text not null,
  flagged boolean not null default false,
  flagged_words text[] default '{}',
  created_at timestamp with time zone not null default now()
);

create table if not exists public.community_likes (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.community_posts(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamp with time zone not null default now(),
  unique (post_id, user_id)
);

create table if not exists public.community_reports (
  id uuid primary key default gen_random_uuid(),
  post_id uuid references public.community_posts(id) on delete cascade,
  comment_id uuid references public.community_comments(id) on delete cascade,
  reported_by uuid not null references public.profiles(id) on delete cascade,
  reason text not null,
  created_at timestamp with time zone not null default now(),
  check (post_id is not null or comment_id is not null)
);

alter table public.community_comments enable row level security;
alter table public.community_likes enable row level security;
alter table public.community_reports enable row level security;

create policy "comments auth read" on public.community_comments for select using (auth.uid() is not null);
create policy "comments auth insert" on public.community_comments for insert with check (user_id = auth.uid() and public.current_user_not_banned());
create policy "comments own delete admin" on public.community_comments for delete using (user_id = auth.uid() or public.is_admin());

create policy "likes auth read" on public.community_likes for select using (auth.uid() is not null);
create policy "likes own insert" on public.community_likes for insert with check (user_id = auth.uid() and public.current_user_not_banned());
create policy "likes own delete" on public.community_likes for delete using (user_id = auth.uid());

create policy "community reports create auth" on public.community_reports for insert with check (reported_by = auth.uid() and public.current_user_not_banned());
create policy "community reports admin read" on public.community_reports for select using (public.is_admin());

create or replace function public.bump_community_counts()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_table_name = 'community_comments' then
    if tg_op = 'INSERT' then
      update public.community_posts set comment_count = comment_count + 1 where id = new.post_id;
    elsif tg_op = 'DELETE' then
      update public.community_posts set comment_count = greatest(comment_count - 1, 0) where id = old.post_id;
    end if;
  elsif tg_table_name = 'community_likes' then
    if tg_op = 'INSERT' then
      update public.community_posts set like_count = like_count + 1 where id = new.post_id;
    elsif tg_op = 'DELETE' then
      update public.community_posts set like_count = greatest(like_count - 1, 0) where id = old.post_id;
    end if;
  end if;
  return coalesce(new, old);
end;
$$;

drop trigger if exists community_comments_count_trigger on public.community_comments;
create trigger community_comments_count_trigger
after insert or delete on public.community_comments
for each row execute function public.bump_community_counts();

drop trigger if exists community_likes_count_trigger on public.community_likes;
create trigger community_likes_count_trigger
after insert or delete on public.community_likes
for each row execute function public.bump_community_counts();

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'community-uploads',
  'community-uploads',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp', 'application/pdf']
)
on conflict (id) do nothing;

create policy "community uploads public read" on storage.objects for select using (bucket_id = 'community-uploads');
create policy "community uploads own write" on storage.objects for insert with check (
  bucket_id = 'community-uploads' and auth.uid()::text = (storage.foldername(name))[1]
);

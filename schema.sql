-- Выполнить целиком в Supabase → SQL Editor → New query.
-- Для регистрации включите Email provider в Authentication → Providers.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Участник',
  avatar_url text not null default '',
  bio text not null default '',
  skills text[] not null default '{}',
  created_at timestamptz not null default now()
);
create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references auth.users(id) on delete cascade,
  target_id uuid not null references public.profiles(id) on delete cascade,
  skill text not null default '',
  rating int not null check (rating between 1 and 5),
  body text not null check (char_length(body) between 3 and 1200),
  created_at timestamptz not null default now()
);
create table if not exists public.direct_messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references auth.users(id) on delete cascade,
  receiver_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now(),
  read_at timestamptz
);
create table if not exists public.availability (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  slot text not null,
  created_at timestamptz not null default now(),
  unique(user_id, slot)
);
create table if not exists public.exchange_requests (
  id uuid primary key default gen_random_uuid(),
  from_user uuid not null references auth.users(id) on delete cascade,
  to_user uuid not null references auth.users(id) on delete cascade,
  skill text not null default '',
  status text not null default 'pending' check(status in ('pending','accepted','declined')),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.reviews enable row level security;
alter table public.direct_messages enable row level security;
alter table public.availability enable row level security;
alter table public.exchange_requests enable row level security;

drop policy if exists "profiles readable" on public.profiles;
create policy "profiles readable" on public.profiles for select using (true);
drop policy if exists "profile owner insert" on public.profiles;
create policy "profile owner insert" on public.profiles for insert to authenticated with check (auth.uid() = id);
drop policy if exists "profile owner update" on public.profiles;
create policy "profile owner update" on public.profiles for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "reviews readable" on public.reviews;
create policy "reviews readable" on public.reviews for select using (true);
drop policy if exists "signed users review" on public.reviews;
create policy "signed users review" on public.reviews for insert to authenticated with check (auth.uid() = author_id and auth.uid() <> target_id);

drop policy if exists "dm participants read" on public.direct_messages;
create policy "dm participants read" on public.direct_messages for select to authenticated using (auth.uid() = sender_id or auth.uid() = receiver_id);
drop policy if exists "dm sender insert" on public.direct_messages;
create policy "dm sender insert" on public.direct_messages for insert to authenticated with check (auth.uid() = sender_id and sender_id <> receiver_id);
drop policy if exists "dm receiver update" on public.direct_messages;
create policy "dm receiver update" on public.direct_messages for update to authenticated using (auth.uid() = receiver_id) with check (auth.uid() = receiver_id);

drop policy if exists "availability readable" on public.availability;
create policy "availability readable" on public.availability for select to authenticated using (true);
drop policy if exists "availability owner insert" on public.availability;
create policy "availability owner insert" on public.availability for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "availability owner delete" on public.availability;
create policy "availability owner delete" on public.availability for delete to authenticated using (auth.uid() = user_id);

drop policy if exists "requests participants read" on public.exchange_requests;
create policy "requests participants read" on public.exchange_requests for select to authenticated using (auth.uid() = from_user or auth.uid() = to_user);
drop policy if exists "requests sender insert" on public.exchange_requests;
create policy "requests sender insert" on public.exchange_requests for insert to authenticated with check (auth.uid() = from_user and from_user <> to_user);
drop policy if exists "requests recipient update" on public.exchange_requests;
create policy "requests recipient update" on public.exchange_requests for update to authenticated using (auth.uid() = to_user) with check (auth.uid() = to_user);

-- Автоматически создаём профиль при регистрации.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles(id, display_name)
  values(new.id, coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email,'@',1)));
  return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

-- Realtime для личных сообщений и заявок.
alter publication supabase_realtime add table public.direct_messages;
alter publication supabase_realtime add table public.exchange_requests;

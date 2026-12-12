-- GameZone initial database schema for Supabase (PostgreSQL)
-- Run this once in Supabase Dashboard > SQL Editor > New query.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  steam_id text unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.games (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null default 'Other',
  description text,
  steam_app_id text unique,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.user_games (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  game_id uuid not null references public.games(id) on delete cascade,
  added_at timestamptz not null default now(),
  unique (user_id, game_id)
);

create table if not exists public.cloud_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  game_id uuid not null references public.games(id) on delete restrict,
  status text not null default 'queued' check (status in ('queued','starting','running','ended','failed')),
  host_region text,
  started_at timestamptz,
  ended_at timestamptz,
  created_at timestamptz not null default now()
);

-- Automatically create a profile for each new Supabase Auth user.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, username)
  values (new.id, nullif(new.raw_user_meta_data ->> 'username', ''))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

-- Enable row-level security on all application tables.
alter table public.profiles enable row level security;
alter table public.games enable row level security;
alter table public.user_games enable row level security;
alter table public.cloud_sessions enable row level security;

-- Users can read and update only their own profile.
drop policy if exists "Users can read own profile" on public.profiles;
create policy "Users can read own profile" on public.profiles
for select to authenticated using ((select auth.uid()) = id);
drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile" on public.profiles
for update to authenticated using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

-- Signed-in users can see active catalog entries; catalog writes stay server/admin-only.
drop policy if exists "Authenticated users can view active games" on public.games;
create policy "Authenticated users can view active games" on public.games
for select to authenticated using (is_active = true);

-- Users can manage only their own library rows.
drop policy if exists "Users can view own library" on public.user_games;
create policy "Users can view own library" on public.user_games
for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "Users can add to own library" on public.user_games;
create policy "Users can add to own library" on public.user_games
for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "Users can remove from own library" on public.user_games;
create policy "Users can remove from own library" on public.user_games
for delete to authenticated using ((select auth.uid()) = user_id);

-- Users can read only their own cloud session records.
-- Session creation/updates are reserved for trusted server-side code.
drop policy if exists "Users can view own cloud sessions" on public.cloud_sessions;
create policy "Users can view own cloud sessions" on public.cloud_sessions
for select to authenticated using ((select auth.uid()) = user_id);

-- Seed the eight prototype titles as catalog placeholders (not playable games).
insert into public.games (title, category, description) values
  ('Neon Drift', 'Racing', 'Prototype catalog listing; not yet playable.'),
  ('Aqua Strike', 'Action', 'Prototype catalog listing; not yet playable.'),
  ('Shadow Realm', 'Adventure', 'Prototype catalog listing; not yet playable.'),
  ('Starfall Tactics', 'Strategy', 'Prototype catalog listing; not yet playable.'),
  ('Wild Frontier', 'Adventure', 'Prototype catalog listing; not yet playable.'),
  ('Turbo Circuit', 'Racing', 'Prototype catalog listing; not yet playable.'),
  ('Skyline Ops', 'Action', 'Prototype catalog listing; not yet playable.'),
  ('Mystic Cards', 'Strategy', 'Prototype catalog listing; not yet playable.')
on conflict (title) do nothing;

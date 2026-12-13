-- AIMODE 5.0 schema for Supabase
-- Run in Supabase SQL Editor. Never expose service_role key in frontend.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, email, role)
  values (new.id, new.email, 'user')
  on conflict (id) do update set email = excluded.email;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.role = 'admin'
  );
$$;

create table if not exists public.tools (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null,
  description text not null default '',
  url text not null,
  icon text default 'AI',
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.favorites (
  user_id uuid not null references auth.users(id) on delete cascade,
  tool_id uuid not null references public.tools(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, tool_id)
);

alter table public.profiles enable row level security;
alter table public.tools enable row level security;
alter table public.favorites enable row level security;

drop policy if exists "Users read own profile or admins read all" on public.profiles;
create policy "Users read own profile or admins read all" on public.profiles
for select to authenticated using (id = (select auth.uid()) or public.is_admin());

-- Intentionally no client INSERT/UPDATE policy for profiles:
-- role changes must be performed by a trusted project owner in Supabase SQL Editor.

drop policy if exists "Public read published tools" on public.tools;
create policy "Public read published tools" on public.tools
for select to anon, authenticated using (published = true or public.is_admin());

drop policy if exists "Admins insert tools" on public.tools;
create policy "Admins insert tools" on public.tools
for insert to authenticated with check (public.is_admin());

drop policy if exists "Admins update tools" on public.tools;
create policy "Admins update tools" on public.tools
for update to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Admins delete tools" on public.tools;
create policy "Admins delete tools" on public.tools
for delete to authenticated using (public.is_admin());

drop policy if exists "Users manage own favorites" on public.favorites;
create policy "Users manage own favorites" on public.favorites
for all to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

-- After creating your own account, promote it manually in SQL Editor:
-- update public.profiles set role = 'admin' where email = 'YOUR_EMAIL';
-- Replace YOUR_EMAIL with the email used for your own account.

-- AIMODE 7.0 migration. Run after v5 setup and v6 migration.
alter table public.profiles add column if not exists display_name text;

create table if not exists public.view_history (
 user_id uuid not null references auth.users(id) on delete cascade,
 tool_id uuid not null references public.tools(id) on delete cascade,
 viewed_at timestamptz not null default now(),
 primary key(user_id,tool_id)
);
alter table public.view_history enable row level security;
drop policy if exists "Users manage own view history" on public.view_history;
create policy "Users manage own view history" on public.view_history
for all to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));

create table if not exists public.reviews (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 tool_id uuid not null references public.tools(id) on delete cascade,
 rating integer not null check(rating between 1 and 5),
 body text not null check(char_length(body) between 5 and 700),
 approved boolean not null default false,
 created_at timestamptz not null default now(),
 unique(user_id,tool_id)
);
alter table public.reviews enable row level security;
drop policy if exists "Public read approved reviews" on public.reviews;
create policy "Public read approved reviews" on public.reviews
for select to anon,authenticated using(approved=true or public.is_admin());
drop policy if exists "Users submit own reviews" on public.reviews;
create policy "Users submit own reviews" on public.reviews
for insert to authenticated with check(user_id=(select auth.uid()));
drop policy if exists "Users update own pending reviews" on public.reviews;
create policy "Users update own pending reviews" on public.reviews
for update to authenticated using(user_id=(select auth.uid()) and approved=false) with check(user_id=(select auth.uid()) and approved=false);
drop policy if exists "Admins moderate reviews" on public.reviews;
create policy "Admins moderate reviews" on public.reviews
for update to authenticated using(public.is_admin()) with check(public.is_admin());
drop policy if exists "Users delete own reviews or admins" on public.reviews;
create policy "Users delete own reviews or admins" on public.reviews
for delete to authenticated using(user_id=(select auth.uid()) or public.is_admin());

-- Allow users to update only their display_name through column-level grant.
grant update(display_name) on public.profiles to authenticated;
-- Keep role protected; no client update permission is granted for role.

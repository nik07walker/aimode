-- AIMODE 6.0 content CMS migration. Run AFTER supabase_setup.sql from v5.
-- Adds richer tool details, prompt library and article publishing.

alter table public.tools add column if not exists slug text;
alter table public.tools add column if not exists details text;
create unique index if not exists tools_slug_unique on public.tools(slug) where slug is not null;

create table if not exists public.prompts (
 id uuid primary key default gen_random_uuid(),
 title text not null,
 category text not null,
 body text not null,
 published boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.articles (
 id uuid primary key default gen_random_uuid(),
 title text not null,
 slug text not null unique,
 excerpt text not null default '',
 body text not null,
 published boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);

alter table public.prompts enable row level security;
alter table public.articles enable row level security;

drop policy if exists "Public read published prompts" on public.prompts;
create policy "Public read published prompts" on public.prompts
for select to anon, authenticated using (published = true or public.is_admin());
drop policy if exists "Admins insert prompts" on public.prompts;
create policy "Admins insert prompts" on public.prompts
for insert to authenticated with check (public.is_admin());
drop policy if exists "Admins update prompts" on public.prompts;
create policy "Admins update prompts" on public.prompts
for update to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "Admins delete prompts" on public.prompts;
create policy "Admins delete prompts" on public.prompts
for delete to authenticated using (public.is_admin());

drop policy if exists "Public read published articles" on public.articles;
create policy "Public read published articles" on public.articles
for select to anon, authenticated using (published = true or public.is_admin());
drop policy if exists "Admins insert articles" on public.articles;
create policy "Admins insert articles" on public.articles
for insert to authenticated with check (public.is_admin());
drop policy if exists "Admins update articles" on public.articles;
create policy "Admins update articles" on public.articles
for update to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "Admins delete articles" on public.articles;
create policy "Admins delete articles" on public.articles
for delete to authenticated using (public.is_admin());

-- Existing v5 admin role remains stored in public.profiles.
-- Example seed prompts:
insert into public.prompts(title,category,body,published) values
('Объясни сложную тему','Учёба','Объясни тему [ТЕМА] простым языком. Разбей на шаги, приведи пример и задай 3 вопроса для самопроверки.',true),
('План на неделю','Продуктивность','Составь реалистичный план на неделю из задач: [СПИСОК]. Расставь приоритеты и оставь время на отдых.',true),
('Идеи для проекта','Творчество','Предложи 10 идей для проекта на тему [ТЕМА]. Для каждой укажи основную мысль и первый шаг.',true)
on conflict do nothing;

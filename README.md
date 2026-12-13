# AIMODE 7.0 — Personal AI portal

## Added in v7
- Personal profile page with display name.
- Favorites and recently viewed AI tools in the account page.
- User ratings and reviews (reviews require admin moderation before public display).
- Task-based AI tool recommendations.
- RU/EN language toggle scaffold for main navigation and hero labels.
- SQL migration for profile field, history and reviews.

## Setup sequence
1. Run `supabase_setup.sql` (v5) if not already applied.
2. Run `supabase_v6_migration.sql` (v6) if not already applied.
3. Run `supabase_v7_migration.sql`.
4. Copy `config.example.js` to `config.js`; use only Supabase URL and public anon/publishable key.
5. Create an account and promote it to admin in SQL:
   `update public.profiles set role='admin' where email='YOUR_EMAIL';`
6. Upload the project to a static host and set Supabase Auth redirect URLs.

## Pages
- `index.html` — homepage and tool directory.
- `profile.html` — account profile, favorites, recently viewed.
- `prompts.html` — prompt library.
- `tool.html?slug=...` — tool detail, review form and recommendations.
- `recommendations.html` — task-based tool finder.
- `articles.html` and `article.html?slug=...` — editorial section.
- `admin.html` — CMS for tools, prompts and articles.

## Notes and limitations
- This is source code, not a deployed public website. Supabase connection and hosting are still user-configured.
- Review submission is pending moderation; admin moderation is done in Supabase Table Editor by setting `approved=true` (a dedicated moderation UI can be added later).
- The language toggle is a starter implementation: it translates selected navigation and hero labels, not every article or database record. Full professional localization requires separate EN content and translations for all UI strings.
- Recommendations currently use task/category matching, not an AI model or personal profiling.
- The static host does not provide secure server-side secrets. Never place a service_role key in frontend code.
- Have a parent/guardian help with third-party account creation, public launch, privacy and platform terms where appropriate.

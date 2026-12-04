-- Run this in Supabase SQL Editor after creating your admin Auth user.
create table if not exists public.portfolio_content (
  content_key text primary key,
  content_value text not null default '',
  updated_at timestamptz not null default now()
);
alter table public.portfolio_content enable row level security;
-- Explicit table privileges for the public portfolio content editor.
grant select on table public.portfolio_content to anon, authenticated;
grant insert, update on table public.portfolio_content to authenticated;


drop policy if exists "Public can read portfolio content" on public.portfolio_content;
create policy "Public can read portfolio content" on public.portfolio_content
for select to anon, authenticated using (true);

-- Replace YOUR_ADMIN_USER_UUID below with your admin user's Auth UUID.
drop policy if exists "Admin can insert portfolio content" on public.portfolio_content;
create policy "Admin can insert portfolio content" on public.portfolio_content
for insert to authenticated with check (auth.uid() = 'YOUR_ADMIN_USER_UUID'::uuid);
drop policy if exists "Admin can update portfolio content" on public.portfolio_content;
create policy "Admin can update portfolio content" on public.portfolio_content
for update to authenticated using (auth.uid() = 'YOUR_ADMIN_USER_UUID'::uuid)
with check (auth.uid() = 'YOUR_ADMIN_USER_UUID'::uuid);

-- Create a PUBLIC Storage bucket named portfolio-media in Dashboard first.
drop policy if exists "Public can view portfolio images" on storage.objects;
create policy "Public can view portfolio images" on storage.objects
for select to anon, authenticated using (bucket_id = 'portfolio-media');
drop policy if exists "Admin can upload portfolio images" on storage.objects;
create policy "Admin can upload portfolio images" on storage.objects
for insert to authenticated with check (bucket_id = 'portfolio-media' and auth.uid() = 'YOUR_ADMIN_USER_UUID'::uuid);
drop policy if exists "Admin can update portfolio images" on storage.objects;
create policy "Admin can update portfolio images" on storage.objects
for update to authenticated using (bucket_id = 'portfolio-media' and auth.uid() = 'YOUR_ADMIN_USER_UUID'::uuid)
with check (bucket_id = 'portfolio-media' and auth.uid() = 'YOUR_ADMIN_USER_UUID'::uuid);

insert into public.portfolio_content (content_key, content_value) values
('brand_label','Portfolio'),('hero_tagline','Learner | Creator | Dreamer'),
('hero_name','Shabeeb Rilwan.'),('hero_description','Just a student learning, building and figuring things out.'),
('about_eyebrow','About Me'),('about_title','my journey.'),
('about_description','I believe curiosity is the beginning of every great idea. I''m a student who enjoys learning, experimenting and turning creative thoughts into something meaningful.'),
('who_title','Who I Am'),('education_title','Education'),('school_name','St. Servatius'' College, Matara'),
('education_level','Secondary Education'),('interests_eyebrow','My Interests'),('interests_title','inspire me.'),
('contact_eyebrow','Get in Touch'),('contact_title','conversation.'),
('contact_panel_title','Have something to share?'),('footer_credit','Designed by Shabeeb Rilwan.')
on conflict (content_key) do nothing;


-- Private birthday surprise settings. Visitors cannot query this table directly.
create table if not exists public.birthday_settings (
  id smallint primary key check (id = 1),
  enabled boolean not null default false,
  access_token text not null unique,
  recipient_name text not null default '',
  title text not null default 'Happy Birthday!',
  message text not null default '',
  updated_at timestamptz not null default now()
);
alter table public.birthday_settings enable row level security;
revoke all on table public.birthday_settings from anon, authenticated;
grant select, insert, update on table public.birthday_settings to authenticated;
drop policy if exists "Birthday admin can read settings" on public.birthday_settings;
create policy "Birthday admin can read settings" on public.birthday_settings
for select to authenticated using (auth.uid() = 'YOUR_ADMIN_USER_UUID'::uuid);
drop policy if exists "Birthday admin can insert settings" on public.birthday_settings;
create policy "Birthday admin can insert settings" on public.birthday_settings
for insert to authenticated with check (auth.uid() = 'YOUR_ADMIN_USER_UUID'::uuid);
drop policy if exists "Birthday admin can update settings" on public.birthday_settings;
create policy "Birthday admin can update settings" on public.birthday_settings
for update to authenticated using (auth.uid() = 'YOUR_ADMIN_USER_UUID'::uuid)
with check (auth.uid() = 'YOUR_ADMIN_USER_UUID'::uuid);

-- Public page can only receive the birthday content when the exact secret token
-- matches and the admin has enabled the surprise. The token itself is never returned.
create or replace function public.open_birthday_surprise(p_token text)
returns table (recipient_name text, title text, message text)
language sql
security definer
set search_path = public
as $$
  select b.recipient_name, b.title, b.message
  from public.birthday_settings b
  where b.id = 1 and b.enabled = true and b.access_token = p_token
  limit 1;
$$;
revoke all on function public.open_birthday_surprise(text) from public;
grant execute on function public.open_birthday_surprise(text) to anon, authenticated;

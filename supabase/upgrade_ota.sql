-- ABC শিক্ষা পরিবার ইউনিট-৪ — OTA আপডেট টেবিল
-- Supabase Dashboard > SQL Editor এ একবার Run করুন (আবার চালালেও নিরাপদ)।

create table if not exists public.app_releases (
  id uuid primary key default gen_random_uuid(),
  version_code int not null unique,
  version_name text not null,
  apk_url text not null,
  notes text not null default '',
  mandatory boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.app_releases enable row level security;

-- সবাই (লগইন ছাড়াও) সর্বশেষ সংস্করণ দেখতে পারবে, যাতে অ্যাপ আপডেট চেক করতে পারে
drop policy if exists app_releases_select_all on public.app_releases;
create policy app_releases_select_all on public.app_releases
  for select to anon, authenticated using (true);

-- প্রকাশ/বদল শুধু লগইন করা অ্যাডমিন/শিক্ষক (অ্যাপের UI-তে শুধু অ্যাডমিন দেখে)
drop policy if exists app_releases_write_auth on public.app_releases;
create policy app_releases_write_auth on public.app_releases
  for all to authenticated using (true) with check (true);

grant select on public.app_releases to anon;
grant select, insert, update, delete on public.app_releases to authenticated;

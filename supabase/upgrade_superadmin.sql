-- ABC শিক্ষা পরিবার ইউনিট-৪ — সুপার অ্যাডমিন + ফিচার টগল + রিমোট কনফিগ
-- Supabase Dashboard > SQL Editor-এ একবার Run করুন (আবার চালালেও নিরাপদ)।
-- ক্রম: আগে upgrade_ota.sql (চালানো না থাকলেও এই ফাইলেই app_releases তৈরি হয়ে যাবে),
-- তারপর এই ফাইল।

-- ১) অ্যাপ কনফিগ (একটাই সারি, id = 1): ফিচার টগল, রক্ষণাবেক্ষণ, ঘোষণা, SMS মূল্য
create table if not exists public.app_config (
  id int primary key default 1 check (id = 1),
  features jsonb not null default '{"sms":true,"notice":true,"sheet":true,"results":true,"attendance":true,"fee":true,"backup":true,"registration":true,"student_portal":true}'::jsonb,
  maintenance boolean not null default false,
  announcement text not null default '',
  sms_price numeric not null default 0.5,
  updated_at timestamptz not null default now()
);

alter table public.app_config enable row level security;

-- সবাই (লগইন ছাড়াও) কনফিগ পড়তে পারবে, যাতে লগইন পেজেও টগল কাজ করে
drop policy if exists app_config_select_all on public.app_config;
create policy app_config_select_all on public.app_config
  for select to anon, authenticated using (true);

-- বদলানো লগইন করা ব্যবহারকারীর জন্য খোলা (অ্যাপের UI-তে শুধু সুপার অ্যাডমিন
-- প্যানেল থেকেই বদলানো যায়; RLS কড়া করা ভবিষ্যতের কাজ — ওয়েবের মতোই সীমাবদ্ধতা)
drop policy if exists app_config_write_auth on public.app_config;
create policy app_config_write_auth on public.app_config
  for all to authenticated using (true) with check (true);

grant select on public.app_config to anon;
grant select, insert, update, delete on public.app_config to authenticated;

insert into public.app_config (id) values (1)
on conflict (id) do nothing;

-- ২) profiles: সক্রিয়/নিষ্ক্রিয় কলাম + super_admin রোলের অনুমতি
alter table public.profiles
  add column if not exists active boolean not null default true;

-- role-এর check constraint থাকলে super_admin যোগ করে নতুন করে বসানো
do $$
declare
  c record;
begin
  for c in
    select conname
    from pg_constraint
    where conrelid = 'public.profiles'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) ilike '%role%'
  loop
    execute format('alter table public.profiles drop constraint %I', c.conname);
  end loop;
end $$;

alter table public.profiles
  add constraint profiles_role_check
  check (role in ('admin', 'teacher', 'staff', 'super_admin'));

-- ৩) সুপার অ্যাডমিন নম্বর: এখন প্রোফাইল থাকলে সরাসরি পদোন্নতি,
--    পরে রেজিস্ট্রেশন করলেও ট্রিগারে অটো super_admin হয়ে যাবে
create table if not exists public.super_admin_phones (
  phone text primary key
);
alter table public.super_admin_phones enable row level security;
-- কোনো policy নেই = anon/authenticated কেউ সরাসরি পড়তে/লিখতে পারবে না।
-- শুধু নিচের security definer ট্রিগার ভেতরে ভেতরে দেখবে।

insert into public.super_admin_phones (phone) values ('01717205540')
on conflict (phone) do nothing;

create or replace function public.promote_super_admin()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if exists (select 1 from public.super_admin_phones where phone = new.phone) then
    new.role := 'super_admin';
    new.active := true;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_promote_super_admin on public.profiles;
create trigger trg_promote_super_admin
  before insert or update of phone on public.profiles
  for each row execute function public.promote_super_admin();

-- এই নম্বরে প্রোফাইল আগে থেকেই থাকলে এখনই সুপার অ্যাডমিন করুন
update public.profiles
set role = 'super_admin', active = true
where phone = '01717205540';

-- ৪) আপডেট প্রকাশের টেবিল (upgrade_ota.sql চালানো না থাকলে এখানেই তৈরি হবে)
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

drop policy if exists app_releases_select_all on public.app_releases;
create policy app_releases_select_all on public.app_releases
  for select to anon, authenticated using (true);

-- প্রকাশ/বদল লগইন করা ব্যবহারকারীর জন্য (অ্যাপের UI-তে শুধু সুপার অ্যাডমিন দেখে)
drop policy if exists app_releases_write_auth on public.app_releases;
create policy app_releases_write_auth on public.app_releases
  for all to authenticated using (true) with check (true);

grant select on public.app_releases to anon;
grant select, insert, update, delete on public.app_releases to authenticated;

-- যাচাই (চাইলে আলাদা করে চালান):
-- select * from public.app_config;
-- select name, phone, role, active from public.profiles where role = 'super_admin';

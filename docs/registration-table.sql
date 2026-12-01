-- =============================================================================
-- BeejRakshak — full Supabase schema (new project)
-- Run in: Supabase Dashboard → SQL Editor → New query → Paste → Run
-- Safe to re-run: drops policies/trigger first, then recreates.
-- =============================================================================

-- 1. Farmers table (login: name + mobile; session stores farmer id)
create table if not exists public.farmers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  mobile text not null unique,
  role text not null default 'farmer'
    check (role in ('farmer', 'officer')),
  created_at timestamptz not null default now()
);

alter table public.farmers
  add column if not exists role text;
update public.farmers set role = 'farmer' where role is null;
alter table public.farmers
  alter column role set default 'farmer',
  alter column role set not null;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'farmers_role_check'
      and conrelid = 'public.farmers'::regclass
  ) then
    alter table public.farmers
      add constraint farmers_role_check check (role in ('farmer', 'officer'));
  end if;
end $$;

alter table public.farmers enable row level security;

drop policy if exists "Allow all for farmers" on public.farmers;
drop policy if exists "farmers_select_own" on public.farmers;
drop policy if exists "farmers_update_own" on public.farmers;

create policy "farmers_select_own"
  on public.farmers for select
  using (auth.uid() = id);

create policy "farmers_update_own"
  on public.farmers for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- 2. Registrations table (profile after login; user_id = farmers.id)
create table if not exists public.registrations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.farmers(id) on delete cascade,
  farmer_name text,
  mobile text,
  preferred_language text not null,
  village text,
  district text,
  state text,
  latitude double precision,
  longitude double precision,
  land_area numeric,
  land_unit text,
  primary_crop text,
  crop_stage text,
  satellite_consent boolean not null default false,
  market_preference text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(user_id)
);

alter table public.registrations drop column if exists aadhaar;

alter table public.registrations enable row level security;

drop policy if exists "Allow all for registrations" on public.registrations;
drop policy if exists "registrations_select_own" on public.registrations;
drop policy if exists "registrations_insert_own" on public.registrations;
drop policy if exists "registrations_update_own" on public.registrations;

create policy "registrations_select_own"
  on public.registrations for select
  using (auth.uid() = user_id);

create policy "registrations_insert_own"
  on public.registrations for insert
  with check (auth.uid() = user_id);

create policy "registrations_update_own"
  on public.registrations for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 3. Auto-update updated_at on registrations
create or replace function public.set_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists set_registrations_updated_at on public.registrations;
create trigger set_registrations_updated_at
  before update on public.registrations
  for each row execute function public.set_updated_at();

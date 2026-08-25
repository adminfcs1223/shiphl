-- ============================================================
-- shiphl. — Supabase schema
-- Run this once in your Supabase project:
--   Dashboard → SQL Editor → New query → paste → Run
-- ============================================================

-- ---------- leads (the CRM pipeline) ----------
create table if not exists public.leads (
  id            uuid primary key default gen_random_uuid(),
  created_at    timestamptz not null default now(),
  name          text not null,
  brand         text not null,
  email         text not null,
  phone         text,
  volume        text,
  current_setup text,
  notes         text,                -- "what are you shipping" free text from the form
  slot          text,                -- requested consultation slot
  source        text not null default 'website',
  stage         text not null default 'new'
                check (stage in ('new','contacted','booked','proposal','won','lost')),
  rep           uuid,                -- assigned salesman (reps.id)
  activity      jsonb not null default '[]'::jsonb  -- [{t:"note text", when:"ISO date"}]
);

alter table public.leads enable row level security;

-- The public website may CREATE leads (the booking form) — nothing else.
create policy "website can submit leads"
  on public.leads for insert
  to anon
  with check (true);

-- Only the signed-in sales team can read and work leads.
create policy "team can read leads"
  on public.leads for select
  to authenticated
  using (true);

create policy "team can update leads"
  on public.leads for update
  to authenticated
  using (true)
  with check (true);

create policy "team can delete leads"
  on public.leads for delete
  to authenticated
  using (true);

-- ---------- reps (your sales team roster) ----------
create table if not exists public.reps (
  id         uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  name       text not null,
  color      text not null default '#D9611F'
);

alter table public.reps enable row level security;

create policy "team can read reps"
  on public.reps for select to authenticated using (true);
create policy "team can manage reps insert"
  on public.reps for insert to authenticated with check (true);
create policy "team can manage reps update"
  on public.reps for update to authenticated using (true) with check (true);
create policy "team can manage reps delete"
  on public.reps for delete to authenticated using (true);

-- Starter roster — RENAME these to your real salesmen
-- (Table Editor → reps), or delete the rows and add your own.
insert into public.reps (name, color) values
  ('Sales Rep 1', '#D9611F'),
  ('Sales Rep 2', '#1E9E6F'),
  ('Sales Rep 3', '#4F5DEF'),
  ('Sales Rep 4', '#B54F17');

-- ---------- realtime: CRM board updates live ----------
alter publication supabase_realtime add table public.leads;

-- ============================================================
-- Team allowlist hardening: only emails in team_members can use
-- the CRM, even if public signups are left enabled.
-- ============================================================
create table if not exists public.team_members (
  email text primary key,
  added_at timestamptz not null default now()
);
alter table public.team_members enable row level security;
-- no policies on purpose: invisible to the API, managed from the dashboard

create or replace function public.is_team()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.team_members
    where lower(email) = lower(coalesce(auth.jwt()->>'email',''))
  );
$$;
revoke execute on function public.is_team() from public;
revoke execute on function public.is_team() from anon;
grant execute on function public.is_team() to authenticated;

-- Add your sales team's login emails here:
insert into public.team_members (email) values
  ('derekh@fcsshipping.com'),
  ('derek@harrison-lewis.com')
on conflict do nothing;

drop policy if exists "team can read leads" on public.leads;
drop policy if exists "team can update leads" on public.leads;
drop policy if exists "team can delete leads" on public.leads;
create policy "team can read leads"
  on public.leads for select to authenticated using (public.is_team());
create policy "team can update leads"
  on public.leads for update to authenticated using (public.is_team()) with check (public.is_team());
create policy "team can delete leads"
  on public.leads for delete to authenticated using (public.is_team());

drop policy if exists "team can read reps" on public.reps;
drop policy if exists "team can add reps" on public.reps;
drop policy if exists "team can update reps" on public.reps;
drop policy if exists "team can delete reps" on public.reps;
create policy "team can read reps"
  on public.reps for select to authenticated using (public.is_team());
create policy "team can add reps"
  on public.reps for insert to authenticated with check (public.is_team());
create policy "team can update reps"
  on public.reps for update to authenticated using (public.is_team()) with check (public.is_team());
create policy "team can delete reps"
  on public.reps for delete to authenticated using (public.is_team());

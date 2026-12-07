-- Ìwòsàn account roles and therapist verification applications.
--
-- This migration is intentionally limited to identity and application state.
-- It does not create client wellness tables, client lists, bookings, messages
-- or live-session records. Those remain blocked by the owner decisions.
--
-- Apply only to an approved Supabase project. Never put the service-role key in
-- the Flutter client.

-- ---------------------------------------------------------------------------
-- Server-controlled roles
-- ---------------------------------------------------------------------------

create table if not exists public.user_roles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  role text not null default 'client'
    check (role in ('client', 'therapist', 'admin')),
  created_at timestamptz not null default now()
);

alter table public.user_roles enable row level security;

drop policy if exists "read own role" on public.user_roles;
create policy "read own role"
  on public.user_roles
  for select
  to authenticated
  using (user_id = auth.uid());

-- Role changes are a service-role/operations action, never a client action.
revoke all on table public.user_roles from anon, authenticated;
grant select on table public.user_roles to authenticated;

-- Every new auth user starts as a client. A therapist application does not
-- change this role; verification and role assignment are separate, audited
-- operations.
create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.user_roles (user_id, role)
  values (new.id, 'client')
  on conflict (user_id) do nothing;
  return new;
end;
$$;

revoke all on function public.handle_new_auth_user() from public, anon, authenticated;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_auth_user();

-- Backfill users created before this migration.
insert into public.user_roles (user_id, role)
select id, 'client'
from auth.users
on conflict (user_id) do nothing;

-- ---------------------------------------------------------------------------
-- Therapist applications
-- ---------------------------------------------------------------------------

do $$
begin
  create type public.therapist_verification_status as enum (
    'pending',
    'verified',
    'rejected',
    'withdrawn'
  );
exception
  when duplicate_object then null;
end;
$$;

create table if not exists public.therapist_applications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users (id) on delete cascade,
  status public.therapist_verification_status not null default 'pending',
  full_name text not null
    check (char_length(btrim(full_name)) between 2 and 120),
  professional_body text not null
    check (char_length(btrim(professional_body)) between 2 and 160),
  registration_number text not null
    check (char_length(btrim(registration_number)) between 2 and 80),
  country text not null
    check (char_length(btrim(country)) between 2 and 80),
  languages text[] not null default '{}',
  focus_areas text[] not null default '{}',
  consent_version text not null default 'therapist-application-v1'
    check (char_length(btrim(consent_version)) between 1 and 40),
  consented_at timestamptz not null default now(),
  years_experience integer
    check (years_experience is null or years_experience between 0 and 70),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  reviewed_at timestamptz,
  review_note text
);

create index if not exists therapist_applications_status_idx
  on public.therapist_applications (status, created_at);

alter table public.therapist_applications enable row level security;

drop policy if exists "read own therapist application"
  on public.therapist_applications;
create policy "read own therapist application"
  on public.therapist_applications
  for select
  to authenticated
  using (user_id = auth.uid());

-- An applicant can create one pending row for themselves. The policy blocks
-- self-verification even if a client crafts a raw REST request with
-- status = 'verified'.
drop policy if exists "create own pending therapist application"
  on public.therapist_applications;
create policy "create own pending therapist application"
  on public.therapist_applications
  for insert
  to authenticated
  with check (
    user_id = auth.uid()
    and status = 'pending'
    and reviewed_at is null
    and review_note is null
  );

-- No update or delete policy: applicants cannot edit a submitted application or
-- set its status. Authorised reviewers use a server-side, service-role process
-- with audit logging, not the public client. Column grants hide internal review
-- notes from the applicant.
revoke all on table public.therapist_applications from anon, authenticated;
grant select (
  id,
  user_id,
  status,
  full_name,
  professional_body,
  registration_number,
  country,
  languages,
  focus_areas,
  consent_version,
  consented_at,
  years_experience,
  created_at,
  updated_at,
  reviewed_at
) on table public.therapist_applications to authenticated;
grant insert on table public.therapist_applications to authenticated;

comment on table public.user_roles is
  'Server-controlled account roles. Clients cannot write this table.';
comment on table public.therapist_applications is
  'Therapist verification applications. Applicants can insert a pending row and read their own; only service-role review can change status.';

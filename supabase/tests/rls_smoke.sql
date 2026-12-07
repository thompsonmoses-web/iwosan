-- Ìwòsàn RLS smoke test for the account and therapist-application migration.
--
-- Run only against a disposable Supabase test project/branch, as a database
-- owner (for example with the project's direct Postgres connection). The whole
-- test is wrapped in a transaction and rolls back. Do not run it against
-- production.
--
--   psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f supabase/tests/rls_smoke.sql
--
-- This checks the policies, grants and cascade behaviour. It is not a substitute
-- for an independent security review or a test run on the approved Supabase
-- project.

begin;

-- Temporary auth users. The auth.users trigger should create one client role
-- for each user. Use reserved .invalid addresses and fixed test UUIDs.
insert into auth.users (
  id,
  instance_id,
  aud,
  role,
  email,
  encrypted_password,
  email_confirmed_at,
  raw_app_meta_data,
  raw_user_meta_data,
  created_at,
  updated_at
)
values
  (
    '11111111-1111-1111-1111-111111111111',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'rls-a@example.invalid',
    '',
    now(),
    '{}',
    '{}',
    now(),
    now()
  ),
  (
    '22222222-2222-2222-2222-222222222222',
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    'rls-b@example.invalid',
    '',
    now(),
    '{}',
    '{}',
    now(),
    now()
  )
on conflict (id) do nothing;

-- The service role is the only reviewer in this design.
grant all on table public.user_roles to service_role;
grant all on table public.therapist_applications to service_role;

-- ---------------------------------------------------------------------------
-- Anonymous access
-- ---------------------------------------------------------------------------

set local role anon;

do $$
begin
  begin
    perform 1 from public.user_roles;
    raise exception 'anon could read user_roles';
  exception when insufficient_privilege then null;
  end;

  begin
    perform 1 from public.therapist_applications;
    raise exception 'anon could read therapist_applications';
  exception when insufficient_privilege then null;
  end;

  begin
    insert into public.therapist_applications (
      user_id, full_name, professional_body, registration_number, country
    ) values (
      '11111111-1111-1111-1111-111111111111',
      'Anonymous',
      'Test body',
      'REG-ANON',
      'NG'
    );
    raise exception 'anon could insert a therapist application';
  exception when insufficient_privilege then null;
  end;
end $$;

-- ---------------------------------------------------------------------------
-- Client A: own role and application only
-- ---------------------------------------------------------------------------

set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}';

do $$
declare
  n integer;
begin
  select count(*) into n from public.user_roles where user_id = auth.uid();
  if n <> 1 then
    raise exception 'expected one own role row, got %', n;
  end if;

  if (select role from public.user_roles where user_id = auth.uid()) <> 'client' then
    raise exception 'new user was not created as a client';
  end if;
end $$;

insert into public.therapist_applications (
  user_id, full_name, professional_body, registration_number, country
) values (
  auth.uid(), 'Client A', 'Test body', 'REG-A', 'NG'
);

do $$
declare
  n integer;
begin
  select count(*) into n
    from public.therapist_applications
    where user_id = auth.uid();
  if n <> 1 then
    raise exception 'expected one own application, got %', n;
  end if;

  if (select status from public.therapist_applications where user_id = auth.uid()) <> 'pending' then
    raise exception 'new application was not pending';
  end if;

  begin
    perform review_note from public.therapist_applications where user_id = auth.uid();
    raise exception 'applicant could read internal review_note';
  exception when insufficient_privilege then null;
  end;

  begin
    insert into public.therapist_applications (
      user_id, full_name, professional_body, registration_number, country
    ) values (
      auth.uid(), 'Duplicate', 'Test body', 'REG-DUP', 'NG'
    );
    raise exception 'applicant could insert a second application';
  exception when unique_violation then null;
  end;
end $$;

-- Client B must not see A's role or application.
set local request.jwt.claims = '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}';

do $$
declare
  n integer;
begin
  select count(*) into n
    from public.user_roles
    where user_id = '11111111-1111-1111-1111-111111111111';
  if n <> 0 then
    raise exception 'B could read A role';
  end if;

  select count(*) into n
    from public.therapist_applications
    where user_id = '11111111-1111-1111-1111-111111111111';
  if n <> 0 then
    raise exception 'B could read A application';
  end if;

  begin
    insert into public.therapist_applications (
      user_id, full_name, professional_body, registration_number, country
    ) values (
      '11111111-1111-1111-1111-111111111111',
      'Cross user',
      'Test body',
      'REG-X',
      'NG'
    );
    raise exception 'B could insert an application for A';
  exception when insufficient_privilege then null;
  end;
end $$;

insert into public.therapist_applications (
  user_id, full_name, professional_body, registration_number, country
) values (
  auth.uid(), 'Client B', 'Test body', 'REG-B', 'NG'
);

do $$
declare
  n integer;
begin
  select count(*) into n
    from public.therapist_applications
    where user_id = auth.uid();
  if n <> 1 then
    raise exception 'B could not read own application, got %', n;
  end if;
end $$;

-- A's own count must remain one after B's insert.
set local request.jwt.claims = '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}';

do $$
declare
  n integer;
begin
  select count(*) into n
    from public.therapist_applications
    where user_id = auth.uid();
  if n <> 1 then
    raise exception 'A saw another user application, got %', n;
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- Applicant cannot self-verify, edit, delete or write roles
-- ---------------------------------------------------------------------------

do $$
begin
  begin
    insert into public.therapist_applications (
      user_id, full_name, professional_body, registration_number, country, status
    ) values (
      auth.uid(), 'Self verified', 'Test body', 'REG-V', 'NG', 'verified'
    );
    raise exception 'applicant could self-verify';
  exception when insufficient_privilege then null;
  end;

  begin
    insert into public.therapist_applications (
      user_id, full_name, professional_body, registration_number, country, review_note
    ) values (
      auth.uid(), 'Note', 'Test body', 'REG-N', 'NG', 'internal note'
    );
    raise exception 'applicant could write review_note';
  exception when insufficient_privilege then null;
  end;

  begin
    update public.therapist_applications
      set status = 'verified'
      where user_id = auth.uid();
    raise exception 'applicant could update application status';
  exception when insufficient_privilege then null;
  end;

  begin
    delete from public.therapist_applications where user_id = auth.uid();
    raise exception 'applicant could delete application';
  exception when insufficient_privilege then null;
  end;

  begin
    insert into public.user_roles (user_id, role) values (auth.uid(), 'admin');
    raise exception 'applicant could write user_roles';
  exception when insufficient_privilege then null;
  end;

  begin
    update public.user_roles set role = 'admin' where user_id = auth.uid();
    raise exception 'applicant could update user_roles';
  exception when insufficient_privilege then null;
  end;
end $$;

-- ---------------------------------------------------------------------------
-- Service-role review, then cascade delete
-- ---------------------------------------------------------------------------

set local role service_role;

do $$
declare
  n integer;
begin
  update public.therapist_applications
    set status = 'verified',
        reviewed_at = now(),
        review_note = 'checked'
    where user_id = '11111111-1111-1111-1111-111111111111';
  get diagnostics n = row_count;
  if n <> 1 then
    raise exception 'service role could not review application, updated %', n;
  end if;
end $$;

set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}';

do $$
begin
  if (select status from public.therapist_applications where user_id = auth.uid()) <> 'verified' then
    raise exception 'applicant could not read the reviewed status';
  end if;
end $$;

reset role;

do $$
declare
  n integer;
begin
  delete from auth.users where id = '11111111-1111-1111-1111-111111111111';

  select count(*) into n
    from public.therapist_applications
    where user_id = '11111111-1111-1111-1111-111111111111';
  if n <> 0 then
    raise exception 'application was not deleted with the auth user';
  end if;

  select count(*) into n
    from public.user_roles
    where user_id = '11111111-1111-1111-1111-111111111111';
  if n <> 0 then
    raise exception 'role was not deleted with the auth user';
  end if;
end $$;

rollback;

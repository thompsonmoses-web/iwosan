# Real account backend

This directory contains the first real-account migration. It is **not** a
production launch.

## Current gate

Real email/password accounts and therapist applications must stay disabled until
the owner has signed the blocking backend, identity, encryption and retention
decisions in `../OWNER_DECISIONS.md` (D-02, D-03, D-04 and D-10), a DPIA exists,
RLS has been independently tested, and a named human process exists for therapist
verification and safety escalation. Video therapy has separate clinical gates
(D-19–D-23); enabling accounts does not enable live care.

The public GitHub Pages build does not set `AUTH_ENABLED`, so it deliberately
shows an honest “not configured” state and does not collect an email or
password. Do not set the auth variables just to make the buttons look live.

## What the migration creates

- `public.user_roles` — server-controlled `client`, `therapist` and `admin`
  roles. Every new auth user starts as `client`.
- `public.therapist_applications` — one pending verification application per
  account, readable only by that account. Applicants can insert a pending row;
  they cannot update, delete or self-verify it.
- Row-level security on both tables.
- A trigger that creates the default `client` role for new auth users.

It does **not** create client lists, matching, availability, bookings, messages,
live sessions, payments or client wellness data. The client has a generic reset
email request and a signed-in password-change screen, but email delivery,
recovery redirects and the full reset journey must be verified against a live
project. Email change, account deletion and MFA are not included; they are
required before an account launch, not implied by this migration.

## Setup order

1. Create a Supabase project in the approved region and data residency.
2. Enable **Email** auth. Enable email confirmation. Set the minimum password
   length to at least 8 to match the client. Disable anonymous sign-ins unless a
   separate, reviewed cloud-sync decision requires them.
3. Apply
   `migrations/202612070001_accounts_and_therapist_applications.sql` with the
   Supabase CLI or SQL editor.
4. Set the project Site URL and redirect allow-list to the deployed web origin,
   for example `https://<owner>.github.io/iwosan/`. Add the same URL as an
   allowed redirect for email confirmation and password recovery.
5. In the GitHub repository, add repository **variables** (not committed):
   - `SUPABASE_URL` — project URL.
   - `SUPABASE_ANON_KEY` — public anon/publishable key.
   - `AUTH_ENABLED` — `true` only after the owner gates and backend review.
   - `AUTH_REDIRECT_URL` — optional email confirmation/password-reset redirect.
6. Rebuild and verify the configuration banner is no longer showing
   “not configured”.
7. Send a test reset email and complete the recovery redirect on a disposable
   account. Confirm the link signs in, the signed-in password change works, and
   no account is exposed by the generic request response.

Never use or expose the `service_role` key in Flutter, GitHub Pages, logs or
screenshots. The anon key is public by design; RLS is the access boundary.

## Therapist verification

The app can only submit `status = 'pending'`. Verification is a manual,
authorised operation:

- Verify licence/registration, identity, indemnity and references through the
  approved secure route.
- Change status only through a service-role review process with an audit trail.
- A `verified` status does not enable live care by itself. The therapist
  workspace is intentionally limited to application status until the live-care
  gates are signed and a real clinical operation exists.

There is no self-serve therapist directory and no fake therapist account. The
in-app application records a consent version and timestamp on the row; the
checkbox is not a substitute for legal review of the consent wording.

The current mobile/web entry treats the therapist route as a **separate
account**. A client account with no therapist application is refused by the
therapist sign-in, and the therapist sign-up asks for a different email. One
account holding both client and therapist roles is a product and security
decision that has not been signed; it would need an explicit schema and UI
change, not a client-side toggle.

## RLS smoke test

[`tests/rls_smoke.sql`](tests/rls_smoke.sql) is a transactional test of the
policies, column grants, service-role review and cascade delete. Run it only
against a disposable Supabase test project or branch, as a database owner:

```sh
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f supabase/tests/rls_smoke.sql
```

It creates two temporary test users, checks anonymous/client/cross-account/
service-role behaviour, and rolls everything back. It must not be run against
production.

The test passed against a local PostgreSQL-compatible harness with a stubbed
Supabase auth schema on 7 December 2026. That exercises the policy and grant
logic, but it is **not** independent evidence on the approved Supabase project.
Record the result of running it there before enabling accounts.

Manual checks with two real test accounts and the anon key:

- Account A cannot select or insert Account B’s therapist application.
- Account A can insert only `user_id = auth.uid()` and `status = 'pending'`.
- Account A cannot update or delete an application, including its own.
- Account A cannot insert or update `user_roles`.
- Unauthenticated requests cannot read either table.
- Deleting an auth user removes its role and application rows by cascade.

Do not enable `AUTH_ENABLED` on the public build until these pass, the owner
decisions are signed, and the DPIA and deletion process are evidenced.

## Local account binding

The Flutter app binds the first client account that signs in to the existing
local wellness space. A different client account on the same device is refused
while local wellness data exists. This is a guard against accidental
cross-account exposure, not a substitute for encrypted per-account storage. That
storage work remains gated.

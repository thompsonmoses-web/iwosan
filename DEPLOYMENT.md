# Deployment

**Primary deliverable:** web app (Flutter web). The same codebase can still
build native Android and iOS, but the current review deliverable is the browser
app. It is not a production clinical service and must not be marketed or
operated as one.

The public review build has no production backend, live group chat, therapist
presence or video service. Real email/password account and therapist-application
code is built behind `AUTH_ENABLED`, but the public build does not enable it. By
default, browser storage holds the private local profile and daily data and no
account is created.

## Web app: GitHub Pages

The `Deploy web app to GitHub Pages` workflow builds the app on every push to
`main` and publishes it at:

`https://thompsonmoses-web.github.io/iwosan/`

This is the primary shareable web app. It keeps the local-first review build by
default. The account foundation stays off until the owner decisions are signed
and the Supabase variables are configured.

## Optional alternate web host: Cloudflare Pages

This is an optional web deployment. Do not use it for clinical care, public
launch, or a “video therapy is live” claim.

The `Deploy to Cloudflare Pages` workflow is ready. It needs these repository
secrets (Settings → Secrets and variables → Actions):

| Secret | Value |
| --- | --- |
| `CLOUDFLARE_API_TOKEN` | A scoped token with **Account → Cloudflare Pages → Edit** |
| `CLOUDFLARE_ACCOUNT_ID` | The account ID from the Workers & Pages overview |
| `SUPABASE_URL` | `https://<project-ref>.supabase.co` |
| `SUPABASE_ANON_KEY` | The project’s **anon** public key |

Never add the `service_role` key to GitHub Actions or the Flutter build.

If the Cloudflare credentials are absent, the workflow checks for them and skips
the optional deploy with a successful run. GitHub Pages remains the working
review deployment.

The account build also reads the repository variable `AUTH_ENABLED`. Leave it
unset or `false` for the public review build. Set it to `true` only after the
gates in [`supabase/README.md`](supabase/README.md) are satisfied. The optional
`AUTH_REDIRECT_URL` variable controls the email-confirmation and password-reset
redirect.

Run the workflow manually (Actions → Deploy to Cloudflare Pages → Run workflow)
or push to `main`. The first run creates the `iwosan` Pages project if it does
not exist.

### One-time local preview deploy

```powershell
flutter build web --release --pwa-strategy=none `
  --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=<anon-key>

wrangler pages deploy build/web --project-name iwosan --branch main
```

### Optional preview domain

In the Cloudflare dashboard: Workers & Pages → `iwosan` → Custom domains.
Add the domain and follow the DNS instructions. Then add the final origin to
Supabase Auth → URL Configuration. This remains a review surface, not the app.

## Therapist account and application

The public **For therapists** page is visible in every build and includes a
separate **Therapist sign in** entry.

- When `AUTH_ENABLED` is off, the account screen explains that no backend is
  configured and shows no email or password form. No application is stored and
  the app never pretends one was received.
- When `AUTH_ENABLED` is on, a therapist account can be created, then a pending
  application is stored in `public.therapist_applications` with row-level
  security. The app cannot set `verified` or change a status. A human
  verification process must review it.
- A verified status still does not enable a client list, matching, availability,
  booking or live sessions. D-19–D-23 gate the clinical service.

The older external application route remains available but should not be enabled
at the same time without an owner decision:

```powershell
# Optional external form (for example a secure form or ATS page)
flutter build web --dart-define=THERAPIST_APPLICATION_URL=https://...

# Optional email enquiry fallback
flutter build web --dart-define=THERAPIST_APPLICATION_EMAIL=therapists@example.com
```

Rules:

- Use one route at a time. The URL takes precedence if both are set.
- The external route does not store or upload an application; it only opens the
  configured destination.
- Do not ask applicants to attach identity or licence documents to ordinary
  email. The first step is an enquiry; the clinical partner should follow up
  with a secure upload route. The in-app application also does not accept
  documents.
- Enabling an application destination or account auth does **not** make the
  therapist space, booking or video service live.
- If no account backend or external route is configured, the page must keep
  saying applications are not open and must not collect an email.

## Optional native builds

Native builds remain possible from the same codebase, but they are not the
current deliverable:

```powershell
flutter build appbundle   # Android
flutter build ipa         # iOS, requires macOS and signing
```

A future native store release still needs D-12, signing certificates, store
listings, privacy labels, data-safety declarations, age rating, device testing,
and clinical/legal sign-off. No production build or store submission has been
made.



## Caching

`web/_headers` is copied into `build/web` and applied by Cloudflare Pages:

- `index.html` and the service worker are never cached.
- Fingerprinted assets under `/assets/` and `/canvaskit/` are immutable.
- The preview uses `--pwa-strategy=none` so a stale service worker cannot hide
  a new deployment.

## Supabase accounts

The account foundation is in [`supabase/`](supabase/README.md). It is **not**
live by default and must not be enabled until the owner signs the backend,
identity, encryption and retention decisions (D-02, D-03, D-04 and D-10), the
DPIA and deletion process exist, and the RLS checks pass. Video therapy has
separate clinical gates (D-19–D-23).

Required repository variables for an approved build:

| Variable | Value |
| --- | --- |
| `SUPABASE_URL` | `https://<project-ref>.supabase.co` |
| `SUPABASE_ANON_KEY` | The project’s anon/publishable key |
| `AUTH_ENABLED` | `true` only after approval; otherwise `false` or unset |
| `AUTH_REDIRECT_URL` | Optional email-confirmation/password-reset redirect |

Apply
[`supabase/migrations/202612070001_accounts_and_therapist_applications.sql`](supabase/migrations/202612070001_accounts_and_therapist_applications.sql)
and enable Email auth with confirmation. Add the deployed web origin to the
redirect allow-list. The client only uses the project URL and anon key.
Row-level security scopes roles and applications to `auth.uid()`.

Before enabling accounts, test the reset email and recovery redirect with a
disposable account. Confirm that the reset request is generic, the link signs in,
and the signed-in Change password screen works. Reset delivery is not verified by
the local test suite. Also revoke a test session or let it expire and confirm the
app clears the signed-in view when Supabase emits a sign-out event.

Anonymous sign-ins are only needed for the unused optional cloud-sync scaffold;
real accounts do not create anonymous users. Do not enable anonymous auth just
because a project URL is present.

Never put the `service_role` key in the Flutter client. A public client cannot
change a therapist verification status. Verification is a manual, audited
server-side operation.

The app binds the first client account to the existing local wellness space and
refuses a different client account while local data exists. This is an
accidental-cross-account guard, not a substitute for encrypted per-account
storage. Account deletion is not enabled in this build; local data deletion does
not delete the account.

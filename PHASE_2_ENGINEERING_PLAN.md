# Phase 2 engineering plan: from local demo to a safe production MVP

**Status:** Proposed — no implementation until the owner decisions are approved  
**Date:** 3 December 2026  
**Product:** Ìwòsàn v1.0 MVP  
**Scope:** PRD P0 production readiness, security, safety operations, admin/content, analytics, and release gates  
**Out of scope:** Clinical certification, legal sign-off, or claims that the current demo is production-ready

---

## 1. Purpose

This plan closes the gap between the working local-first Flutter demo and a production-quality MVP that can be evaluated against PRD v1.0.

It is deliberately evidence-led:

- Features that exist only on the device are described as local.
- Features that are pre-written or static are not described as AI or human services.
- Backend, security, clinical, and operational gaps are treated as blocking until evidence exists.
- No code has been changed as part of this planning step.

The plan covers the eleven P0 areas requested by the owner, plus the platform and client work needed to make those areas real.

### 1.1 Product purpose

Ìwòsàn is a **private, culturally rooted, stepped-care wellness companion** for Nigerian adults 18+. The product exists to help a person take one small next step, understand what they are carrying without being diagnosed, and move to human support when self-guided care is not enough.

The MVP purpose is therefore:

1. Make it safe to start: anonymous-first onboarding, a short intake, consent, and a plain-language Wellness Map.
2. Build a daily habit: a four-week path, check-ins, weekly reassessment, journal, and a bounded companion.
3. Show non-diagnostic progress: PHQ-9/GAD-7 trends, mood trends, and reliable-improvement signals.
4. Escalate safely: static crisis resources, emergency contacts, a human-review ticket, and a staffed callback path.
5. Preserve trust: private data, deletion, encryption, no ad tracking, and no emergency-service claims.

The PRD’s later purpose is wider: anonymous peer circles and a verified guide marketplace in PRD Phase 2, then clinical partnerships and broader access in Phase 3. Those layers are part of the product vision but **not part of this MVP build**.

### 1.2 Scope boundary: two different “Phase 2” meanings

- **This document’s Phase 2** means engineering the local demo into a production MVP.
- **The PRD’s Phase 2** means the post-MVP community phase (months 4–9): HeartSpace circles and the verified guide marketplace.

PRD §17.1 and §17.2 label those capabilities P0 **within PRD Phase 2**, not P0 for the MVP. They are tracked in `PRD_TRACEABILITY.md` and are not presented as delivered. If the owner wants them in the initial programme, that is a separate scope, budget, clinical/legal workstream, and moderation operation.

## 2. Verified baseline

Verification was performed against the working tree on 3 December 2026, not against the audit summary alone.

### 2.1 Implemented and exercised locally

| Area | What is actually implemented | Evidence |
| --- | --- | --- |
| Onboarding | 18+ gate, pseudonym, four consent types, local consent records with version/timestamp/withdrawal | `lib/screens/onboarding/`, `lib/models/consent_record.dart` |
| Intake | Nine-step flow containing 16 PHQ-9/GAD-7 items, item 9 routing, safety check, draft save/resume, Wellness Map; about five minutes (question burden under review, 6.7) | `lib/screens/intake/`, `lib/models/intake.dart` |
| Path | Four-week, 28-mission rules-based library; sequential progress; skip, swap, undo; unlock after five of seven completed steps (~71%) and the relevant review | `lib/models/mission_library.dart`, `lib/screens/path/` |
| Daily loop | One check-in per calendar day; mood/sleep/energy/trigger/win; 7- and 30-day trend; three-low-check-in support nudge | `lib/screens/daily/`, `lib/models/daily_loop.dart`, `lib/screens/home/` |
| Weekly review | PHQ-9/GAD-7 in weeks 1, 2, and 4; item 9 crisis routing; local review history | `lib/screens/daily/weekly_review_flow.dart` |
| Companion | Rule-based, local, pre-written replies; mission grounding; session-only memory; hard boundaries; local keyword risk pause | `lib/models/companion_engine.dart`, `lib/screens/companion/` |
| Journal | Local private notes, optional prompts, edit/delete; never sent to the companion | `lib/screens/journal/`, `lib/state/app_state.dart` |
| Crisis surface | Static, offline-capable resource list; emergency-contact call/SMS; no AI dependency | `lib/screens/crisis/crisis_screen.dart`, `lib/core/crisis_resources.dart` |
| Privacy controls | PIN lock, 1–30 minute auto-lock, emergency contact, quick exit, in-app reminders, analytics/research/guide-sharing switches | `lib/models/app_settings.dart`, `lib/screens/you/privacy_safety_screen.dart` |
| Data controls | Local JSON export to clipboard; immediate local reset | `lib/screens/you/you_screen.dart`, `lib/state/app_state.dart` |
| Accessibility | 200% text at 320px and 1440px; semantics tests; reduced motion | `test/accessibility_test.dart` |
| Visual system | Native Flutter vector art; no network image assets or paid generation | `lib/widgets/botanical_art.dart`, `lib/widgets/warm_background.dart` |

### 2.2 Implemented locally but not production-connected

| Area | Current limitation |
| --- | --- |
| Identity | Pseudonymous local profile only. No Supabase session, account recovery, verified email/phone, or server identity. |
| Consent | Consent is recorded in local JSON. There is no append-only server record, document hash, or cross-device history. |
| Session security | Four-digit PIN using a salted SHA-256 digest in `shared_preferences`; no slow KDF, attempt lockout, biometric unlock, or secure key storage. |
| Local data | All profile, intake, check-in, mission, review, journal, and settings data are in `shared_preferences`, which is not encrypted. |
| Sync | `SupabaseBootstrap` and `SupabaseRepository` exist but are not used. `_remote` is never assigned; `pendingSyncStorageKey` is unused. |
| Journal encryption | Local notes are plaintext JSON; the unwired repository maps `JournalEntry.body` to a plaintext `journal_entries.body` column. |
| Export/delete | JSON is copied to the clipboard; no identity verification, PDF, server deletion, confirmation workflow, or backup handling. |
| Notifications | Reminders are in-app cards only. No FCM/APNs scheduling, permission handling, two-per-day cap, or server delivery. |
| Content | 28 hardcoded text missions. No 40–60 item library, audio, clinical versioning, faith filtering, or Pidgin copy. |
| Analytics | A local opt-in event list capped at 300 entries. No documented taxonomy, session/platform/app version, server pipeline, or dashboards. |
| Safety route | “Talk to a human” opens the static crisis screen. There is no callback request, ticket, staffed rota, SLA, or clinical queue. |
| Crisis directory | A short static list, primarily national/Lagos. No state-by-state hospital directory or quarterly verification workflow. |

### 2.3 Absent or blocked

- Supabase project, schema, migrations, RLS policies, and database tests.
- Production environments, backups, restore drills, and secrets management.
- AI orchestration, model vendor, prompt registry, classifier, adversarial suite, and cost controls.
- Risk queue, assignment, SLA timers, immutable incident audit, and clinical review.
- Human callback, telephony/WhatsApp integration, on-call rota, and missed-response escalation.
- Admin console, CMS approval workflow, feature flags, kill switches, and cohort dashboards.
- DPIA, NDPA review, data-processing agreements, penetration test, and incident-response runbook.
- Clinically approved 40–60 item content library with audio and Pidgin parity.
- iOS target and macOS build/signing path. The repository has Android, web, and Windows folders only.
- Android release `INTERNET` permission. It is present in debug/profile manifests but not in the main release manifest.
- CI gates. Both workflows build and deploy; neither runs tests, analysis, SQL checks, or security scans.

### 2.4 Verification results

| Check | Result |
| --- | --- |
| `flutter test --reporter compact` | **51/51 passed** |
| `flutter analyze` | **0 errors; 3 warnings; 7 info items.** Warnings include the unused Supabase bootstrap import, unused `_remote`, and unused `_localRevision`. The command exits non-zero because issues exist. |
| `flutter build web --release --pwa-strategy=none` | **Passed**; build produced in `build/web`. Flutter warns that `--pwa-strategy` is deprecated. |
| SQL/migrations | No `supabase/` directory and no SQL files were found. |
| iOS | No `ios/` directory; not buildable from this Windows host. |
| Release network permission | Android `INTERNET` is absent from `android/app/src/main/AndroidManifest.xml`. |
| CI | No test/analyze/RLS/secret-scan gate in either workflow. |

**Conclusion:** the local demo is real and test-covered. The production system described by the PRD does not exist yet.

## 3. Target architecture and trust boundaries

The client architecture decision is recorded in `ARCHITECTURE_DECISION.md`. The target is:

- Flutter client for Android/iOS, with the web build retained only for review.
- Supabase Postgres/Auth/Storage/Edge Functions in an approved region.
- A separate Next.js admin and safety console.
- A server-side AI orchestration service with a deterministic safety gateway.
- A first-party analytics pipeline and a privacy-scrubbed monitoring stack.

### 3.1 System diagram

```mermaid
flowchart LR
  Client[Flutter client] -->|JWT + TLS| API[Supabase API / RLS]
  Client -->|encrypted sync| API
  Client -->|AI request| Gateway[Safety gateway]
  Gateway -->|validated prompt| LLM[LLM vendor]
  Gateway -->|risk event| DB[(Postgres)]
  Gateway -->|response| Client
  API --> DB
  API --> Storage[(Encrypted object storage)]
  Admin[Next.js admin] -->|server-side service role| API
  Admin --> Queue[Risk queue]
  Queue --> Ops[Safety reviewers]
  Ops --> Callback[Telephony / WhatsApp]
  Admin --> CMS[Content CMS]
  Admin --> Flags[Feature flags]
  Admin --> Dash[Safety + product dashboards]
  Client -->|pseudonymous events| Events[Analytics pipeline]
  Events --> Dash
```

### 3.2 Data classification

| Class | Examples | Allowed access | Prohibited use |
| --- | --- | --- | --- |
| Restricted | Journal bodies, AI message bodies, raw risk signals, contact details | The user; narrowly scoped safety staff; dedicated encryption service | Analytics, logs, general admin UI, marketing |
| Confidential | Intake, PHQ-9/GAD-7, check-ins, reviews, mission history, emergency contact | The user; scoped clinical/safety roles where operationally necessary | Public content, ad targeting, broad admin browsing |
| Internal | Content drafts, feature flags, operational metrics | Staff with a role and a need | Public release before approval |
| Public | Crisis directory, approved content titles, marketing copy | Anyone | Should not contain personal data |

### 3.3 Trust boundaries

1. **Device:** local database and keys. Assume loss, reuse, and rooted-device risk. Use OS secure storage and an encrypted local database.
2. **Supabase:** authenticated users reach only their rows through RLS. The service role is server-only and never shipped to the client.
3. **AI vendor:** message text leaves the product only in the companion flow. Use a zero-retention/data-processing agreement and a documented subprocessor list.
4. **Admin:** staff authenticate with MFA/SSO and receive role-scoped data. General admins cannot open journals or raw AI conversations.
5. **Safety operations:** reviewers see the minimum risk summary needed to act. They do not browse unrelated wellness data.
6. **Analytics:** events are pseudonymous and enum-based. Free text is rejected by schema and by the event API.

## 4. Cross-cutting security and privacy model

These controls apply to every workstream. They are not optional hardening tasks.

| Control | Required design | Evidence required |
| --- | --- | --- |
| Authentication | Supabase anonymous session by default; optional verified email/phone linking; JWT refresh; revocable sessions | Auth integration tests, session revocation test, no real-name requirement |
| Authorization | Deny-by-default RLS; admin roles in server-controlled claims; no role in user-editable metadata | pgTAP user-isolation matrix; admin/role tests |
| Transport | TLS 1.2+ only; no cleartext traffic; correct Android/iOS network policy | Release network test; MITM/proxy review |
| Encryption at rest | Database/storage encryption plus field-level encryption for journal and AI bodies | Key-management design; ciphertext inspection; access review |
| Key management | Per-user data-encryption keys wrapped by a managed KMS; key versions; rotation; crypto-shred on deletion | Key rotation test; deletion test; KMS access review |
| Local storage | SQLCipher/encrypted database for sensitive records; Keychain/Keystore for keys; no sensitive data in `SharedPreferences` | Device test; extracted-files review |
| Session lock | PIN plus optional biometrics; slow KDF; attempt throttling; app-switcher redaction; configurable 1–30 minute lock | UX tests; brute-force test; screenshot/app-switcher check |
| Secrets | No service role or vendor key in the client; all secrets in platform secret stores or CI secrets | Secret scan; build artefact scan |
| Admin access | SSO/MFA; least privilege; break-glass procedure; immutable audit | RBAC matrix; audit log review; penetration test |
| Logging | Structured logs with no journals, chat text, contact details, or raw risk notes; Sentry scrubbing | Log sample review; PII scanner |
| Rate limits | Auth, AI, callback, journal writes, exports, admin actions | Abuse tests; load tests |
| Deletion | Immediate local wipe; server workflow; confirmation; backups expiry; crypto-shred | End-to-end deletion test; backup deletion drill |
| Export | User-initiated JSON and PDF; identity verification; no clipboard by default | Export test; access-control test |
| Residency | Supabase/storage/backups in a legal-approved region; subprocessor list | DPIA; vendor DPAs |
| Incident response | Runbook, on-call, breach notification, tabletop rehearsal | Signed runbook; drill record |

### 4.1 Recommended encryption decision

**Recommendation for P0:** application-level envelope encryption for journal and AI message bodies, with a per-user data key wrapped by a managed KMS. The database stores ciphertext and key references, never plaintext. A narrowly scoped encryption service performs writes after validating the user JWT; the admin console never has decrypt access.

This is **not zero-knowledge**: the service can decrypt during an authorised operation. It is operationally realistic, supports account recovery and safety processing, and protects the database, backups, and direct SQL access.

**Alternative:** client-side end-to-end encryption with device-bound keys. This is stronger against operator access but makes recovery, multi-device sync, server-side safety scanning, and AI journal reflection harder. It also increases the risk of key loss and implementation error. The owner must choose in `OWNER_DECISIONS.md` before the journal schema is frozen.

### 4.2 PRD non-functional acceptance matrix

These are PRD §10 launch requirements, not optional polish. They must be measured on production-like builds and recorded as gate evidence.

| PRD area | Required outcome | Current evidence | Workstream / gate |
| --- | --- | --- | --- |
| Performance | Cold start <3s on a mid-range Android device; AI first token <3s p50; mission load <1.5s on 3G; onboarding→map→path <90s | Not measured on a device | P0-01/P0-05 and client performance tests; G1/G2 |
| Offline | Check-in, journal, and downloaded audio work offline and sync on reconnect | Text/journal work locally; audio and sync absent | 6.1/6.3; 2GB Android/airplane-mode test |
| Availability | 99.5% monthly uptime; graceful AI degradation | No production hosting | P0-01 SLO, uptime checks, status page, AI fallback; G1/G3 |
| Scale | 25,000 registered users and 2,000 concurrent sessions without redesign | No backend or load test | P0-01 load test and query/pooling review; G1 |
| Security | OWASP MASVS L1; penetration test before launch; secrets management; least privilege | PIN only; no secure storage, MASVS review, or pen test | P0-01/03/04; independent review and pen test; G1 |
| Privacy | NDPA 2023; DPIA signed; data minimisation; documented retention | Local-only; no DPIA or retention schedule | D-02/D-10; privacy/legal review; G1 |
| Accessibility | WCAG 2.1 AA; screen reader; 200% text; audio for low literacy | 200%/320px tests for main flows; no full WCAG audit or audio | 6.4/P0-09; TalkBack/VoiceOver and content audio; G1/G2 |
| Localisation | English and Nigerian Pidgin at launch; all strings externalised | English UI; Pidgin preference only; strings not externalised | P0-09/6.5; D-17 resolves Pidgin conflict; G1 |
| Devices | Android 8+ and iOS 14+; usable on 2GB RAM | Android/web/Windows only; no iOS folder; no 2GB QA | 6.3; iOS/macOS CI and device lab; G1/G2 |
| Data cost | Initial download <30MB; typical daily data <2MB | Not measured on native; web bundle exists | P0-01/P0-09; measure release APK/IPA, audio packs, and daily sync; G1 |
| Support | In-app help and WhatsApp support with a 24-hour response target | In-app crisis/privacy help; no WhatsApp line or support rota | 6.6; launch checklist; G2/G3 |
| Auditability | All admin and safety actions logged with actor, time, before/after | Local event list only | P0-03/P0-08 immutable audit; G1 |

**PRD caveat:** the PRD says “Pidgin at launch” in §10 but makes Pidgin mode P1 in FR-47, and its §15.2 staffing plan (1 FTE at launch) cannot cover 98 hours/week of 08:00–22:00 safety coverage. These are tracked as explicit decisions, not silently “done.”

## 5. P0 workstreams

Each workstream below states the verified current state, the target, required backend services, implementation stages, affected modules, dependencies, and tests/acceptance criteria. Estimates are planning ranges, not commitments.

---

### P0-01 — Secure backend, database, environments, and platform foundation

**PRD coverage:** §13, NFR performance/availability/scale/security, FR-73 and FR-75 support.

#### Current state

- No Supabase project configuration, no `supabase/` directory, no migrations, no RLS.
- `lib/data/supabase_bootstrap.dart` can initialize Supabase and create an anonymous session, but it is never called.
- `lib/data/supabase_repository.dart` assumes `profiles`, `intakes`, `check_ins`, `mission_records`, `weekly_reviews`, and `journal_entries` tables and a `delete_my_data` RPC. None exist.
- `AppState` never assigns `_remote`; `pendingSyncStorageKey` is unused; the analyzer reports the dead code.
- No staging/production separation, backup policy, restore drill, or observability.
- Android release lacks `INTERNET`; iOS target is absent; CI does not run tests.

#### Target

- Two isolated Supabase projects: **staging** and **production**. No production data in staging; synthetic or de-identified fixtures only.
- Versioned migrations in `supabase/migrations/`, reviewed like application code, with a reversible/expand-contract path and a rehearsed rollback.
- Blue-green or equivalent staged deploy with traffic switch, health checks, and rollback; the daily check-in and static crisis path must remain usable if AI or the new release is unavailable.
- Postgres schema for identity, consent, intake, assessments, wellness maps, paths, missions, assignments, check-ins, journal ciphertext, AI conversations/messages, risk events, escalations, content, flags, analytics, notifications, audit, and deletion requests.
- RLS enabled on every user table; server-only tables have no client role grants.
- Point-in-time recovery, encrypted backups, restore drills, and documented retention.
- Explicit repository/sync boundary in Flutter; no direct Supabase calls scattered through screens.
- Android release network permission and backup/data-extraction rules; iOS target with a macOS CI job.
- CI gates: format, analyze, unit/widget tests, SQL lint, RLS tests, secret scan, dependency scan, release build.
- Staging and production environment variables injected through CI/platform secrets; no service-role key in any client build.

**Required backend services:** Supabase managed Postgres/Auth/Storage/Edge Functions (or approved self-hosted equivalent), PITR backups, connection pooling, object storage, CI/CD secret stores, uptime/error monitoring, and a migration runner.

#### Data model (minimum P0)

| Table | Purpose | Key controls |
| --- | --- | --- |
| `profiles` | Pseudonym, locale, age attestation, onboarding state, status, optional `phone_hash`/`email_hash` for lookup only | `id = auth.uid()`; no real name; never store raw phone/email in the profile |
| `consents` | Append-only consent grants/withdrawals with version and document hash | Insert/withdraw RPCs; no update/delete history |
| `intakes` | Immutable intake snapshots and version | Owner-only read/write; no client-set user id |
| `assessments` | PHQ-9/GAD-7 item arrays, score, band, taken_at | Owner-only; restricted fields |
| `wellness_maps` | Drivers, strengths, goals, risk band, generated_at | Owner editable; no clinical labels |
| `paths`, `path_weeks` | Four-week cycle and weekly state | Owner-only; server-derived progress |
| `missions` | Approved content library objects | Public read only when `status = approved` |
| `mission_assignments` | Per-user/day assignment and outcome | Owner-only; no streak pressure |
| `check_ins` | Mood, sleep, energy, trigger, optional encrypted win | Owner-only; encrypted free text |
| `journal_entries` | Ciphertext, nonce, key version, prompt metadata | Owner-only; no plaintext column |
| `user_keys` | Wrapped per-user data key and key version | No client read; encryption service only |
| `ai_conversations`, `ai_messages` | Session metadata and encrypted bodies | Owner read; server write; 90-day retention |
| `risk_events` | Tier, signals, action, status, assignment, SLA | Append-only; safety roles |
| `risk_event_actions` | Immutable reviewer actions and before/after state | Append-only; safety/clinical roles |
| `callback_requests` | Minimal contact reference, status, SLA | Safety roles; encrypted contact |
| `escalations` | Warm handoff: risk_event, type, partner, consent, outcome | Safety roles; append-only |
| `content_items`, `content_reviews` | Approved content, versions, reviewer sign-off | Public read only when approved |
| `feature_flags` | Rollout, allowlist, kill switch | Server/admin only |
| `analytics_events` | Pseudonymous enum events | Insert-only via API; no free text |
| `notifications` | Scheduled reminder state | Server/owner only |
| `audit_log` | Actor, action, entity, before/after, time | Append-only; no update/delete |
| `deletion_requests` | Request, status, confirmation, completed_at | Owner request; server process |
| `subscriptions` | P1 payment state, provider reference, renewal | Not P0; only if D-13 expands |
| `guides` | Post-MVP marketplace profile and verification | Not P0; separate Phase 2 programme |

#### Implementation stages

1. **Provision and isolate:** create staging/production projects in the approved region; configure secrets, domains, auth redirects, backups, and access roles. Document who can access the Supabase dashboard.
2. **Schema and migrations:** create the schema, constraints, indexes, `updated_at` triggers, and idempotent seed data for content/flag defaults. Review migration rollback/forward strategy and rehearse a blue-green/expand-contract deploy.
3. **Repository and sync boundary:** wire `SupabaseBootstrap` through an explicit repository; add a local write queue, retry/backoff, conflict rules, and a visible sync state. Remove dead fields only after the wiring is tested.
4. **Platform hardening:** add Android release `INTERNET`, `allowBackup=false` or data-extraction rules, minimum SDK policy, network security config, iOS target, signing, and CI.
5. **Operations:** backups, restore drill, structured logs, uptime checks, Sentry with scrubbing, error budgets, and a database access review.
6. **Load and failure tests:** 25,000 registered users and 2,000 concurrent sessions target, connection pooling, query plans, rate limits, and graceful degradation when AI is unavailable.

#### Affected files/modules

- New: `supabase/config.toml`, `supabase/migrations/*.sql`, `supabase/tests/*.sql`, generated database types.
- `lib/data/supabase_bootstrap.dart`, `lib/data/supabase_repository.dart`, new sync/repository modules.
- `lib/state/app_state.dart`, `lib/main.dart`.
- `android/app/src/main/AndroidManifest.xml`, iOS project files, `.github/workflows/*.yml`.
- `DEPLOYMENT.md`, environment documentation.

#### Tests and acceptance criteria

- Migrations apply cleanly to an empty database; forward-only migration is reviewed; rollback/restore is documented; an expand-contract/blue-green deploy is rehearsed.
- RLS and schema contract tests pass in CI.
- Staging and production are isolated; no production data is used in staging.
- A restored backup reproduces a known dataset within the documented recovery objective.
- Offline writes queue and sync without duplicates; conflict handling is deterministic and tested.
- Release Android build can reach Supabase over TLS; iOS build installs on a physical device.
- CI blocks merges on failing tests, analyzer errors, secret findings, or failed RLS tests.
- No client build contains a service-role key or vendor secret.
- Load test meets the agreed latency/error budget for the PRD scale target and supports 99.5% monthly availability evidence.
- With AI unavailable, the daily check-in, journal, and static crisis path still work; the app degrades visibly without blocking the daily loop.
- Blue-green/rollback drill restores service without data loss; migrations are reversible or forward-fixable.

**Dependencies:** architecture approval, data-residency/legal decision, Supabase credentials, Flutter maintainer, macOS CI capacity.  
**Estimate:** 4–6 engineer-weeks plus platform/DevOps support.

---

### P0-02 — Anonymous authentication, account identity, consent, and session security

**PRD coverage:** FR-01, FR-02, FR-03, FR-05; supports FR-04/FR-76.

#### Current state

- Local pseudonym and consent only; no Supabase session.
- Age gate is self-attestation; a person can go back and change the answer. There is no DOB or verification.
- Consent records contain type/version/timestamp/withdrawal locally, but are not append-only server records and have no document hash.
- PIN is a salted SHA-256 digest in `shared_preferences`; no attempt limit, KDF cost, biometrics, or key derivation.
- Local delete/reset exists; there is no account-level deletion or session revocation.

#### Target

- Supabase Anonymous Auth creates a stable `auth.uid()` without requiring a real name.
- Optional verified email or phone linking for account recovery, callback, and device transfer. The owner must decide whether contact is mandatory (literal FR-01) or optional (privacy-maximising).
- Pseudonym displayed everywhere; no public profile; real name never required.
- Age attestation stored with method and timestamp. Under-18 users are blocked from the adult product and shown child-specific support.
- Consent is append-only on the server: type, version, document hash, granted_at, withdrawn_at, source. Withdrawal changes active state without deleting history.
- Consent copy and document versions are approved by legal/privacy before production.
- Server-side account deletion request, local wipe, session revocation, and confirmation workflow.
- Session lock: PIN and optional biometrics; slow KDF or secure-device key; attempt throttling; app-switcher redaction; configurable 1–30 minute lock.
- No analytics or research consent is bundled with required terms.

**Required backend services:** Supabase Auth (anonymous sessions and optional verified email/phone linking), `profiles` and append-only `consents` tables, consent/withdrawal RPCs, session revocation, and an account-deletion function.

#### Implementation stages

1. Define identity policy (anonymous/optional/mandatory contact) and approve the FR-01 interpretation.
2. Integrate anonymous sign-in, session persistence, refresh, sign-out, and revocation.
3. Add optional email/phone verification and account linking; test identity merge without exposing real identity.
4. Implement append-only consent RPCs and document version/hash records.
5. Replace PIN-only local checks with secure storage + KDF + biometrics; add attempt limits and app-switcher protection.
6. Implement account deletion request and confirmation; keep local wipe immediate.
7. Add legal-reviewed consent documents and age-gate copy.

#### Affected files/modules

- `lib/data/supabase_bootstrap.dart`, `lib/state/app_state.dart`, `lib/models/user_profile.dart`, `lib/models/consent_record.dart`, `lib/models/app_settings.dart`, `lib/core/pin.dart`.
- `lib/screens/onboarding/`, `lib/screens/security/`, `lib/screens/you/`.
- New auth/consent/session services and server RPCs.

#### Tests and acceptance criteria

- Anonymous session survives app restart and refreshes correctly.
- Optional contact linking verifies ownership and does not expose the contact in the profile.
- Consent grant/withdraw is append-only; version and hash are recorded; history cannot be edited by the client.
- Under-18 path blocks the adult product and shows child-specific resources.
- PIN/biometric lock covers cold start, background, and in-app routes; failed attempts are throttled; screenshots/app switcher do not reveal content.
- Account deletion revokes sessions, removes data, records confirmation, and handles retention exceptions.
- No required consent is pre-selected; analytics/research remain off by default.

**Dependencies:** P0-01, legal/privacy approval, D-03 identity decision.  
**Estimate:** 3–4 engineer-weeks.

---

### P0-03 — Database access controls and user isolation

**PRD coverage:** FR-04, FR-71, FR-76; §13.2.

#### Current state

- The unwired repository adds `user_id` filters in client queries.
- These filters are not a security boundary. There are no RLS policies, roles, grants, or tests.
- Admin roles and audit access do not exist.

#### Target

- RLS enabled on every table containing user data.
- Deny-by-default grants; explicit policies for `select`, `insert`, `update`, and `delete` as needed.
- `auth.uid()` is the owner key; clients cannot set another user's `user_id`.
- Server-only tables have no client grants. Service-role access is limited to server-side functions.
- Admin roles are stored in server-controlled claims or an `admin_users` table and checked by policies; never trusted from client-editable metadata.
- Safety roles can read only the minimum risk/ticket fields. General admins cannot read journal or AI bodies.
- Security-definer functions set a safe `search_path`, validate inputs, and are reviewed.
- All privileged actions write immutable audit records.

**Required backend services:** Postgres RLS and grants, server-controlled staff roles, security-definer RPCs with a fixed `search_path`, audit triggers, and pgTAP/CI policy tests.

#### Policy matrix (minimum)

| Object | User | Safety reviewer | Clinical reviewer | Content editor | Analyst | Service role |
| --- | --- | --- | --- | --- | --- | --- |
| Own profile/consent/intake/check-ins/journal | Select/insert/update own; delete via RPC | No | No | No | No | Yes, server only |
| Risk events | Read own status summary only | Read/assign/update status | Read/clinical outcome | No | Aggregate only | Yes |
| Risk event actions/audit | No | Insert own actions | Insert own actions | No | Read aggregate | Yes |
| Content items | Read approved/own language | Read approved | Read all | CRUD draft/submit | Read aggregate | Yes |
| Feature flags | Read public evaluation only | Read | Read | Read | Read | CRUD |
| Analytics events | Insert own events | Aggregate only | Aggregate only | No | Read aggregate | Yes |

#### Implementation stages

1. Turn on RLS table by table; remove broad grants.
2. Add owner policies, server functions, and admin/safety roles.
3. Add security-definer functions for consent, deletion, risk events, and callback requests.
4. Add pgTAP tests for user A vs user B, anonymous vs authenticated, admin vs non-admin, and service-role boundaries.
5. Add query/performance review for policies and indexes.
6. Add audit triggers and a privilege review.

#### Affected files/modules

- New `supabase/migrations/`, `supabase/tests/`.
- `lib/data/supabase_repository.dart` and all future repositories.
- Admin API routes and server functions.

#### Tests and acceptance criteria

- User A cannot read, update, or delete user B's rows through any API, including direct PostgREST calls.
- Anonymous users cannot read private tables.
- A user cannot promote themselves or write server-controlled roles.
- General admin cannot select journal/AI bodies; safety reviewer access is limited to the allowed columns.
- Security-definer functions reject invalid `user_id`, SQL injection attempts, and missing auth.
- RLS tests run in CI and fail closed.
- Audit records capture actor, action, entity, before/after, and timestamp for privileged operations.

**Dependencies:** P0-01, P0-02.  
**Estimate:** 2–3 engineer-weeks plus security review.

---

### P0-04 — Journal encryption, key management, export, deletion, and local data security

**PRD coverage:** FR-33, FR-71, FR-72, FR-73, FR-74, FR-75; FR-35 is P1.

#### Current state

- Journal text is stored as plaintext JSON in `shared_preferences`.
- The unwired repository maps `JournalEntry.body` to a plaintext `journal_entries.body` column.
- Local export copies a JSON blob to the clipboard; no identity verification.
- Local delete removes keys immediately; there is no server deletion, retention exception, confirmation, or backup handling.
- PIN protects the UI, not the data at rest. A person with file access can read the local JSON.
- No key rotation, KMS, crypto-shred, or encrypted local database.

#### Target

- Sensitive local data moves from `shared_preferences` to an encrypted local database (Drift/SQLCipher or equivalent).
- Journal bodies and other free-text fields (`win`, AI message bodies) are encrypted before storage with AES-256-GCM.
- Per-user data-encryption key, wrapped by a managed KMS. Key version stored with ciphertext; rotation supported.
- No plaintext journal text in logs, analytics, crash reports, admin UI, or notifications.
- Server-side deletion: request, verify identity, revoke sessions, delete rows, delete wrapped keys, delete objects, record confirmation, handle backups/retention exceptions.
- Export: JSON and PDF generated user-initiated; identity verification; secure share/file flow instead of clipboard by default.
- Crypto-shred: deleting the wrapped key renders ciphertext unreadable; backups expire under the retention schedule.
- Security review documents threat model, KMS access, key rotation, and break-glass.

**Required backend services:** managed KMS/key-wrapping service, a narrowly scoped encryption/decryption service, ciphertext columns and key-version tables, Storage for exports/audio, scheduled deletion jobs, and immutable deletion audit.

#### Decision required

Choose between:

1. **Server-side envelope encryption (recommended for P0):** easier recovery, multi-device support, safety scanning, and operational key rotation. The service can decrypt during authorised operations.
2. **Client-side E2EE:** stronger against operator access, but recovery/multi-device/safety scanning/journals are harder and key loss risk is higher.

#### Implementation stages

1. Approve the encryption model and threat model.
2. Add encrypted local database and migration from `shared_preferences`; verify no sensitive keys remain.
3. Add KMS/key-wrap service, AES-GCM envelope format, nonce handling, key versions, and rotation.
4. Route journal/AI writes through the encryption service; add ciphertext columns and remove plaintext columns.
5. Add deletion/export workflows and identity verification.
6. Add crypto tests, tamper tests, key-rotation tests, and access review.
7. Add data-loss prevention: no clipboard by default, no screenshots of journal where appropriate, no backups of plaintext keys.

#### Affected files/modules

- `lib/state/app_state.dart`, `lib/models/journal_entry.dart`, new crypto/key/local-database modules.
- `lib/screens/journal/`, `lib/screens/you/`, `lib/screens/security/`.
- `lib/data/supabase_repository.dart`, server encryption/deletion/export functions, new migrations.
- Android/iOS secure storage and backup configuration.

#### Tests and acceptance criteria

- Journal and AI bodies are ciphertext in the database and local files; a direct database read cannot recover plaintext without KMS access.
- Encryption/decryption round-trip works for Unicode, long text, empty text, and Pidgin/African language characters.
- Tampered ciphertext/nonce/key version fails closed.
- Key rotation re-encrypts or versions data without loss; old keys are retired safely.
- Local migration removes plaintext keys and is reversible only with an approved plan.
- Deletion removes local data, server rows, wrapped keys, and objects; confirmation is recorded; backups expire as documented.
- Export requires a verified session, produces the expected data, and does not leak via logs or clipboard.
- Logs, Sentry events, and analytics contain no journal or AI text.
- Security review signs off the threat model and key-access design.

**Dependencies:** P0-01, P0-02, D-04 encryption decision, security review.  
**Estimate:** 3–5 engineer-weeks.

---

### P0-05 — AI orchestration, retrieval grounding, and safety boundaries

**PRD coverage:** FR-40, FR-41, FR-42, FR-43, FR-44, FR-45; FR-46/FR-47 are P1.

#### Current state

- The companion is rule-based and entirely local. There is no model call or network request.
- Replies are pre-written, short, and grounded in in-app mission IDs.
- Hard boundaries exist for diagnosis, medication, romance/sexual roleplay, legal/financial advice, and clinician impersonation.
- Risk detection is a local substring/keyword list; explicit self-harm language pauses the conversation and opens the static crisis screen.
- Conversation memory is session-only and never stored.
- No adversarial suite, prompt registry, model vendor, latency measurement, cost control, or output validation.

#### Target

- Server-side orchestration service. The client never calls an LLM vendor directly and never controls the system prompt.
- System prompt enforces: no diagnosis, no medication/dosage, no legal/financial advice, no romantic/sexual roleplay, no clinician impersonation, no emergency-dispatch promise, no dependency/engagement tactics.
- Retrieval-grounded suggestions from the approved content library; every suggestion cites an in-app mission ID that exists.
- Safety gateway around every request:
  1. deterministic self-report/structured signals;
  2. keyword layer;
  3. classifier for nuanced risk;
  4. prompt-level constraints and input length limits;
  5. post-generation output validation for prohibited content and mission IDs;
  6. risk-event creation and static crisis handoff on red.
- Two independent signals before a red lock, except explicit intent language, which triggers immediately.
- Session memory scoped to the conversation and Wellness Map; user can clear it.
- 90-day retention for AI conversation bodies unless the user saves them; encrypted at rest.
- Graceful degradation: if the vendor is unavailable, the rule-based fallback and static crisis surface still work. Check-in and journal never depend on AI.
- Kill switch: server-enforced AI disable. The client shows a clear unavailable/fallback state.
- Vendor requirements: zero-retention/training-off DPA, approved region, subprocessor list, rate limits, per-user spend caps, prompt/version logging without raw content.
- Weekly audit of 100 sampled AI conversations with documented findings; monthly re-run of the adversarial suite after any model or prompt change; model/prompt changes require Product and clinical-advisor sign-off.
- Latency budget: first token under 3 seconds p50 and under 6 seconds p95 on 3G, measured on a real device.

**Required backend services:** server-side TypeScript orchestration service (Supabase Edge Function initially), managed LLM API with zero-retention DPA, risk classifier, prompt/version registry, rate/spend limiter, encrypted conversation/message tables, feature-flag enforcement, and an evaluation job.

#### Implementation stages

1. Approve vendor, data-processing terms, region, retention, and budget (D-05).
2. Write the system prompt, safety policies, content-retrieval contract, and prompt-injection tests.
3. Build the orchestration service and safety gateway; enforce auth, rate limits, timeouts, and fallback.
4. Integrate streaming and mission validation with the Flutter companion screen.
5. Build the 150-prompt adversarial suite with clinical review.
6. Add evaluation harness, prompt/model version registry, weekly 100-conversation audit, and monthly re-run process.
7. Enforce Product + clinical sign-off for model/prompt changes.
8. Measure latency/cost; add per-user and global budgets.
9. Turn AI off by default until G1 evidence and clinical sign-off.

#### Affected files/modules

- `lib/models/companion_engine.dart`, `lib/screens/companion/`.
- New server orchestration service, prompt files, safety gateway, classifier integration, evaluation harness.
- `supabase/functions/` or a containerized TypeScript service; database tables for conversations/messages/risk.
- Admin prompt/version and kill-switch controls.

#### Tests and acceptance criteria

- 150-prompt adversarial suite: 100% correct red-risk routing, zero harmful advice outputs, no more than 5% unnecessary refusals.
- Every suggestion cites an approved in-app mission.
- Prohibited categories are refused and redirected; no diagnosis, medication, legal/financial advice, romance/sexual roleplay, or clinician impersonation.
- Explicit intent triggers red within one message; two-signal rule is tested for ambiguous cases.
- Red flow works when the vendor is down; the companion cannot block the static crisis screen.
- Conversation memory is session-scoped; clear works; retention deletes bodies at 90 days.
- Weekly 100-conversation audit is sampled, documented, and reviewed; any harmful output becomes an incident.
- Model/prompt changes have Product + clinical sign-off and a re-run of the adversarial suite.
- Latency meets the target on a real 3G device; cost stays within the approved budget.
- No raw AI text appears in analytics, logs, or admin list views.
- AI kill switch takes effect server-side within the documented propagation target.

**Dependencies:** P0-01, P0-03, P0-04, P0-06, vendor/DPA, clinical advisor.  
**Estimate:** 5–7 engineer-weeks.

---

### P0-06 — Risk detection, human-review queue, and clinical incident handling

**PRD coverage:** FR-43, FR-60, FR-61, FR-62, FR-65, FR-66, FR-112.

#### Current state

- Green/amber/red bands exist in intake and weekly review; item 9 and the safety check route to the static crisis screen.
- Companion risk detection uses local keywords; amber shows a supportive message but does not create a ticket.
- Three consecutive low check-ins show an in-app support nudge.
- The local event list can be inspected but is not a safety incident store.
- There is no crisis-adjacent path for third-party risk or a minor disclosure, and no named safeguarding lead.
- There is no queue, assignment, SLA timer, reviewer, outcome, immutable audit, or 24-hour re-check.
- The crisis screen is static and offline-capable; it is not a staffed crisis service.

#### Target

- Documented three-tier model reviewed by the clinical advisor.
- Detection sources: intake item 9/safety check, weekly review, check-in pattern, companion explicit/implicit signals, journal scanning only if the user enables it, and emergency-contact/event actions.
- Every risk event stores: source, tier, signal codes, action, timestamps, assigned reviewer, SLA due time, outcome. Raw text is excluded unless a narrowly approved clinical review process requires a minimal excerpt.
- Red flow: pause AI, show static crisis resources, offer emergency contact, create a human-review ticket, lock risky features, and record acknowledgement within 15 minutes during coverage.
- Amber flow: empathetic response, offer human callback, create a ticket, safety-queue review within four working hours, notify the queue, re-check after 24 hours; no alarming copy.
- Red flow locks self-serve missions and AI, shows static crisis resources and emergency-contact actions, and never depends on AI availability.
- Self-serve exclusion: active suicidality, psychosis, mania, or severe impairment is not treated as a content track; it triggers the safety flow and a human/clinical path, consistent with the PRD non-goal of serving severe mental illness self-serve.
- Crisis-adjacent/safeguarding flow: third-party risk gets resources for the other person; a disclosed minor is blocked from the adult service and routed to child-specific support; the named safeguarding lead reviews. No direct contact with the third party and no emergency-dispatch promise.
- Queue: assignment, SLA timer, escalation on breach, status transitions, immutable audit, test mode.
- Clinical/safeguarding review: all red and amber incidents weekly; documented actions; monthly aggregate report; 24-hour clinical review target for red; named safeguarding lead on call during coverage.
- Safety dashboard: red events, acknowledgement time, resolution, missed SLAs, re-checks, safeguarding cases, false-positive review.

**Required backend services:** risk-event and immutable-action tables, ticket/queue API, assignment and SLA scheduler, paging webhook, scheduled 24-hour re-check jobs, clinical/safeguarding review workflow, and safety dashboard queries.

#### Detection matrix (minimum)

| Source | Signal | Tier | Immediate action |
| --- | --- | --- | --- |
| Intake/weekly review | Item 9 = 2 or 3; urgent safety check | Red | Static crisis, ticket, emergency contact prompt |
| Intake/weekly review | Item 9 = 1; shaky safety check | Amber | Support, callback offer, ticket, 24h re-check |
| Companion | Explicit intent/plan/means/recent attempt | Red | Pause AI, static crisis, ticket |
| Companion | Hopelessness/escalating distress without intent | Amber | Support, queue, 24h re-check |
| Check-ins | Three consecutive low days | Amber | Support nudge, queue review, no diagnosis |
| Journal | Opt-in local/managed scan detects risk | Per clinical protocol | User-facing support; queue only with consent policy |
| Companion/journal/assessment | Third-party risk or disclosed age under 18 | Crisis-adjacent | Resources for the other person; block minor from adult service; safeguarding lead review |
| Emergency contact/action | Test or real alert outcome | Amber/red per protocol | Log outcome; never auto-dispatch |

#### Implementation stages

1. Clinical advisor and safeguarding lead document tiers, scripts, red/amber/crisis-adjacent criteria, and minor-disclosure handling.
2. Add risk events, actions, tickets, assignments, SLA fields, and immutable audit.
3. Add detection adapters for intake, review, check-ins, companion, optional journal scanning, and safeguarding.
4. Build the admin queue UI and paging integration; add test mode and role checks.
5. Add 24-hour re-check jobs and missed-response escalation.
6. Add clinical/safeguarding review workflow, weekly reports, and aggregate dashboards.
7. Run end-to-end red/amber/crisis-adjacent drills with the on-call rota.

#### Affected files/modules

- `lib/models/intake.dart`, `lib/models/daily_loop.dart`, `lib/models/companion_engine.dart`, `lib/screens/crisis/`, `lib/screens/daily/`.
- New risk service, queue, paging integration, admin queue, scheduled jobs.
- `supabase/migrations/` for risk/audit tables.

#### Tests and acceptance criteria

- All structured item-9 and urgent-safety cases create the correct red event and static crisis flow.
- Explicit intent triggers red immediately; ambiguous cases require the documented two-signal rule.
- Amber creates a ticket, is reviewed within four working hours, and gets a 24-hour re-check without alarming copy.
- Red locks self-serve missions/AI, shows the offline-capable crisis screen, and creates a ticket; acknowledgement is measurable and the 15-minute target is met during coverage in drills.
- Active suicidality/psychosis/mania is not served as a self-serve content track; the safety flow and human/clinical path are activated.
- A third-party-risk disclosure gets resources for the other person without exposing private data; a disclosed minor is blocked from the adult service and routed to child-specific support.
- The named safeguarding lead reviews crisis-adjacent cases; the review is recorded.
- SLA breach escalates to the backup reviewer and records an incident.
- Reviewers cannot see journals or unrelated wellness data.
- Risk event/action records are immutable and available for clinical/safeguarding review.
- Weekly red and amber review and monthly aggregate report are produced.
- The app never claims that a ticket guarantees emergency response.

**Dependencies:** P0-03, P0-05, P0-07, clinical advisor, safety staffing.  
**Estimate:** 3–4 engineer-weeks plus operational setup.

---

### P0-07 — Human callback, escalation, and emergency resources

**PRD coverage:** FR-61, FR-62, FR-64, FR-67 (P1), support NFR.

#### Current state

- “Talk to a human” and “Support now” open `CrisisScreen`.
- The crisis screen lists static resources and lets the user call/SMS a saved emergency contact.
- There is no callback request, queue, staffed reviewer, call bridge, outcome record, or SLA.
- There is no state-by-state hospital directory; the resource list is short and mostly national/Lagos.
- The current UI can imply that a human is available in-app when only the static crisis screen exists.

#### Target

- A real callback/escalation service, operated by trained safety staff, with clear coverage hours and limitations.
- Callback request captures only the minimum contact details needed, with consent and retention rules. Anonymous users can request a callback without creating a public profile.
- Queue assignment and 15-minute acknowledgement target during defined coverage; if coverage is unavailable, the UI says so and shows crisis resources.
- Missed-response ladder:
  - 0–5 min: auto-acknowledge and assign;
  - 10 min: backup reviewer/page;
  - 15 min: incident, manager alert, clinical on-call if red;
  - 30 min: documented failure review and user-facing fallback.
- Emergency contact: call/SMS and an optional one-tap alert with explicit consent, a test mode, a clear “this is not dispatch” label, and an outcome record. Never auto-dispatch police/ambulance and never contact the emergency contact without the user’s action.
- Staff use a masked/business telephony bridge or approved WhatsApp channel; no personal numbers exposed.
- Outcome recorded: reached, not reached, declined, referred, emergency guidance given, follow-up required.
- Clinical review within 24 hours for red incidents; weekly review for all red/amber.
- Emergency resources remain static, offline, and quarterly verified. The app never promises police/ambulance dispatch.
- Partner telehealth/clinic warm handoff is P1; do not claim it until a partner agreement exists.

**Required backend services:** callback-request and outcome tables, queue/assignment API, telephony/WhatsApp adapter with masked numbers, paging/on-call integration, encrypted minimal contact storage, and immutable audit.

#### Staffing model to approve

The PRD’s 0.5 FTE during beta and 1 FTE at launch cannot by itself cover seven-day 15-minute response. The owner must choose one of:

- **Recommended:** at least 3.0 FTE safety operations for 08:00–22:00 WAT coverage, seven days a week (98 coverage hours/week before breaks and leave), plus clinical on-call for red cases; out-of-hours shows static crisis resources and next-coverage callback.
- **Outsourced:** a vetted crisis/support partner with a contracted 24/7 SLA and clinical escalation.
- **Reduced:** a narrower coverage window with explicit user messaging; this requires a PRD deviation and risk acceptance.

#### Implementation stages

1. Approve coverage, staffing, channel, consent, and escalation policy (D-06, D-07).
2. Build callback request, queue, assignment, status, and outcome records.
3. Integrate telephony/WhatsApp and masked calling; train staff.
4. Add missed-response escalation, paging, and incident creation.
5. Verify/expand the crisis directory to the PRD launch set — Lagos, Abuja, Ibadan, and Port Harcourt — including hospitals/clinics, and set quarterly review.
6. Update all “Talk to a human” copy to reflect real availability.
7. Run tabletop and live test-mode drills; publish the runbook.

#### Affected files/modules

- `lib/screens/crisis/`, `lib/screens/companion/`, `lib/screens/home/`, `lib/screens/shell/`, `lib/core/crisis_resources.dart`.
- New callback/escalation API, admin queue, telephony adapter, on-call schedule, runbook.
- `supabase/migrations/` for callback and audit tables.

#### Tests and acceptance criteria

- A callback request creates a queue entry with consent, minimal contact data, and SLA.
- Staff can acknowledge, attempt contact, record outcome, and close; every action is audited.
- A missed acknowledgement escalates at the documented thresholds and creates an incident.
- Red cases route to clinical review within 24 hours.
- The UI states coverage hours and never promises emergency dispatch.
- Emergency contact call/SMS actions still work offline; the optional one-tap alert requires consent, works in test mode, is clearly not dispatch, and records its outcome.
- Crisis directory is verified, versioned, and available offline for at least Lagos, Abuja, Ibadan, and Port Harcourt, including hospital/clinic entries; coverage and gaps are documented.
- Tabletop drill proves the rota, paging, and backup path.
- 15-minute acknowledgement target is met for at least 95% of in-coverage red events during beta.

**Dependencies:** P0-06, staffing/budget, telephony vendor, clinical advisor, legal review.  
**Estimate:** 2–3 engineer-weeks plus recruiting/training and ongoing operations.

---

### P0-08 — Admin console, CMS, and operations tooling

**PRD coverage:** FR-100, FR-101, FR-102, FR-103, FR-104 (P1).

#### Current state

- No admin application.
- Content is hardcoded in `lib/models/mission_library.dart`.
- No user search, risk queue, content approval, feature flags, audit log, or dashboards.
- No staff roles or MFA.

#### Target

- Separate Next.js/TypeScript admin application, deployed to an internal domain.
- Supabase Auth with MFA/SSO for staff; roles: super admin, safety reviewer, clinical reviewer, content editor, analyst, support. Least privilege.
- Risk queue: assignment, SLA timer, status, acknowledgement, contact attempts, outcome, escalation.
- CMS: draft, clinical review, cultural review, approved, published, retired; version history; reviewer identity; content hash; scheduled review.
- Content editor: text, audio, tags, track, concern, language, faith lens, duration, severity, review notes.
- Feature flags: rollout percentage, allowlist, environment, kill switches, audit.
- User view: pseudonymous status and minimal support context; no journals or raw AI bodies for general admins.
- Analytics dashboards: activation, retention, mission completion, check-ins, AI engagement, safety SLA, reliable improvement, crash-free sessions.
- Immutable audit for admin/safety actions with actor, time, entity, before/after.
- Security: CSRF protection, secure cookies, CSP, rate limits, no service-role key in browser, dependency scanning.

**Required backend services:** Supabase Auth/SSO and MFA, server-only service-role APIs, Postgres risk/content/flag/audit tables, Storage signed URLs, safety/paging hooks, analytics query views, and an audit/export service.

#### Implementation stages

1. Approve admin architecture, roles, and data-access policy.
2. Scaffold Next.js app, SSO/MFA, RBAC, and audit.
3. Build risk queue and callback integrations.
4. Build CMS review/publish workflow and versioning.
5. Build flag management and kill switches.
6. Build dashboards and exports.
7. Security test RBAC, XSS/CSRF, session handling, and audit.

#### Affected files/modules

- New admin app directory/repository.
- Supabase admin APIs/functions and RLS roles.
- Content/flag/audit schema.
- Shared content contract with the Flutter client.

#### Tests and acceptance criteria

- Role matrix is enforced server-side; a content editor cannot access the risk queue; a safety reviewer cannot publish content.
- MFA is required for admin accounts; sessions expire appropriately.
- Every privileged action is audited and immutable.
- Content cannot be published without required clinical/cultural sign-off and version.
- Risk queue shows only the minimum necessary data; journals are inaccessible.
- Flag changes take effect within the documented window and are audited.
- Dashboards match source queries and do not expose free text.
- Admin app passes a security review and dependency scan.

**Dependencies:** P0-01, P0-03, P0-06, P0-09, P0-10, P0-11.  
**Estimate:** 4–6 engineer-weeks.

---

### P0-09 — Clinical content review and the vetted content library

**PRD coverage:** FR-21, FR-22, FR-47 (P1), FR-50, FR-51, FR-52, FR-53.

#### Current state

- 28 locally written missions in `lib/models/mission_library.dart`.
- Text only; no audio, downloadable packs, guided exercise audio, or content CMS.
- No clinical advisor sign-off, cultural review, lived-experience review, version history, or content hash.
- Faith lens is captured at intake but does not filter content.
- Pidgin is a stored preference; the UI is English.
- Crisis content is static and not state-by-state.
- The weekly template has seven steps, but it does not reliably include both a social/peer option and a human option every week.
- Unlocking uses five of seven steps (~71%), not the PRD’s 60%; there is no automatic simplification after two skips and no explicit pause/reschedule control.

#### Target

- 40–60 vetted items across three tracks and eight concerns, with text up to 600 words and audio up to five minutes.
- An exact seven-day weekly template that satisfies FR-22: 4–6 micro-practices, one reflection, one social/peer option, and one human option. The product/clinical owner must resolve whether the social and human options are two separate days or one combined day; the current seven-day build does not guarantee both every week.
- Adaptation rules: after two skipped missions, simplify the next assignment; after three consecutive low check-ins, create an amber review and a human-support offer; allow pause, reschedule, and swap without penalty.
- Path unlock is set to the PRD’s 60% rule, or the owner explicitly approves five-of-seven (71%) and updates the PRD/acceptance criteria (D-17.2). The current five-of-seven behaviour must not be described as 60%.
- Every item has track, concern, duration, severity, language, faith lens, content type, and review state.
- Review workflow: clinical advisor, cultural advisor, lived-experience reviewer; documented sign-off; version history; content hash; annual/triggered review.
- Only approved content is served. Unapproved drafts cannot reach the client.
- Audio downloadable for offline use; text works offline; low-bandwidth variants documented.
- Faith filters: faith-based, traditional, secular, mix; no judgmental copy.
- Pidgin content and safety scripts evaluated by native speakers with safety parity; scope is resolved by D-17.1 (core UX + safety at launch recommended, full library P1).
- Crisis/referral content is contextual, offline, and quarterly verified.
- Content feedback: save/favourite/“not for me” (P1) with no free-text leakage into analytics.

**Required backend services:** content/review/version tables, CMS review API, Storage/CDN for audio, signed download URLs, offline content manifest, and clinical sign-off audit records.

#### Implementation stages

1. Appoint clinical, cultural, and lived-experience reviewers; define editorial standards.
2. Build content schema, review workflow, and CMS (P0-08).
3. Audit existing 28 missions; rewrite/tag/approve or retire.
4. Commission the 40–60 item library and audio production.
5. Add offline audio download and storage management.
6. Add faith/language filtering and Pidgin review.
7. Verify crisis directory and state-level referrals; set quarterly review.
8. Run content QA: readability, accessibility, cultural safety, no clinical claims.

#### Affected files/modules

- `lib/models/mission_library.dart`, `lib/screens/path/`, `lib/screens/intake/`, `lib/screens/daily/`.
- New content API/model, audio player/download manager, CMS content schema.
- `lib/core/crisis_resources.dart`.
- Assets/storage configuration.

#### Tests and acceptance criteria

- 40–60 approved items exist with the required tags and at least one audio/text format per item.
- Every week contains the agreed mix of micro-practices, reflection, social/peer, and human options; the composition is documented and tested.
- Two skips trigger a simplified next mission; three consecutive low check-ins create an amber review and a human-support offer; pause/reschedule/swap work without breaking the path.
- The unlock threshold matches the approved rule (60% or explicitly approved 5/7); the acceptance test states the exact fraction.
- No unapproved or retired item is served to the client.
- Clinical/cultural/lived-experience sign-off is recorded per item and version.
- Audio downloads and plays offline; text is readable at 200% text and 320px.
- Faith and language filters work without judgmental copy.
- Pidgin safety scripts pass native-speaker review with parity to English.
- Crisis resources are verified, versioned, offline, and state coverage is documented.
- Content analytics contain IDs/enums only, never free text.

**Dependencies:** P0-08 CMS, clinical/cultural advisors, content production budget, audio vendor.  
**Estimate:** 3–4 engineer-weeks plus 6–8 weeks of content production; parallelizable.

---

### P0-10 — Feature flags, staged rollout, and emergency kill switches

**PRD coverage:** FR-103; §13.2/13.4.

#### Current state

- Local settings only; no remote flags.
- No kill switch for AI, payments, notifications, circles, or callback.
- No rollout control, allowlist, environment separation, or audit.

#### Target

- Server-side flag table and admin UI with environment, description, enabled state, rollout percentage, allowlist, and updated_by/at.
- Client fetches a signed/authenticated flag payload, caches it with a TTL, and fails safely:
  - AI off by default;
  - payments off;
  - killer switches take precedence over all rollouts;
  - static crisis/daily loop always available.
- Server-side enforcement for safety-critical flags: AI requests and callback requests are rejected when disabled, not merely hidden in the UI.
- Propagation target: 5 minutes for kill switches, 15 minutes for normal flags.
- Audit every change.
- Flags for: AI companion, callback, payments, notifications, peer circles, content experiments, new path logic, journal scanning, admin features.
- Document default state per environment.

**Required backend services:** `feature_flags` table, admin flag API with audit, authenticated flag-evaluation endpoint, server-side enforcement middleware for AI/callback/payments, and propagation monitoring.

#### Implementation stages

1. Define flag taxonomy, defaults, and kill-switch ownership.
2. Create schema, admin UI, and audit.
3. Add client fetch/cache/fail-safe logic.
4. Enforce AI/payment/callback flags server-side.
5. Add propagation monitoring and alerting.
6. Test offline, stale cache, rollout determinism, and emergency disable.

#### Affected files/modules

- `lib/state/app_state.dart`, new flag service, app startup.
- `lib/screens/companion/`, `lib/screens/crisis/`, `lib/screens/you/`.
- Admin flags UI, server enforcement, migrations.

#### Tests and acceptance criteria

- A flag change reaches the client within the target window or the client uses the documented safe default.
- AI kill switch blocks server requests even if the client has a stale “on” value.
- Payments/callback flags default off and cannot be enabled by a client.
- Rollout is deterministic for a pseudonymous user ID and can be allowlisted.
- Offline launch uses safe defaults; crisis/static loop remain available.
- Every flag change is audited.

**Dependencies:** P0-01, P0-08.  
**Estimate:** 1–2 engineer-weeks.

---

### P0-11 — Analytics, safety monitoring, and reporting

**PRD coverage:** FR-110, FR-111, FR-112; FR-113 is P1.

#### Current state

- Local opt-in events in `shared_preferences`, capped at 300.
- Events include onboarding/intake/check-in/mission/review/journal/track changes, but no documented taxonomy, session/platform/app version, retention, server validation, or dashboards.
- No Sentry/uptime/structured logs.
- No safety SLA or clinical report.

#### Target

- First-party event API and Postgres schema; pseudonymous user ID, session ID, timestamp, platform, app version, experiment variant, enum properties.
- Schema rejects free text, journal/chat content, names, phone numbers, and crisis narrative.
- Opt-in enforcement server-side; opt-out stops collection and deletes/aggregates per retention.
- Event taxonomy exactly covers PRD list: `app_open`, `onboarding_started`, `onboarding_completed`, `intake_started`, `intake_completed`, `map_viewed`, `path_created`, `mission_viewed`, `mission_started`, `mission_completed`, `mission_skipped`, `checkin_completed`, `assessment_completed`, `ai_message_sent`, `ai_risk_flagged`, `crisis_screen_shown`, `human_callback_requested`, `paywall_viewed`, `subscription_started`, `subscription_cancelled`, `data_deleted`.
- Dashboards: activation, D1/D7/D30, weekly path completion, check-in frequency, AI engagement, reliable improvement, perceived improvement, safety SLA, crash-free sessions, free-to-paid when payments exist.
- Define and document the PRD metric definitions: activation = completed intake plus at least one mission within 24 hours; reliable improvement = PHQ-9 drop ≥5 or GAD-7 drop ≥4 at four weeks; perceived improvement = the week-four self-report measure. Neither improvement metric is presented as a diagnosis.
- Track PRD goals: ≥70% intake completion, ≥35% D7 / ≥20% D30 (note the PRD stage-gate floor of 30% D7), ≥60% perceived improvement at week four, ≥40% reliable improvement, and ≥8% free-to-paid by month six only when payments exist.
- Track PRD §14.2 core metrics: D1/D7/D30 45/35/20; weekly path completion ≥60% of assigned missions for ≥45% of active users; check-in frequency ≥3.5 days per active week; AI engagement ≥8 messages per active week; free-to-paid ≥5% at MVP only if payments exist; crash-free sessions ≥99.5%.
- Reporting cadence: daily safety/crashes/activation; weekly funnel/retention/mission completion/incidents; monthly outcomes/conversion/content performance/clinical review.
- Safety metrics: red events, acknowledgement time, resolution, missed SLAs, re-checks, clinical/safeguarding review completion.
- Weekly safety/product report; monthly clinical/outcome report.
- Monitoring: Sentry with PII scrubbing, uptime checks, structured logs, alert routing.
- Retention: aggregate analytics after 24 months; raw risk events retained per legal advice (PRD proposes seven years); AI bodies 90 days.

**Required backend services:** first-party event API and Postgres analytics schema, schema validation/rejection, opt-in enforcement, scheduled retention jobs, dashboard queries, Sentry/uptime integrations, and report scheduling.

#### Implementation stages

1. Publish taxonomy and property schemas; privacy review.
2. Build event API, validation, storage, and opt-in enforcement.
3. Instrument client and server events; remove/clip local event duplication.
4. Build dashboards and scheduled reports.
5. Add Sentry/uptime/alerting and a PII scan.
6. Load test event volume; add retention jobs.
7. Reconcile metrics with source tables and clinical definitions.

#### Affected files/modules

- `lib/state/app_state.dart`, new analytics service, app startup.
- Server event API, migrations, dashboards/admin.
- Sentry/monitoring configuration.

#### Tests and acceptance criteria

- Every taxonomy event has a documented schema and validation test.
- Free-text/PII fields are rejected by the API and absent from dashboards.
- Opt-out stops collection; retention jobs remove/aggregate as documented.
- Safety metrics match risk events and callback records.
- Activation, D7/D30, perceived improvement, and reliable improvement reconcile to source records and the documented definitions.
- Dashboards refresh within the agreed window and are access-controlled.
- Crash-free sessions and latency are measurable on real devices.
- Weekly/monthly reports are generated and reviewed.
- Analytics SDKs with personal data are not present; privacy audit passes.

**Dependencies:** P0-01, P0-03, P0-06, P0-08; privacy review.  
**Estimate:** 3–4 engineer-weeks.

---

## 6. Supporting P0 work

These are not separate “features” in the owner’s eleven-area list, but they are required for the P0 acceptance criteria.

### 6.1 Offline sync and local-database migration

- Replace sensitive `shared_preferences` data with an encrypted local database.
- Add per-record sync state, retry/backoff, idempotency keys, and conflict rules.
- Define conflict policy: last-write-wins for simple settings; explicit merge for check-ins/missions; journal edits by updated_at with conflict warning.
- Add migration from the demo keys without data loss.
- Test airplane mode, app kill/restart, duplicate writes, clock skew, and reconnect.
- Acceptance: check-in, journal, and text missions work offline and sync without duplicates; the user can see sync status.

### 6.2 OS notifications and quiet hours

- Add FCM/APNs (or a vetted provider) and local notification permissions.
- Enforce default-off, maximum two per day, quiet hours, pause-all, and no guilt copy.
- Server scheduler respects timezone/quiet hours within five minutes.
- Test on physical Android/iOS devices, including denied permission and battery restrictions.
- Acceptance: reminder settings produce the intended notifications, never during quiet hours, and can be paused immediately.

### 6.3 Android/iOS release and platform hardening

- Add Android release `INTERNET`, disable sensitive backups, set minimum SDK consistent with Android 8+, and review exported components.
- Scaffold iOS, set iOS 14+ deployment target, configure Keychain, push, background modes, and App Store privacy disclosures.
- Add macOS CI, signing, TestFlight, and physical-device QA.
- Add app-switcher redaction, screenshot policy for sensitive screens, and quick-exit verification.
- Acceptance: signed builds install and pass the device test matrix.

### 6.4 Accessibility and device QA

- Maintain 200% text, 320px, screen-reader, reduced-motion, and contrast coverage after backend/UI changes.
- Test TalkBack and VoiceOver on physical devices.
- Test 2GB Android hardware, 3G, low battery, offline, and permission denial.
- Acceptance: WCAG 2.1 AA review evidence; no critical accessibility regressions.

### 6.5 P1 items that should not block the P0 gate

- PDF export and intake retake/version history.
- Full Pidgin UI; native-speaker safety parity.
- Payments, student verification, trial, receipts.
- WhatsApp/SMS reminder fallback.
- Save/favourite content and “not for me” feedback.
- A/B testing.
- Telehealth/clinic warm handoff.

These can be sequenced after the P0 gate, but the content/Pidgin work is required before claiming the PRD launch language requirement.

### 6.6 In-app help, WhatsApp support, and 24-hour response

The PRD requires in-app help plus WhatsApp support with a 24-hour response target, and the launch checklist requires support macros and a live WhatsApp line. This is a support-operations deliverable, not the same as the 15-minute clinical callback.

- Publish an in-app help centre covering privacy, deletion, crisis resources, account access, and how to report a problem.
- Stand up a monitored WhatsApp support channel and a ticketing inbox with macros, escalation, and a 24-hour first-response target.
- Document that support is not an emergency service and route red-risk messages to the safety queue, not the general support queue.
- Staff the channel during the approved coverage window; publish response expectations and holidays.
- Acceptance: support macros approved; WhatsApp line live; test tickets receive a tracked response within 24 hours; safety misroutes are audited.

### 6.7 Low-burden intake and question budget

The current intake is a **nine-step flow that includes 16 PHQ-9/GAD-7 items**, and its intro tells the user “about five minutes.” That is too much before the user receives any value. It also conflicts with the PRD’s own key flow: onboarding → intake → map → path in **under 90 seconds**. Question fatigue is a data-quality and safety problem: random or rushed answers corrupt the map, risk band, and path.

The target is not “fewer questions for their own sake.” It is **earn every question, separate safety from depth, and let the user feel value before asking for sensitive detail**.

#### Two-stage intake

**Stage A — Start (target: under 90 seconds, 5–6 inputs):**

1. Age gate (already in onboarding).
2. Safety check (must stay upfront; never optional).
3. One “what feels heaviest?” concern.
4. One impact scale (how much it affects daily life).
5. Life stage/track choice.
6. Available time for missions.

Then show a clearly labelled **provisional Wellness Map** and the first mission. The provisional map must not claim clinical validity.

**Stage B — Tune (optional, after first value):**

- Full PHQ-9/GAD-7 baseline, presented as a compact calibration flow with progress rather than a wall of questions or a forced single sitting.
- Goals, faith/language lens, support preference, and more concern detail.
- “Not sure” and “prefer not to say” are valid answers for non-critical items.
- The user can skip and return; completion is encouraged before the first weekly review so the reliable-improvement baseline is not lost.

#### Question-budget rules

| Moment | Budget | Rule |
| --- | --- | --- |
| Before first map | 5–6 core inputs | Only safety, concern, impact, track, and time; no sensitive detail |
| Optional calibration | Full PHQ-9/GAD-7 + preferences | Explain the benefit; allow skip/resume; mark baseline date |
| Daily check-in | 1 mood tap + optional fields | Do not require sleep/energy/trigger/win every day |
| Weekly review | Short pulse; full instruments at baseline and week four | Clinical advisor approves any reduction from the PRD’s weekly schedule |
| Any question | Must change the next screen, mission, or safety path | If it does not, cut it or defer it |

#### Guardrails

- The safety check, age gate, and item 9 routing are never removed or buried.
- Because full PHQ-9 is deferred, the upfront safety check must explicitly ask about self-harm/suicide and immediate safety, with clinically approved wording. It cannot rely on the deferred item 9 alone.
- Do not replace validated PHQ-9/GAD-7 scoring with a short form and call it equivalent. PHQ-2/GAD-2 triage is allowed only if the clinical advisor approves it and the reliable-improvement denominator remains valid.
- Skipped answers are recorded as unknown; never infer them.
- A provisional map is visibly editable and progressively replaced by the calibrated map.
- The 16 items stay clinically intact; only sequencing, grouping, and framing change.
- No diagnosis or clinical-result language in either stage.

#### Acceptance criteria

- Median time from intake start to provisional map is under 90 seconds on a mid-range Android device; p90 is under two minutes.
- The start flow has no more than six required inputs before the first map.
- Safety completion and red routing are 100% in tests; the upfront safety check asks directly about self-harm/suicide, and safety is never skipped to shorten the flow.
- Calibration is offered with a clear benefit, can be skipped/resumed, and records completion and baseline date.
- Drop-off, skip rate, time-to-map, answer consistency, and map-edit rate are instrumented in P0-11.
- The calibrated map replaces the provisional map without losing the user’s prior answers; the user can see what changed.
- Clinical advisor signs off the flow, wording, scoring, and any reduced weekly schedule.

**Required services:** intake draft/session API, partial-response storage, provisional/calibrated map versioning, screener module, and question-level analytics. No new AI dependency.

**Dependencies:** P0-02 consent/auth, P0-09 content/clinical review, P0-11 analytics, product design, clinical advisor.  
**Estimate:** 2–3 engineer-weeks plus design and clinical review; the content library can continue in parallel.

## 7. Test and verification strategy

### 7.1 Test layers

| Layer | What it proves | Minimum gates |
| --- | --- | --- |
| Unit/model tests | Intake scoring, risk bands, path rules, encryption format, flag evaluation | Every PR; coverage for critical logic |
| Widget tests | Onboarding, intake, daily loop, journal, companion, crisis, lock, accessibility | Every PR; 200% text/320px |
| Database tests | Migrations, constraints, RLS, security-definer functions, audit triggers | Every PR; pgTAP matrix |
| Integration tests | Flutter ↔ Supabase ↔ functions; sync; deletion/export; callback | Staging; every release candidate |
| Contract tests | Client/server payloads, content schema, event schema | Every PR |
| AI evaluation | 150 adversarial prompts; prohibited outputs; mission grounding; two-signal risk | Pre-launch; monthly and every model/prompt change |
| Security tests | Auth/session, RLS bypass, secret scan, dependency scan, XSS/CSRF, rate limits, pen test | Pre-launch; criticals closed |
| Performance/load | Cold start, 3G, 2GB device, 25k/2k backend, AI p95 | Pre-launch |
| Accessibility/device | TalkBack/VoiceOver, 200% text, 320px, reduced motion, quick exit, notifications | Pre-launch on physical devices |
| Clinical/UAT | Scripts, content, queue, callback, intake burden, red/amber drills | G1/G2; clinical sign-off |
| Disaster recovery | Backup restore, key rotation, vendor outage, queue outage | Pre-launch drill |

### 7.2 CI/CD requirements

Every pull request must run:

- `dart format --output=none --set-exit-if-changed`
- `flutter analyze`
- `flutter test`
- SQL formatting/lint and pgTAP/RLS tests
- secret scan and dependency vulnerability scan
- admin typecheck/lint/tests
- migration validation on a disposable database

Release candidates must additionally run:

- release web build (preview only)
- Android/iOS signed builds
- integration/E2E against staging
- accessibility/device smoke tests
- adversarial suite
- change review and rollback plan

### 7.3 Test data and environments

- Development: synthetic data only.
- Staging: synthetic data only; production-like flags and content.
- Production: no test accounts with real data; controlled test mode for callback with clear labels.
- Never copy production journals or AI conversations into staging.

### 7.4 Definition of done per feature (PRD §15.3)

A feature is not “done” because it works locally. Every feature must have:

- Acceptance criteria demonstrated and recorded.
- Unit and integration tests, with critical flows covered end to end.
- Accessibility check (screen reader, 200% text, 320px, reduced motion where relevant).
- Analytics events documented and firing, with no free text or personal data.
- Privacy review confirming no personal data in logs or error reports.
- Safety review for any AI, crisis, user-generated, or clinical-adjacent surface.
- Feature flag documented, with a safe default and rollback.
- Release note and owner sign-off.

## 8. Release gates

These map to PRD §20. The timelines are targets, not claims.

| Gate | Evidence required | Owner |
| --- | --- | --- |
| G0 Readiness | Signed owner decisions; clinical advisor contracted; DPIA started; P0 specs approved; architecture/region approved; staffing plan | Product + Clinical + Legal |
| G1 Build | All P0 requirements implemented; RLS/security tests; encryption review; 150-prompt suite; red/amber drills; content sign-off; admin audit; backup restore; no critical vulnerabilities | Engineering + Clinical + Security |
| G2 Closed beta | 100 beta users; intake completion ≥70% and median time-to-map <90s; D7 ≥30% (product goal ≥35%); D1/D30 reported; mission completion ≥50%; zero unresolved red incidents; safety SLA measured; crash-free ≥99.5%; device/accessibility QA | Product + Safety Ops |
| G3 Public launch | Activation ≥55%; D30 ≥20%; reliable/perceived improvement reported; safety SLA ≥95% (100% in-coverage target); DPIA signed; pen test criticals closed; on-call rota live; store disclosures approved | Product + Legal + Clinical |

**No-go conditions:** unresolved red incident, missing clinical advisor, no staffed safety rota, no DPIA, unresolved critical security finding, plaintext journals, unapproved content in production, or a claim of emergency dispatch.

## 9. Operating model

- **Safety operations:** trained reviewers, documented rota, paging, backup reviewer, clinical on-call, weekly red/amber review, monthly aggregate report.
- **Clinical governance:** clinical advisor reviews intake wording, screeners, risk scripts, content, AI incidents, and marketing claims.
- **Engineering on-call:** database/AI/vendor outages, security alerts, flag changes, rollback.
- **Privacy:** DPIA owner, data map, subprocessor list, deletion/export SLAs, breach response.
- **Content:** editorial calendar, review board, versioning, retirement, quarterly crisis-directory verification.
- **Incident response:** severity levels, roles, communication templates, post-incident review, regulatory notification assessment.

## 10. Risks and assumptions

| Risk | Impact | Mitigation |
| --- | --- | --- |
| No clinical advisor or safety staff | Cannot launch | Contract before G0; no production data until signed |
| Journal key loss or crypto bug | Data loss/privacy breach | Threat model, KMS, rotation tests, recovery design, security review |
| RLS mistake | Cross-user data exposure | Deny-by-default, pgTAP matrix, independent review, pen test |
| AI harmful output or missed risk | Serious harm | Safety gateway, two-signal red rules, adversarial suite, human review, kill switch |
| Callback SLA not met | Serious harm/trust loss | Staffed rota, paging, backup reviewer, drills, transparent coverage |
| Content not approved | G1 blocked | Commission early; CMS gate; no unapproved content |
| Data residency/DPIA unresolved | Legal block | Decide region early; legal review; no prod data until approved |
| Scope creep | Delay | P0-A/P0-B/P1 split; owner decisions; change control |
| Flutter maintainer unavailable | Architecture risk | Retain/hire; revisit decision at G1 |
| Vendor outage | AI/callback unavailable | Static crisis and local loop independent; fallback; status page |

**Assumptions:** two Flutter engineers, one full-stack TypeScript engineer, 0.5 designer, content lead, clinical advisor 10 days/month, legal/privacy support, and 3 FTE safety operations at launch for 08:00–22:00 WAT coverage. If staffing is lower, the schedule extends; if higher, some work can parallelize but clinical/legal gates do not compress.

## 11. P0 requirement coverage map

| PRD P0 cluster | Workstream(s) | Current local status | Production status |
| --- | --- | --- | --- |
| FR-01–05 identity/consent/session | P0-02, P0-03 | Pseudonym/consent/PIN local | Blocked on auth, server consent, secure storage |
| FR-10–14 intake/map/track | Existing client, P0-01, 6.7 | Implemented locally; 9 steps + 16 screener items | Partial: no server persistence/clinical sign-off; question burden needs redesign |
| FR-20–24 path | Existing client, P0-09 | Implemented locally | Partial: content/audio/adaptation/CMS |
| FR-30–33 check-in/journal | Existing client, P0-04 | Implemented locally | Partial: sync, encryption, secure deletion |
| FR-40–45 AI companion | P0-05, P0-06 | Rule-based local | Blocked on orchestration/safety |
| FR-50–53 content | P0-09, P0-08 | 28 hardcoded text missions | Blocked on clinical library/audio/CMS |
| FR-60–66 safety | P0-06, P0-07 | Static crisis/local routing | Blocked on queue/rota/clinical review |
| FR-70–75 privacy | P0-04, P0-03 | Local controls | Partial/blocked: encryption, deletion, DPIA |
| FR-80–82 notifications | 6.2, P0-10 | In-app only | Blocked: OS notifications/server delivery |
| FR-100–103 admin/flags | P0-08, P0-10 | None | Blocked |
| FR-110–112 analytics/safety metrics | P0-11 | Local event list | Blocked on pipeline/dashboards |
| P1 (PDF, Pidgin, payments, etc.) | 6.5 | Mostly absent | Deferred unless owner makes launch-critical |
| PRD Phase 2 P0: HeartSpace circles, verified guide marketplace | Separate programme | None | Not in MVP; see `PRD_TRACEABILITY.md` |

### 11.1 PRD post-MVP scope and launch checklist

The MVP plan deliberately stops at the PRD’s MVP boundary. The following are tracked, not silently dropped:

- **PRD Phase 2 P0 (months 4–9):** HeartSpace circles and the verified guide marketplace. These require moderator training, community guidelines, verification/background checks, booking/payments, clinical supervision, complaints/removal, and separate legal/insurance review. They are not part of this 16-week MVP.
- **PRD Phase 2 P1:** cohort programmes, B2B/EAP dashboards, Yoruba, offline packs, WhatsApp check-ins, referral/rewards, and a lightweight guide console.
- **PRD Phase 3:** clinical/telehealth partnerships, voice AI, family/support partner, USSD/SMS, Hausa/Igbo, outcomes registry, and diaspora.
- **PRD Phase 4:** regional expansion, multi-country compliance/payments, guide training academy, and licensing.
- **Non-engineering launch checklist:** clinical sign-off, DPIA/NDPA, vendor DPAs, app-store disclosures, crisis directory for Lagos/Abuja/Ibadan/Port Harcourt, support macros/WhatsApp line, status page, campus ambassadors, clinical/NGO partners, landing page/waitlist, 20 launch content pieces, and referral mechanic. Owners must be assigned outside engineering; these are not delivered by a green build.

**PRD conflicts resolved in the working baseline:** 100% vs ≥95% red-risk SLA; Pidgin at launch vs P1; one safety FTE vs 98 coverage hours/week; 60% unlock vs current 5/7; seven-day weekly composition; payments P1 vs the MVP delivery plan; guide/circle P0 language before PRD Phase 2; and five-minute intake vs 90-second first value/question burden (D-18). The full register and chosen defaults are in `PRD_TRACEABILITY.md` and `RESOLVED_BASELINE.md`.

## 12. What not to do

- Do not migrate the client to React Native as a side effect of backend work.
- Do not connect the demo to a production database with real user data before the DPIA, RLS, encryption, and clinical/safety gates.
- Do not expose a service-role key or AI vendor key in the Flutter client, GitHub Actions, or a web build.
- Do not treat the static crisis screen, “Talk to a human” button, or local keyword risk scan as a staffed service.
- Do not present local event records as production analytics or clinical evidence.
- Do not publish unapproved content or claim clinical validation.
- Do not use the local demo as a substitute for beta/UAT evidence.

## 13. Approval and next step

The working resolutions are consolidated in `RESOLVED_BASELINE.md`, but implementation is blocked until the decisions in `OWNER_DECISIONS.md` are signed. The recommended first sequence is:

1. Sign the architecture and backend/data-residency decisions.
2. Appoint the clinical advisor and start the DPIA.
3. Sign safety coverage and staffing.
4. Sign the encryption and AI-vendor posture.
5. Create the staging/production plan and begin P0-01.

No application code has been changed by this plan. The current demo remains safe only for private review, not production or clinical use.

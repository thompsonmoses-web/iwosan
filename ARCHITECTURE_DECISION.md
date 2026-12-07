# Architecture decision: retain Flutter and build a server-side safety platform

**Decision ID:** ADR-001  
**Status:** Proposed — owner approval required  
**Date:** 3 December 2026  
**Decision owner:** Product owner, with Engineering, Clinical, and Legal/Privacy  
**Related documents:** `PHASE_2_ENGINEERING_PLAN.md`, `P0_IMPLEMENTATION_ROADMAP.md`, `OWNER_DECISIONS.md`, `PRD_COVERAGE.md`  
**PRD reference:** §13.1 recommends React Native with Expo and TypeScript; this ADR compares that recommendation with the working Flutter client.

## 1. Decision

**Retain the Flutter client for the Android and iOS MVP.** Do not perform a React Native/Expo migration before the P0 production work.

Add a production backend and operations layer around the existing client:

- **Backend:** Supabase Postgres, Auth, Storage, and Edge Functions, with row-level security and reviewed migrations.
- **Admin and safety console:** a separate Next.js/TypeScript web application.
- **AI orchestration:** a server-side TypeScript service behind the safety gateway. Supabase Edge Functions are the starting point; split to a containerized service only if latency, streaming, or load requires it.
- **Analytics:** a first-party, privacy-minimising event pipeline in Postgres. A self-hosted PostHog deployment is optional later.
- **Web build:** keep the Flutter web build as an owner-review and low-cost preview surface. It is not the production clinical client.
- **iOS:** scaffold the iOS target and build it on macOS CI. The current Windows working tree has no `ios/` directory; that is a platform gap for either Flutter or React Native.

This is a hybrid architecture: **Flutter where the tested client already is; TypeScript where the backend, admin console, and AI orchestration belong.**

This decision is conditional on the owner providing a Flutter maintainer through the G1 gate, macOS capacity for iOS builds, and approval of the backend/data-residency decision. If those conditions cannot be met, revisit the client decision at the gate described in §8.

## 2. Context

### 2.1 What exists

The working tree is a substantial Flutter application, not a small prototype:

- 64 Dart files, approximately 22,000 lines of Dart, 26 screen files, 16 widget files.
- A complete local loop: anonymous onboarding, age gate, pseudonym, consent, nine-step intake, Wellness Map, four-week path, daily check-in, weekly review, journal, bounded companion, crisis surface, PIN lock, quick exit, and privacy controls.
- 51 passing tests and a 200% text/320px accessibility pass.
- A native Flutter vector-art system with no downloaded illustrations or paid generation.
- Local persistence through `shared_preferences`.
- A local rule-based companion; there is no model call.
- Static crisis resources and emergency-contact call/SMS actions.

The client is real. It is also local-first: nothing is sent to a server, and production safety operations do not exist.

### 2.2 What does not exist

- No `supabase/` directory and no SQL migrations.
- `SupabaseBootstrap` and `SupabaseRepository` exist, but the bootstrap is never called and the repository is never assigned to `AppState`. The analyzer reports the unused import, unused `_remote` field, and unused `_localRevision` field.
- No database schema, row-level security policies, or RLS tests.
- No journal encryption or secure local database. Journal text is stored in `shared_preferences` and, in the unwired repository, mapped to a plaintext `body` column.
- No AI orchestration, model vendor, adversarial suite, risk queue, ticket, human callback, or staffed safety rota.
- No admin console, CMS, feature flags, first-party analytics pipeline, or safety dashboard.
- No iOS platform folder. Android, web, and Windows targets are present.
- The Android release manifest has the `INTERNET` permission only in the debug and profile manifests, not in `android/app/src/main/AndroidManifest.xml`.
- CI builds and deploys but does not run `flutter test` or `flutter analyze`.

### 2.3 Why the stack decision is not the main blocker

The PRD’s largest P0 risks are operational and backend-related:

- field-level journal encryption and key management;
- database isolation and audited admin access;
- AI safety, classifier coverage, and adversarial evaluation;
- a human review queue with a 15-minute acknowledgement target;
- clinically approved content and a staffed escalation model;
- DPIA, NDPA review, data residency, and incident response.

Changing the client framework would not close any of those gaps. It would add a parallel rewrite and a new safety-regression surface before the existing client has a backend.

### 2.4 Constraints and assumptions

- The current environment is Windows. iOS builds require macOS/Xcode regardless of whether the client is Flutter or React Native.
- The current maintainer has demonstrated Flutter capability. Hiring capacity for Flutter is a real risk and is addressed in §8.
- The owner wants a production-quality MVP, not a framework experiment.
- The PRD recommends React Native/Expo; it does not prove that a migration is cheaper or safer for this codebase.
- Supabase’s Dart SDK supports anonymous auth, PostgREST, Storage, Edge Functions, and Realtime. The backend choice does not require a JavaScript client.
- The admin console can be TypeScript even if the mobile client remains Flutter.

## 3. Evaluation method

The comparison uses weighted criteria specific to this project. Scores are engineering judgment, not benchmark results. **5 is best.**

| Criterion | Weight | Flutter (retain) | React Native/Expo (rewrite) | Notes |
| --- | ---: | ---: | ---: | --- |
| P0 speed and reuse of the tested client | 30% | 5 | 1 | A rewrite must recreate 26 screens, 16 widgets, the safety pauses, and 51 tests. |
| Continuity of safety and accessibility behaviour | 15% | 5 | 2 | Current crisis routing, boundaries, 200% text, and 320px behaviour are already tested. |
| Security and privacy capability | 15% | 4 | 4 | Both can use platform keystores, crypto libraries, and secure storage. Security is mostly backend and operations. |
| Backend and Supabase integration | 10% | 4 | 5 | Supabase JS is first-class; the Dart SDK is sufficient for the P0 client. Admin stays TypeScript either way. |
| Android/iOS, offline, notifications | 10% | 4 | 4 | Both need new secure storage, sync, push, and iOS build work. |
| Team, hiring, maintainability | 10% | 4 | 3 | Current capability is Flutter; the JS talent pool is larger. This is the strongest argument for a future revisit. |
| Cost, performance, bundle size | 5% | 4 | 3 | A rewrite adds 12–18 engineer-weeks before parity; runtime performance is adequate in both. |
| Admin, web, ecosystem | 5% | 3 | 4 | Admin is a separate Next.js app; the Flutter web build is a preview, not the production client. |
| **Weighted total** | **100%** | **4.40** | **2.75** | A large gap driven mainly by reuse and safety-regression risk. |

### 3.1 What the scores mean

A 2.75 for React Native is not a claim that React Native is a bad framework. It is a claim that **a rewrite of this particular application, at this particular point, is a poor use of the remaining runway**. If the project were starting from zero with a TypeScript-only team, the result could reverse.

## 4. Comparison

### 4.1 Android and iOS

- Flutter supports both platforms from one codebase. The current tree has Android, web, and Windows targets, but no `ios/` directory. iOS must be scaffolded, signed, and tested on macOS.
- React Native/Expo also supports both, and also requires macOS/Xcode for a real iOS build and App Store submission.
- Expo Go is useful for prototyping but is not sufficient for this app’s secure storage, push notifications, background work, and native release configuration. A development build or prebuild is required.
- **No migration advantage on iOS.** The missing iOS target is a platform task, not a Flutter limitation.

### 4.2 Cost and schedule

A parity rewrite would include:

| Migration work | Planning range |
| --- | ---: |
| Rebuild navigation, screens, and responsive layouts | 4–6 engineer-weeks |
| Recreate design system, native vector art, and accessibility behaviour | 2–3 engineer-weeks |
| Recreate state, local persistence, intake/path/journal logic | 2–3 engineer-weeks |
| Rewrite tests and re-run accessibility/device QA | 2–3 engineer-weeks |
| Secure storage, push, release signing, iOS/Android platform work | 1–2 engineer-weeks |
| Stabilisation after parity | 2–4 engineer-weeks |
| **Total before production hardening** | **12–18 engineer-weeks** |

With two client engineers this is roughly six to nine calendar weeks before parity, excluding the backend, AI, safety, and content work that is common to both options. That delay is not offset by any P0 capability that React Native uniquely provides.

The current client already has the hard-to-recreate parts: the safety pauses, the non-clinical copy, the responsive accessibility work, and the reviewable visual system.

### 4.3 Backend integration

- Supabase’s Dart SDK covers anonymous auth, PostgREST queries, Storage, Edge Functions, and Realtime. The repository layer already sketches profile, intake, check-in, mission, review, and journal mapping.
- The repository is currently unwired and untested. That is a backend integration task in either framework.
- The admin console, CMS, feature flags, risk queue, and analytics dashboards should be TypeScript/Next.js regardless of the mobile framework.
- A shared API contract and generated types can keep the Flutter client and TypeScript services aligned without sharing a language.

### 4.4 Security and privacy

- Both frameworks can use iOS Keychain, Android Keystore, encrypted local databases, TLS, and audited backend calls.
- Flutter has `flutter_secure_storage`, `local_auth`, Drift/SQLCipher, and cryptography packages. React Native has Expo SecureStore, LocalAuthentication, SQLCipher options, and crypto libraries.
- The security-critical work is not the UI framework: RLS, key management, deletion, audit, secrets, least privilege, rate limits, and staffed response.
- A migration adds a new client codebase to security-review before the existing one has been reviewed. That increases risk.

### 4.5 Accessibility

- The current app has explicit 200% text tests at 320px and 1440px, screen-reader labels, reduced-motion handling, and responsive fixes.
- Flutter has a semantics tree and platform accessibility bridges. React Native also supports accessibility, but the existing tested behaviour would have to be recreated.
- This is a real P0 requirement (WCAG 2.1 AA, screen-reader support, 200% text). Preserving the tested client is safer than rewriting it during the same phase that adds the backend and safety queue.

### 4.6 Offline behaviour

- The current app is fully local: check-ins, missions, journal, reviews, and settings work without a network.
- Both frameworks need the same next step: replace plaintext preferences with an encrypted local database, add a sync queue, handle conflicts, and test offline-to-online transitions.
- React Native has no decisive advantage here. Flutter has mature SQLite/SQLCipher options, and the existing state layer is already designed around local data.

### 4.7 Scalability

- At the PRD target of 25,000 registered users and 2,000 concurrent sessions, the mobile client framework is not the bottleneck. The database, connection pooling, AI rate limits, queue processing, and notification delivery are.
- The Flutter web build is not intended to serve as the production clinical app. Neither is React Native Web a free production web strategy for a safety-critical product.
- Supabase/Postgres can meet the target with appropriate pooling, indexes, backups, and load testing. Those are P0-01 tasks.

### 4.8 Release, OTA, and safety

- Expo EAS Update is a genuine advantage for rapid JavaScript-only fixes. Flutter generally ships through the stores; Shorebird or similar can provide over-the-air Dart updates but adds a vendor and review process.
- For a mental-health safety product, **server-enforced feature flags and kill switches are more important than OTA**. Dangerous AI or callback behaviour must be disableable without relying on a client binary update.
- App-store review is also a safety control. A rewrite does not remove the need for reviewed releases, clinical sign-off, or rollback procedures.

### 4.9 Team and hiring

- The current evidence shows Flutter delivery capability. A migration would discard that advantage at the moment the team needs to ship backend and safety work.
- The JavaScript/TypeScript talent pool is larger, and the admin console will use TypeScript. If the owner cannot retain a Flutter engineer, that changes the decision.
- The recommended hybrid keeps TypeScript work available for backend/full-stack hires without forcing a client rewrite.

### 4.10 Lock-in and exit

- Supabase is open source and self-hostable. The client should stay behind repository interfaces so a backend change is possible.
- Flutter is open source and does not lock the product to a proprietary runtime.
- A React Native rewrite would not reduce vendor lock-in; it would add a second ecosystem and a new set of dependencies.

## 5. Target architecture

```mermaid
flowchart TB
  subgraph Client["Flutter client (Android/iOS; web preview only)"]
    UI[Onboarding, intake, daily loop, journal, companion]
    Local[Encrypted local store + sync queue]
    RiskUI[Static crisis surface + consent controls]
  end

  subgraph Supabase["Supabase project (approved region)"]
    Auth[Auth: anonymous + optional verified contact]
    API[PostgREST / RLS]
    DB[(Postgres: private, safety, content, audit)]
    Storage[Storage: audio, exports]
    Fn[Edge Functions: deletion, export, callbacks, flags]
  end

  subgraph AI["AI orchestration (TypeScript)"]
    Gateway[Safety gateway: rules, classifier, output checks]
    LLM[Managed LLM API: zero-retention DPA]
    Eval[Prompt/version registry + evaluation]
  end

  subgraph Admin["Next.js admin and safety console"]
    Queue[Risk queue, SLA, assignment]
    CMS[Content review and publishing]
    Flags[Feature flags and kill switches]
    Analytics[Safety and product dashboards]
  end

  subgraph Ops["Human operations"]
    OnCall[Safety reviewers + clinical on-call]
    Callback[Telephony/WhatsApp callback]
    Review[Weekly clinical review]
  end

  UI --> Local
  UI --> API
  Local --> API
  API --> DB
  API --> Storage
  UI --> Fn
  Fn --> DB
  UI --> Gateway
  Gateway --> LLM
  Gateway --> DB
  Gateway --> Queue
  Queue --> OnCall
  OnCall --> Callback
  Admin --> API
  Admin --> Queue
  Admin --> CMS
  Admin --> Flags
  Admin --> Analytics
  CMS --> Storage
  Flags --> Client
```

### 5.1 Responsibilities

| Layer | Responsibility | Must not do |
| --- | --- | --- |
| Flutter client | Private UX, offline loop, local encryption, consent capture, risk presentation, sync queue | Hold service-role keys, call the LLM vendor directly, claim emergency dispatch |
| Supabase Postgres | Durable private data, content, risk events, audit, flags, analytics | Serve as an unmonitored demo database |
| Edge Functions | Small server-side operations: deletion, export, callback intake, flag evaluation, signed URLs | Become an unbounded AI proxy without rate limits |
| AI orchestrator | Prompt assembly, retrieval, safety checks, vendor calls, output validation, audit | Trust client-provided system prompts or return unvalidated model text |
| Next.js admin | RBAC console for queue, content, flags, analytics | Display journal/AI bodies to general admins |
| Safety operations | Human acknowledgement, callback, outcome, escalation | Promise police/ambulance dispatch that the product does not control |

### 5.2 Trust boundaries

1. **Device boundary:** local data and keys. A lost or rooted device is a risk; use OS keystore and an encrypted local database.
2. **Supabase boundary:** authenticated clients can only reach their rows through RLS. Service-role access is server-only.
3. **AI vendor boundary:** message content leaves the product only when the user uses the companion and consents to AI processing. The vendor must have a zero-retention/data-processing agreement.
4. **Admin boundary:** staff access is role-scoped, MFA-protected, and audited. General admins cannot open journals or raw conversations.
5. **Safety-operations boundary:** reviewers see the minimum risk summary needed to act. They do not browse wellness data.
6. **Analytics boundary:** only pseudonymous identifiers and enums; no journal text, chat text, names, phone numbers, or free-text risk notes.

## 6. What would change if React Native were chosen

If the owner overrides this recommendation, the migration must not be a side project during P0. A safe sequence would be:

1. Freeze the Flutter safety behaviour and tests as the parity specification.
2. Rebuild the client in TypeScript/Expo with the same screens, states, accessibility tests, and risk pauses.
3. Re-run the full 51-test-equivalent suite plus device accessibility tests.
4. Only then add the backend, AI, safety queue, and content.
5. Keep the Flutter build available until parity is signed off.

That sequence adds 12–18 engineer-weeks and creates a second client to secure. It does not remove the need for the Supabase schema, RLS, encryption, AI safety, human operations, or clinical content.

## 7. Consequences

### Positive

- Reuses the tested client and visual system.
- Keeps the P0 critical path on backend, safety, and operations.
- Uses TypeScript where the admin and AI services need it.
- Avoids a second client security review before the first production release.
- Preserves the local-first offline loop and accessibility work.

### Negative / accepted costs

- The team must retain Flutter capability and add macOS CI for iOS.
- Flutter web remains a preview, not the production clinical surface.
- Some product engineers may need to work across Dart and TypeScript.
- The client must add secure storage, SQLCipher, push, and sync dependencies that it does not have today.

### Required follow-through

- Add an iOS target and a macOS build/signing job.
- Add release `INTERNET` permission and Android backup restrictions.
- Replace `shared_preferences` for sensitive data with an encrypted local store and OS secure storage.
- Wire the Supabase repository through an explicit sync layer; remove the dead bootstrap/repository warnings.
- Add CI gates for format, analyze, tests, SQL lint/RLS tests, and secret scanning.
- Keep the client behind repository interfaces so a future backend change remains possible.

## 8. When to revisit this decision

Revisit at the G1 gate, or earlier if one of these triggers occurs:

1. **No Flutter maintainer can be retained for eight weeks.** A team that cannot safely maintain the client should not keep it.
2. **A required native capability is unavailable or unmaintainable in Flutter** after a documented spike. Examples: a specific telehealth SDK, background audio behaviour, or device-management requirement.
3. **The accessibility or performance bar cannot be met** after a measured investigation.
4. **The owner makes Expo OTA a hard launch requirement** and accepts the associated review/security trade-offs.
5. **A costed migration is under four engineer-weeks** because the team already has a complete React Native implementation or a contractual constraint.

The decision should be reviewed again after the first production release, when actual maintenance cost and hiring data exist.

## 9. Approval

| Field | Value |
| --- | --- |
| Decision | Retain Flutter; build Supabase backend, Next.js admin, TypeScript AI orchestration |
| Owner | ____________________ |
| Engineering lead | ____________________ |
| Clinical advisor | ____________________ |
| Legal/privacy | ____________________ |
| Date | ____________________ |
| Conditions | Flutter maintainer, macOS iOS capacity, data-residency approval, security review |

**Approval means:** the team may start the backend and safety work described in `PHASE_2_ENGINEERING_PLAN.md`. It does **not** mean the app is production-ready, clinically validated, or safe to launch. Those claims require the gates and evidence in `P0_IMPLEMENTATION_ROADMAP.md`.

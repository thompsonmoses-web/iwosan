# PRD coverage — Ìwòsàn v1.0

This document maps the approved `Iwosan_PRD_v1.0.docx` (13 November 2026)
against the current Flutter build. It is deliberately explicit about what is
working locally, what is only partially represented, and what needs a backend,
credentials, content production or clinical/legal sign-off.

The current build is a **local-first demo**. It is not a clinical product, not a
crisis service and not production infrastructure.

Phase 2 planning is documented in
[`ARCHITECTURE_DECISION.md`](ARCHITECTURE_DECISION.md),
[`PHASE_2_ENGINEERING_PLAN.md`](PHASE_2_ENGINEERING_PLAN.md),
[`P0_IMPLEMENTATION_ROADMAP.md`](P0_IMPLEMENTATION_ROADMAP.md),
[`PRD_TRACEABILITY.md`](PRD_TRACEABILITY.md), and
[`OWNER_DECISIONS.md`](OWNER_DECISIONS.md). No implementation is approved yet.

The visual layer is now **native Flutter vector artwork**: botanical scenes and
ambient fronds are drawn locally with `CustomPainter`. It uses no Runway credits,
no paid image generation, no downloaded illustrations and no new looping
animations. This keeps the pass zero-cost and inside the PRD's low-bandwidth
principle; the detail is recorded under "Native visual system" below.

## Status key

| Status | Meaning |
| --- | --- |
| ✅ Done | Implemented and covered by the current app/tests. |
| ◐ Partial | The user-facing behaviour or local model exists, but a production dependency, content set, or acceptance criterion is still missing. |
| ⛔ Blocked | Needs an external service, credential, clinical/legal approval, or operational team. |
| ○ Not in this build | Planned or post-MVP; no implementation yet. |

## Functional requirements

### 8.1 Account, identity and consent

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-01 | ◐ | Anonymous local account with pseudonym, no real name, no public profile. | Phone/email account creation and verification need Supabase Auth (or another auth service). |
| FR-02 | ✅ | 18+ gate with a supportive under-18 block and child-specific resources. | Production legal review of copy. |
| FR-03 | ✅ | Layered terms, privacy, wellness and optional research consent; version and timestamp stored; withdrawable in You. | Production policy documents and server-side append-only consent records. |
| FR-04 | ◐ | App is pseudonymous by default and never asks for a real name. | Guide/circle surfaces do not exist yet, so cross-user identity hiding cannot be exercised. |
| FR-05 | ✅ | Four-digit PIN, salted SHA-256 digest on-device, 1–30 minute auto-lock, full-screen lock above pushed routes, manual “Lock now”. | Biometric unlock and production secure storage. |
| FR-06 | ⛔ | — | Social/Google sign-in requires an auth provider and privacy review. |

### 8.2 Intake and Personal Wellness Map

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-10 | ◐ | Nine-step conversational intake containing 16 PHQ-9/GAD-7 items, covering life stage, concern, duration, impact, goals, language, faith lens, time, support preference and safety. Saves a draft and resumes. | The flow takes about five minutes, conflicts with the PRD’s 90-second first-value flow, and risks question fatigue. Implement D-18: 90-second start + optional calibration; measure time-to-map and answer quality. |
| FR-11 | ✅ | Adapted PHQ-9 and GAD-7 wording; scores stored; item 9 routes to crisis. | Clinical advisor sign-off on final wording. |
| FR-12 | ✅ | Personal Wellness Map with drivers, strengths, two to three editable goals and a risk band, generated locally. | Production generation service if the map becomes model-assisted. |
| FR-13 | ✅ | Student/Professional/Parent recommendation; user can switch track after the map; switch is logged locally. | Server-side audit of track changes. |
| FR-14 | ✅ | Plain-language “what this means / does not mean” copy; no diagnostic labels. | Clinical/legal review. |
| FR-15 | ◐ | JSON export of the map and local data. | PDF generation and sharing. |
| FR-16 | ○ | — | Retake after 30 days with versioned intake history. |

### 8.3 Personalised path engine

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-20 | ✅ | Four-week, 28-mission rules-based path generated immediately after intake. | Clinical review of the template. |
| FR-21 | ◐ | Missions are tagged by week, concern, track, kind and duration; text works offline. | Audio for every mission, a 40–60 item vetted library, language/faith/severity filtering, clinical versioning. |
| FR-22 | ◐ | Seven daily steps per week; weeks 1/4 include a social option and weeks 2/3 a human option, but not both every week. Weekly overview is visible. | Define the exact seven-day composition (4–6 micro + reflection + social/peer + human), resolve whether both options are separate days, and obtain clinical review. |
| FR-23 | ◐ | Next week unlocks at five of seven completed steps (~71%), not the PRD’s 60%; skip, swap and undo are available; three low check-ins surface a nudge. | Choose the approved unlock rule (4/7 or 5/7), add simplify-after-two-skips, auto-escalate after three lows, and add pause/reschedule. |
| FR-24 | ◐ | Skip (“Not today”), swap and undo; no streak loss or guilt copy. | Explicit pause/reschedule controls and a user-visible paused state. |
| FR-25 | ✅ | “Why this?” dialog on each mission links back to the intake concern/goal. | — |
| FR-26 | ○ | — | Machine-learning next-best-mission recommendation and A/B test. Post-MVP (P2). |

### 8.4 Daily check-in and mood tracking

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-30 | ✅ | 60-second mood/sleep/energy/trigger/win check-in; stored locally and works offline. | Server sync on reconnect. |
| FR-31 | ✅ | 7-day picture and 7/30-day plain-language trend sheet; no diagnosis. | — |
| FR-32 | ✅ | Weekly PHQ-9/GAD-7 review in weeks 1, 2 and 4, with score trend and crisis routing. | Production reminder scheduling. |
| FR-33 | ◐ | Private journal with optional prompts, per-entry edit/delete and local-only storage. | Field-level encryption at rest and secure key management. |
| FR-34 | ✅ | Trigger tagging and pattern insight gated until seven check-ins. | — |
| FR-35 | ◐ | User-initiated JSON export. | PDF export and identity verification for export. |

### 8.5 AI companion

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-40 | ◐ | Bounded, rule-based companion with short replies, mission grounding and session-only memory. | Production LLM orchestration and latency testing (3s p50 / 6s p95 on 3G). |
| FR-41 | ◐ | Local hard boundaries: no diagnosis, medication, legal/financial advice, romance/sexual roleplay, or clinician impersonation. | 150-prompt adversarial suite and clinical sign-off. |
| FR-42 | ✅ | Suggestions are validated against real in-app missions and cite them. | — |
| FR-43 | ◐ | Keyword/self-report risk screening on every message; red risk pauses the companion and opens crisis. | Classifier, amber human queue and production incident creation. |
| FR-44 | ✅ | Conversation memory is session-only; user can clear it; nothing is saved. | — |
| FR-45 | ✅ | Refusal and redirect for the prohibited categories. | Adversarial validation. |
| FR-46 | ✅ | Suggested replies and a persistent “Talk to a human” route. | Live human/guide availability. |
| FR-47 | ◐ | Nigerian Pidgin is captured as a language preference. | Full Pidgin UI copy and native-speaker safety parity review. |

### 8.6 Content library

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-50 | ◐ | 28 locally written missions across three tracks and the current concern set. | 40–60 clinically reviewed, versioned items across eight concerns. |
| FR-51 | ◐ | Text missions up to a few minutes; offline. | Audio up to five minutes, downloadable audio, guided exercise and faith/reflection variants. |
| FR-52 | ◐ | Faith lens is captured at intake. | Actual content filtering by faith lens, traditional/secular/mix options and copy review. |
| FR-53 | ✅ | Crisis and referral resources are static, contextual and available offline. | Quarterly verification and state-by-state expansion. |
| FR-54 | ◐ | “Not today” skip and swap feedback. | Save/favourite controls and a recommendation feedback loop. |

### 8.7 Safety and crisis

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-60 | ✅ | Green/amber/red model in intake, check-in, weekly review and companion. | Clinical advisor documentation and review. |
| FR-61 | ◐ | Red flow pauses the companion, shows crisis resources, offers the saved emergency contact and blocks further chat. | Human-review ticket and 15-minute acknowledgement rota. |
| FR-62 | ◐ | Amber messaging and support guidance; 24-hour re-check is not automated. | Safety queue, ticket creation and scheduled re-check. |
| FR-63 | ◐ | A short static national/Lagos hotline list, available offline; no hospital directory and no state-by-state coverage. | Build and verify the directory for Lagos, Abuja, Ibadan and Port Harcourt, including hospitals/clinics; add quarterly review and versioning. |
| FR-64 | ✅ | Emergency contact add/edit/remove with consent, test mode, call and SMS actions; shown on crisis. | Server-side alert delivery and audit. |
| FR-65 | ◐ | Local event log records safety-relevant actions. | Immutable, access-controlled incident store with reviewer and outcome. |
| FR-66 | ⛔ | — | Clinical advisor weekly red-incident review. |
| FR-67 | ⛔ | — | Telehealth/clinic partner and warm handoff. |

### 8.8 Privacy and data controls

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-70 | ✅ | One-tap quick exit with configurable destination (weather, blank, close); clears routes above the app shell. | Device-level verification on Android/iOS. |
| FR-71 | ◐ | Immediate local delete of profile, intake, check-ins, missions, reviews, journal, settings and events. | Server deletion within 30 days, confirmation and account-level deletion. |
| FR-72 | ✅ | Analytics, research and guide-sharing controls default off and are editable. | Server-side enforcement and guide consent checks. |
| FR-73 | ⛔ | Local storage only. | Encryption in transit/at rest, field-level journal encryption and security review. |
| FR-74 | ✅ | No ad tracking and no third-party analytics SDK; events stay local and are opt-in. | Production audit. |
| FR-75 | ⛔ | — | Nigeria/approved-jurisdiction hosting and DPIA. |
| FR-76 | ✅ | No real name; pseudonym only. | Guide/circle identity separation when those surfaces exist. |

### 8.9 Notifications and engagement

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-80 | ◐ | User-controlled check-in, mission and weekly-review reminders; default off; quiet hours; in-app card only while the app is open. | Scheduled OS notifications and a two-per-day cap in the production mobile build. |
| FR-81 | ✅ | Quiet hours and pause-all are enforced locally. | Server-side delivery enforcement. |
| FR-82 | ✅ | Copy avoids streaks, guilt and fear-based nudges. | Formal copy checklist in the release process. |
| FR-83 | ⛔ | — | Opt-in WhatsApp/SMS fallback with a messaging provider. |

### 8.10 Payments and subscription

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-90 | ⛔ | — | Paystack/Flutterwave integration, entitlements and receipts. |
| FR-91 | ⛔ | — | Student verification and discounted tier. |
| FR-92 | ⛔ | — | Seven-day trial and cancellation. |
| FR-93 | ⛔ | — | Receipts and subscription management. |

### 8.11 Admin, content and operations

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-100 | ⛔ | — | Admin console, roles and audit log. |
| FR-101 | ⛔ | — | CMS with review/approval and clinical sign-off. |
| FR-102 | ⛔ | — | Risk queue with assignment and SLA timer. |
| FR-103 | ⛔ | — | Feature flags and kill switches. |
| FR-104 | ⛔ | — | Cohort analytics and funnel dashboard. |

### 8.12 Analytics and measurement

| ID | Status | What exists | Remaining work |
| --- | --- | --- | --- |
| FR-110 | ◐ | Local opt-in event log covers onboarding, intake, check-ins, missions, weekly reviews, journal saves and track changes. | Documented taxonomy with session/platform/app-version fields and production validation. |
| FR-111 | ✅ | Private 0–100 wellbeing trend combining PHQ-9, GAD-7 and recent mood; reliable-improvement threshold shown only in Your space. | Clinical validation of the threshold and production reporting. |
| FR-112 | ◐ | Local risk events can be inspected in the event log. | Weekly safety report, response-time and resolution metrics. |
| FR-113 | ⛔ | — | User-level A/B testing framework. |

## Non-functional requirements

| Area | Status | Current position |
| --- | --- | --- |
| Performance | ◐ | Flutter web build is local and responsive. The botanical artwork is painted locally, so it adds no image decode or network fetch. No measured cold-start, 3G mission-load, or 90-second onboarding→map→path baseline yet. |
| Offline | ◐ | Check-in, journal and text missions work locally. Audio and server sync do not exist yet. |
| Availability | ⛔ | Demo is static; 99.5% uptime needs production hosting and monitoring. |
| Scale | ⛔ | No load test or backend for 25k users / 2k concurrent sessions. |
| Security | ◐ | PIN is hashed; no secure storage, OWASP MASVS L1 review, pen test or secrets-management review yet. |
| Privacy | ◐ | Local-first and data-minimised; DPIA, NDPA review, retention schedule and approved data-residency decision are outstanding. |
| Accessibility | ◐ | 200% text at 320px and 1440px is covered for shell, settings, check-in, journal, companion, onboarding and map; screen-reader labels are tested. Decorative botanical scenes are excluded from semantics, and the one-shot reveal holds still when reduced motion is on. Full WCAG 2.1 AA evidence and audio for low literacy are still missing. |
| Localisation | ◐ | English UI; Pidgin preference captured; strings are not fully externalised. PRD NFR says Pidgin at launch, but FR-47 is P1; this conflict needs an owner decision (D-17). |
| Devices | ◐ | Android/web/Windows builds exist; there is no `ios/` folder and no 2GB Android device QA yet. Scaffold iOS, add macOS/TestFlight capacity, and run the 2GB Android/3G matrix. |
| Data cost | ◐ | Web bundle exists; no 30MB/2MB budget measurement on device. Native vector art adds no downloadable image assets or media payload. |
| Support | ◐ | In-app crisis/privacy help exists; WhatsApp support and the 24-hour response target are not live. The "Talk to a human" routes open the static support/emergency-contact surfaces; there is no staffed callback queue. |
| Auditability | ◐ | Local events are recorded; admin and safety actions need a server-side audit store. |

## Stage gates (PRD §20)

| Gate | Status | Current position |
| --- | --- | --- |
| G0 Readiness | ⛔ | The local design system and native visual layer are ready. Clinical advisor signature, DPIA start and formal P0 approval are still external. |
| G1 MVP build | ⛔ | The local client covers the main P0 user journeys. P0 admin/CMS/risk queue, the clinically reviewed 40–60 item content set and the adversarial suite are incomplete. |
| G2 Beta / G3 Public launch | ⛔ | Needs retained-user, mission-completion and safety data, plus production hosting, notifications and safety staffing. |
| G4 Phase 2 / G5 Phase 3 / G6 Phase 4 | ⛔ | Post-MVP scope; see the boundary table below. |

**PRD safety-metric conflict:** G6 says 100% of red-risk events reach a human within 15 minutes, while G3/§14.2 say ≥95%. The working baseline treats 100% as the in-coverage target and ≥95% as the measured launch floor; this is D-17.3 in `OWNER_DECISIONS.md` and `RESOLVED_BASELINE.md`.

## Out-of-scope and post-MVP boundary (PRD §7 and §9)

These capabilities are intentionally not represented as delivered. They are
listed here so the tracker does not silently omit them.

| Capability | PRD phase | Status |
| --- | --- | --- |
| HeartSpace peer circles | PRD Phase 2 (P0 within that phase) | ○ Not in this build; separate post-MVP programme. |
| Verified guide marketplace | PRD Phase 2 (P0 within that phase) | ○ Not in this build; separate post-MVP programme. |
| Cohort programmes | PRD Phase 2 (P1 within that phase) | ○ Not in this build. |
| B2B / EAP dashboard | PRD Phase 2–3 (P1) | ○ Not in this build. |
| Offline packs, USSD and WhatsApp fallback | PRD Phase 2–3 | ○ Not in this build; in-app reminders only. |
| Voice AI | PRD Phase 3 | ○ Not in this build. |
| Yoruba | PRD Phase 2 | ○ Not in this build; English UI with a Pidgin preference only. |
| Hausa and Igbo | PRD Phase 3 | ○ Not in this build; English UI with a Pidgin preference only. |
| Family or support partner | Phase 3 | ○ Not in this build. |
| Clinical integrations and telehealth | Phase 3 | ○ Not in this build. |
| Diaspora product and pan-African expansion | Phase 3–4 | ○ Not in this build. |
| MVP non-goals: live therapy, prescriptions, open social feed/DMs, guide payments, group cohorts, gamification, wearables, extra languages, USSD, employer dashboards, native desktop | §9 | ○ Deliberately excluded. |

## Architecture and delivery notes

- The repository is a **Flutter** client, while the PRD recommends React Native.
  This is an existing implementation choice, not a missing requirement.
- **Native visual system.** `lib/widgets/botanical_art.dart` draws four
  resolution-independent scenes (welcome doorway, journal book, path stones and
  companion conversation) with `CustomPainter`. `lib/widgets/warm_background.dart`
  adds static corner fronds and a light paper grain across the shell and
  onboarding. There are no image assets, downloads or paid Runway credits.
  One-shot reveals hold still under reduced motion, and no new infinite
  background animation was added. If a commissioned illustration set is chosen
  later, it can replace these scenes without changing the layout or data budget.
- The PRD's MVP "human callback (assisted)" capability is only a route into the
  static crisis/emergency-contact surfaces. A callback request, ticket, rota and
  15-minute acknowledgement need an operational team.
- Supabase scaffolding is present but inactive. Activation needs a project URL
  and anon key, plus schema/RLS work and migration review.
- The companion is intentionally local and rule-based until an AI orchestration
  service, classifier and human safety queue are available.
- In-app reminders are implemented. Scheduled OS notifications need the
  production mobile build and notification permissions.
- Admin, clinical operations, payments, CMS, telehealth and data-residency work
  are outside what can be completed in the local demo without services,
  credentials and clinical/legal sign-off.

## Immediate next steps

1. Provide Supabase URL + anon key, then activate auth, schema, RLS and sync.
2. Provide Cloudflare API token + account ID, then deploy the release build.
3. Commission clinical advisor review of intake wording, screeners, risk
   scripts, mission library and the 150-prompt adversarial suite.
4. Build the AI orchestration service and safety queue, then replace the local
   companion with the bounded model behind the existing risk gate.
5. Add field-level journal encryption, secure key management and the DPIA.
6. Add PDF export, intake retake/version history and the 40–60 item audio
   content library.
7. Add Paystack/Flutterwave, admin console, feature flags and cohort analytics.
8. Verify the panic exit and notifications on physical Android/iOS devices.
9. Add the assisted human-callback workflow (request/ticket, rota and 15-minute
   acknowledgement) and wire the existing "Talk to a human" routes into it.
10. Review the native visual pass in Edge. If the owner later commissions
    illustration or animation, keep it compressed and local, and preserve the
    current reduced-motion and offline behaviour. No paid generation is required
    for this build.

## Verification in this build

- `flutter analyze` reports no errors; only pre-existing Supabase/tool warnings
  and minor info-level deprecations. The native artwork introduced no new
  analyzer issues.
- `flutter test` passes 51 tests, including:
  - intake draft save/resume and draft-aware Path;
  - track confirmation after the Wellness Map;
  - PIN setup, full-app lock and unlock;
  - saved emergency contact on crisis;
  - opted-in reminder gating;
  - configured quick-exit destination;
  - 200% text at 320px for privacy/safety settings.
- `flutter build web --release` produces `build/web`.
- The art pass was rendered in Edge at 492px and 320px wide: welcome, home,
  journal empty state, Path with and without an intake, the locked companion and
  the compact journal art. The botanical scenes are painted from Flutter code,
  so the build still downloads no illustration files.

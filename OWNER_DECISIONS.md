# Owner decisions required before Phase 2 implementation

**Status:** Working baseline set — implementation is still blocked until the decisions marked **Blocking** are signed  
**Date:** 3 December 2026  
**Purpose:** give the owner a small, explicit set of choices so engineering, clinical, legal, and safety work can start without inventing policy  
**Related documents:** `ARCHITECTURE_DECISION.md`, `PHASE_2_ENGINEERING_PLAN.md`, `P0_IMPLEMENTATION_ROADMAP.md`, `PRD_COVERAGE.md`, `PRD_TRACEABILITY.md`, `RESOLVED_BASELINE.md`

## 1. How to use this document

The recommended resolution of every decision is consolidated in [`RESOLVED_BASELINE.md`](RESOLVED_BASELINE.md). That is a working baseline, not a signature.

Each decision below has options, a recommendation, and the work it blocks. The owner may accept the recommendation, choose another option, or defer — but **deferral means the blocked work does not start**. The default is not “proceed cautiously”; the default is “stop and escalate.”

This document does **not** approve production launch. It only authorises the Phase 2 work needed to reach the G1 evidence gate. Launch still requires the clinical, legal, security, safety-operations, and beta evidence in the roadmap.

### Approval summary

| ID | Decision | Recommendation | Blocking? |
| --- | --- | --- | --- |
| D-01 | Client architecture: Flutter or React Native | Retain Flutter | Yes |
| D-02 | Backend and data residency | Managed Supabase in a legal-approved region | Yes |
| D-03 | Account identity and FR-01 | Anonymous-first, optional verified contact | Yes |
| D-04 | Journal encryption model | Server-side KMS envelope encryption for P0 | Yes |
| D-05 | AI vendor, data terms, launch posture | Approved zero-retention vendor; AI off until G1 | Yes |
| D-06 | Safety operations staffing and coverage | 3 FTE for 08:00–22:00 WAT + clinical on-call | Yes |
| D-07 | Human callback channel and contact handling | Masked telephony with WhatsApp fallback | Before P0-07 |
| D-08 | Admin/CMS architecture | Separate Next.js console | Before P0-08 |
| D-09 | Analytics platform | First-party event pipeline | Before P0-11 |
| D-10 | Retention and deletion schedule | Recommended schedule with legal review | Before schema freeze |
| D-11 | Clinical and content governance | Contracted clinical/cultural/lived-experience review | Yes |
| D-12 | iOS and platform release path | macOS CI + TestFlight before public launch | Yes |
| D-13 | Payments at launch | Defer P1 payments | No |
| D-14 | Vendor and security budget | Approve named budget categories | Yes |
| D-15 | Emergency and clinical claims | No dispatch or clinical-service claims | Before public copy |
| D-16 | MVP vs PRD Phase 2 scope | MVP only; circles/guides are a separate post-MVP programme | Yes |
| D-17 | PRD conflict resolutions | Recommended package in §D-17 | Yes, before final acceptance criteria |
| D-18 | Intake burden and provisional map | 90-second start + optional full calibration | Yes, before intake UI freeze |
| D-19 | Video therapy clinical partner and licensure | Partner with an established Nigerian clinic; no open marketplace | Yes, before any therapy UI or pilot |
| D-20 | Video vendor, data region, and DPA | Compliant vendor, approved region, short-lived tokens, no recording by default | Yes, before any video integration |
| D-21 | Session records, retention, and access | Minimum necessary notes; role-based access; legal/clinical retention schedule | Yes, before session records exist |
| D-22 | Therapy pricing, payments, and cancellation | Defer payments; pilot free or partner-funded; publish clear rules | Before paid sessions |
| D-23 | In-session risk and emergency escalation | Written protocol, drills, staffed rota, local emergency numbers | Yes, before the first live session |
| D-24 | Guided circles model and moderation | Closed, scheduled, facilitated 8–12 adult circles; topic-locked, no DMs, no always-on chat | Yes, before any circle pilot |
| D-25 | Clinician scope, supervision and guidance | Licensed clinician facilitator; psychoeducational support and group Q&A, not diagnosis or emergency care | Yes, before any live circle or guidance answer |
| D-26 | Community safety operations and data protection | Staffed moderation, report/block, incident response, retention and DPIA | Yes, before any live group data |

---

## D-01 — Client architecture

**Decision:** retain Flutter for the Android/iOS client, or migrate to React Native/Expo/TypeScript before P0.

**Why now:** the backend, encryption, AI, queue, and admin work will lock in contracts and release processes. A client rewrite during that work would create a second safety-critical codebase.

**Options**

| Option | What it means | Consequence |
| --- | --- | --- |
| **A. Retain Flutter (recommended)** | Keep the tested client; add Supabase, secure storage, sync, push, iOS | Fastest path; requires a Flutter maintainer and macOS iOS capacity |
| B. Migrate now | Rebuild 26 screens/16 widgets/22k lines and tests in TypeScript | Adds 12–18 engineer-weeks before parity; delays P0; new security surface |
| C. Migrate after P0 | Ship production on Flutter, revisit later | Preserves launch path; may create future migration cost |

**Recommendation:** A. The existing client contains tested safety pauses, accessibility behaviour, and the visual system. The PRD’s React Native recommendation is a starting proposal, not evidence that a rewrite is cheaper for this codebase. See `ARCHITECTURE_DECISION.md`.

**Owner:** Product + Engineering  
**Needed by:** M1 start (week 0–1)  
**Blocks:** P0-01 and all client integration work.

**Approval:** ☐ A  ☐ B  ☐ C  ☐ Other: ____________________

---

## D-02 — Backend and data residency

**Decision:** where production data, backups, logs, and subprocessors live, and whether to use managed Supabase or a self-hosted equivalent.

**Why now:** NDPA 2023, the DPIA, vendor contracts, latency, and the schema all depend on the region. Production data must not be collected before this is approved.

**Options**

| Option | What it means | Consequence |
| --- | --- | --- |
| **A. Managed Supabase in a legal-approved region (recommended)** | Use managed Postgres/Auth/Storage/Functions; document cross-border transfer and safeguards | Fastest secure path; requires DPIA/legal approval and a subprocessor list |
| B. Self-hosted Supabase/Postgres in Nigeria | Operate the stack in a local data centre | Strong residency story; higher operational/security burden and cost |
| C. Other approved provider | e.g. a Nigerian managed Postgres provider with equivalent controls | Requires a new architecture/security review |

**Recommendation:** A, using a counsel-approved managed region; the working baseline assumes EU/Frankfurt provisionally, subject to legal/privacy approval of the region and transfer mechanism. If Nigerian residency is a hard legal requirement, choose B before schema deployment. Do not collect production wellness data while this is unresolved.

**Owner:** Product + Legal/Privacy  
**Needed by:** before production project creation and schema deployment  
**Blocks:** P0-01, DPIA, vendor DPAs, backups.

**Approval:** ☐ A  ☐ B  ☐ C  ☐ Region/conditions: ____________________

---

## D-03 — Account identity and FR-01

**Decision:** whether phone/email is mandatory at onboarding, optional, or absent, and how that reconciles with FR-01.

**Why now:** the auth schema, consent flow, callback service, recovery, and privacy copy depend on it. FR-01 says “create an account with phone number or email and a pseudonym.” The current app is anonymous and pseudonymous.

**Options**

| Option | What it means | Consequence |
| --- | --- | --- |
| A. Literal FR-01 | Require and verify phone or email before onboarding completes | Meets the literal acceptance criterion; adds friction and PII; may deter privacy-sensitive users |
| **B. Anonymous-first with optional verified contact (recommended)** | Core app works anonymously; contact is optional for recovery/callback/multi-device | Best privacy/access; requires an explicit FR-01 acceptance-criterion change or a documented deviation |
| C. Anonymous-only | No phone/email at all | Strongest anonymity; no callback or account recovery; clear PRD deviation |

**Recommendation:** B. Keep the pseudonymous anonymous session as the default. Require a verified contact only when the user wants callback, recovery, or cross-device access. Record this as a product decision to update FR-01’s acceptance criterion; do not silently claim literal compliance.

**Owner:** Product + Legal/Privacy + Clinical  
**Needed by:** before P0-02 auth/consent UI is finalised  
**Blocks:** P0-02, callback eligibility, deletion/recovery design.

**Approval:** ☐ A  ☐ B  ☐ C  ☐ Conditions: ____________________

---

## D-04 — Journal encryption and key management

**Decision:** server-side envelope encryption or client-side end-to-end encryption for journal bodies and other sensitive free text.

**Why now:** the journal schema, key lifecycle, recovery UX, safety scanning, and AI message storage depend on it. Plaintext journals must not be migrated into production.

**Options**

| Option | What it means | Consequence |
| --- | --- | --- |
| **A. Server-side KMS envelope encryption (recommended)** | AES-256-GCM; per-user data key wrapped by managed KMS; ciphertext in Postgres; narrow encryption service | Supports recovery, multi-device, safety scanning, rotation; not zero-knowledge |
| B. Client-side E2EE | Device-generated key; server stores only ciphertext | Strongest against operator access; recovery/multi-device/safety scanning harder; key-loss risk |
| C. Hybrid | E2EE journals, server-side encryption for AI messages/check-ins | More complexity; two key models; needs a clear threat model |

**Recommendation:** A for P0. The database, backups, and general admins should never see plaintext, but the product still needs operational recovery and safety processing. Record that this is not zero-knowledge. If the owner requires zero-knowledge, choose B and accept the recovery/safety trade-offs before the schema is frozen.

**Owner:** Product + Engineering + Security/Privacy  
**Needed by:** before journal schema and local-storage migration  
**Blocks:** P0-04, AI message storage, deletion/crypto-shred design.

**Approval:** ☐ A  ☐ B  ☐ C  ☐ Conditions: ____________________

---

## D-05 — AI vendor, data terms, and launch posture

**Decision:** which AI vendor/model is approved, under what data terms, and whether AI is enabled at launch.

**Why now:** the orchestration service, DPIA, subprocessor list, cost controls, and safety evaluation depend on the vendor. AI must not receive user text before the DPA and safety gate are approved.

**Requirements for any vendor**

- Zero retention / no training on submitted content, contractually documented.
- Approved data region and subprocessor list.
- Server-side API key only; no client direct calls.
- Per-user and global rate/spend limits.
- Streaming and timeout behaviour documented.
- Safety gateway and output validation remain product-owned.
- Clinical advisor approves scripts and the adversarial suite.

**Recommendation:** approve a vendor only after DPA/privacy review. Keep AI **off by default** and enable it only after the 150-prompt suite, red/blue drills, latency evidence, clinical sign-off, and the G1 gate. The rule-based fallback and static crisis surface must work without AI.

**Owner:** Product + Legal/Privacy + Clinical + Engineering  
**Needed by:** before P0-05 implementation and any user-text transmission  
**Blocks:** P0-05, DPIA, AI cost model.

**Approval:** ☐ Approved vendor: ____________________  ☐ AI off until G1  ☐ Conditions: ____________________

---

## D-06 — Safety operations staffing and coverage

**Decision:** who acknowledges red-risk events, during what hours, with what backup, and at what staffing level.

**Why now:** the product cannot honestly offer a human callback or a 15-minute red-risk acknowledgement without a staffed rota. The static crisis screen is not a staffed service.

**Coverage math**

- 08:00–22:00 WAT, seven days = 98 coverage hours/week.
- At 40 hours/FTE, that is 2.45 FTE before breaks, leave, training, supervision, and admin.
- The PRD’s 0.5 FTE beta / 1 FTE launch is not enough for full seven-day coverage. A single FTE covers roughly one shift, not a 15-minute service across the week.

**Options**

| Option | What it means | Consequence |
| --- | --- | --- |
| **A. In-house team (recommended)** | 3.0 FTE safety operations for 08:00–22:00 WAT, plus clinical on-call; out-of-hours static crisis and next-coverage callback | Meets the coverage target realistically; requires recruiting/training and budget |
| B. Outsourced partner | Contracted 24/7 crisis/support partner with clinical escalation | Can cover more hours; requires vetting, DPA, quality/SLA audits, and brand alignment |
| C. Reduced coverage | Narrower hours or one shift; explicit in-app messaging | Requires PRD deviation and risk acceptance; weaker safety claim |

**Recommendation:** A for launch, with a funded clinical on-call path for red cases. If 3.0 FTE cannot be funded, use B; do not launch with the current static screen and call it a human service. Out-of-hours must clearly show static crisis resources and not promise an in-app callback.

**Owner:** Product + Operations + Clinical + Finance  
**Needed by:** before P0-07 and any public launch claim  
**Blocks:** P0-06/P0-07, G1/G3, crisis copy.

**Approval:** ☐ A  ☐ B  ☐ C  ☐ Coverage hours: ____________________

---

## D-07 — Human callback channel and contact handling

**Decision:** how a callback is requested and delivered, what contact data is stored, and what happens if the user cannot be reached.

**Options**

| Option | What it means | Consequence |
| --- | --- | --- |
| **A. Masked telephony + WhatsApp fallback (recommended)** | Business number/bridge; verified contact; minimal retention; outcome recorded | Works on basic phones; needs telephony vendor and staff training |
| B. In-app text support only | Staffed chat in the app | Requires always-on staffing and a new UI; excludes low-bandwidth users |
| C. Phone only | Direct callback from a business line | Simple; no fallback if the user cannot answer |

**Recommendation:** A. Collect only the minimum contact needed, with explicit consent and a retention period. Never expose staff personal numbers. Record reached/not reached/declined/referred and follow the missed-response ladder in the plan. Do not auto-dispatch police or ambulance.

**Owner:** Operations + Legal/Privacy + Product  
**Needed by:** before P0-07 implementation  
**Blocks:** P0-07, consent copy, contact schema.

**Approval:** ☐ A  ☐ B  ☐ C  ☐ Conditions: ____________________

---

## D-08 — Admin and CMS architecture

**Decision:** build the admin/safety console as a separate Next.js app, a Flutter web admin, or a bought tool.

**Recommendation:** a separate Next.js/TypeScript app with SSO/MFA, server-side Supabase access, RBAC, and immutable audit. The Flutter web build should remain a preview, not an admin console. General admins must not see journals or raw AI conversations.

**Owner:** Engineering + Product + Security  
**Needed by:** before P0-08  
**Blocks:** P0-08, P0-09 publishing, P0-10, P0-11 dashboards.

**Approval:** ☐ Next.js  ☐ Flutter web  ☐ Vendor  ☐ Conditions: ____________________

---

## D-09 — Analytics platform

**Decision:** first-party Postgres event pipeline, self-hosted PostHog, or a third-party product analytics vendor.

**Recommendation:** first-party, privacy-minimising events for P0. Use a documented enum taxonomy and reject free text at the API. A self-hosted PostHog deployment can be evaluated after product-market fit, but it should not delay the P0 safety metrics. No advertising SDKs and no journal/chat text in analytics.

**Owner:** Product + Engineering + Privacy  
**Needed by:** before P0-11  
**Blocks:** P0-11, launch dashboards, safety reporting.

**Approval:** ☐ First-party  ☐ PostHog  ☐ Other: ____________________

---

## D-10 — Retention and deletion schedule

**Decision:** how long each data class is retained, what happens on account deletion, and which legal exceptions apply.

**Recommended starting schedule (requires legal review)**

| Data | Retention | Deletion behaviour |
| --- | --- | --- |
| Journal and AI message bodies | 90 days for AI; journal until user deletes/account deletion | Crypto-shred; backups expire |
| Risk events / safety actions | 7 years (PRD proposal) | Anonymise/restrict after investigation; legal hold if required |
| Intake/check-ins/reviews | Account lifetime or 24 months after last activity | Delete/aggregate on account deletion |
| Analytics events | 24 months, aggregate after | Pseudonymous; no free text |
| Support/callback records | Minimum necessary; e.g. 90 days after closure | Delete contact data; retain outcome enum if required |
| Audit logs | 7 years or legal requirement | Append-only; restricted access |

**Recommendation:** approve this schedule with counsel, including the deletion SLA (PRD says server-side deletion completes within 30 days), backup expiry, and legal-hold process. The current demo’s “delete local data” copy must not be presented as production deletion.

**Owner:** Legal/Privacy + Product + Engineering  
**Needed by:** before schema freeze and deletion implementation  
**Blocks:** P0-04, DPIA, privacy policy.

**Approval:** ☐ Approved  ☐ Changes: ____________________

---

## D-11 — Clinical and content governance

**Decision:** appoint the clinical, cultural, and lived-experience reviewers and approve the content production model.

**Requirements**

- Clinical advisor contracted before intake/screener/risk-script changes are finalised.
- Cultural and lived-experience review for Nigerian context, faith lens, and Pidgin.
- 40–60 approved items with text/audio, tags, versions, and annual/triggered review.
- Clinical sign-off on PHQ-9/GAD-7 framing, risk tiers, crisis copy, AI boundaries, and marketing claims.
- A documented review board and change-control process.
- No unapproved content can reach production.

**Recommendation:** approve the governance model and budget now. Content production is a 6–8 week external dependency; starting late will block G1 even if engineering finishes.

**Owner:** Product + Clinical  
**Needed by:** M0  
**Blocks:** P0-09, G1, all clinical claims.

**Approval:** ☐ Approved  ☐ Named advisor/reviewers: ____________________

---

## D-12 — iOS and platform release path

**Decision:** build and launch iOS before public launch, or start with Android-only beta.

**Why now:** the repository has no `ios/` directory, and this Windows host cannot build iOS. Flutter or React Native both require macOS/Xcode. The PRD requires Android 8+ and iOS 14+.

**Options**

| Option | What it means | Consequence |
| --- | --- | --- |
| **A. macOS CI + TestFlight before public launch (recommended)** | Add iOS target, signing, TestFlight, physical-device QA | Meets the PRD device scope; requires Mac capacity |
| B. Android-first beta, iOS later | Launch Android beta; iOS after G2 | Faster Android feedback; PRD deviation and App Store delay |
| C. Drop iOS | Android/web only | Clear PRD deviation; smaller reach |

**Recommendation:** A for the public launch; B is acceptable only for a closed Android beta with explicit messaging. Do not claim iOS support until a signed build passes device QA.

**Owner:** Product + Engineering + Finance  
**Needed by:** M0/M1  
**Blocks:** G1/G3 device scope, store submissions.

**Approval:** ☐ A  ☐ B  ☐ C  ☐ Mac/CI arrangement: ____________________

---

## D-13 — Payments at launch

**Decision:** include the P1 subscription/payment work in the launch, or defer it.

**Recommendation:** defer. FR-90–93 are P1, not P0. Payments add Paystack/Flutterwave integration, entitlements, trials, receipts, tax/legal review, and support load. They should not delay the safety and backend gates. Revisit after G1 or a commercial launch decision.

**Owner:** Product + Finance  
**Needed by:** before M4 scope review  
**Blocks:** none for the P0 gate; blocks premium launch.

**Approval:** ☐ Defer  ☐ Include  ☐ Conditions: ____________________

---

## D-14 — Vendor, security, and operations budget

**Decision:** authorise the budget categories needed to reach G1.

**Categories**

- Supabase managed hosting, backups, and staging/production.
- KMS/key management.
- AI vendor/API usage and evaluation.
- Telephony/WhatsApp and paging/on-call.
- Sentry/monitoring/uptime.
- Audio production and content licensing (if any).
- macOS CI/TestFlight and device QA.
- Penetration test and independent security review.
- Legal/privacy/DPIA support.
- Safety operations staffing and clinical advisor.

**Recommendation:** approve a budget envelope and named procurement owner now. Exact vendors should still pass DPA/security review; this decision authorises evaluation and procurement, not automatic vendor approval.

**Owner:** Owner/Finance  
**Needed by:** M0  
**Blocks:** P0-01, P0-05, P0-06/P0-07, P0-09, security review.

**Approval:** ☐ Approved envelope: ____________________  ☐ Procurement owner: ____________________

---

## D-15 — Emergency and clinical positioning

**Decision:** approve the language used for crisis, human support, and clinical claims.

**Required position**

- The app is **not** a therapist, diagnosis engine, crisis service, or emergency dispatcher.
- The static crisis screen and emergency-contact actions are not a guarantee of human response.
- “Talk to a human” may only be used when a staffed callback/escalation path is actually available and the coverage hours are shown.
- No claim of police/ambulance dispatch, clinical validation, or guaranteed 15-minute response outside coverage.
- Crisis numbers must be verified, versioned, offline, and dated.
- Marketing and app-store copy must be reviewed by clinical/legal.

**Recommendation:** approve this as a release condition, not just copy guidance. Any public claim must match the operating model approved in D-06/D-07.

**Owner:** Product + Clinical + Legal  
**Needed by:** before beta copy and store submission  
**Blocks:** G2/G3, public communication.

**Approval:** ☐ Approved  ☐ Changes: ____________________

---

## D-16 — MVP scope boundary and PRD Phase 2

**Decision:** does the initial MVP include the PRD’s Phase 2 P0 capabilities — HeartSpace circles and the verified guide marketplace — or are they a separate post-MVP programme?

**Why now:** the PRD labels these P0 **within Phase 2**, while the current engineering plan is an MVP production plan. Without an explicit boundary, the team can either silently omit them or accidentally pull a moderation/marketplace business into the safety-critical MVP.

**Options**

| Option | What it means | Consequence |
| --- | --- | --- |
| **A. MVP only; circles and guides post-MVP (recommended)** | Ship the PRD MVP; plan circles/guides as a separate Phase 2 programme after G3 | Keeps the 14–16 week MVP focused; does not claim the full PRD roadmap is delivered |
| B. Add HeartSpace circles to the MVP | Anonymous cohorts, moderators, community guidelines, monitoring | Adds moderation operations, legal/clinical review, and 6–10+ engineer-weeks; delays MVP |
| C. Add the guide marketplace to the MVP | Verification, booking, payments, supervision, complaints | Adds a regulated marketplace and payments to the MVP; not recommended before the safety backend is proven |

**Recommendation:** A. Keep the product vision intact: the MVP is the first step of the stepped-care ladder; circles and guides follow once the safety, identity, and operations foundations exist. Record the deferral publicly so it is not mistaken for an omission.

**Owner:** Product + Clinical + Legal + Finance  
**Needed by:** M0, before the roadmap is baselined  
**Blocks:** final scope, budget, Phase 2 programme planning.

**Approval:** ☐ A  ☐ B  ☐ C  ☐ Other: ____________________

---

## D-17 — PRD conflict resolutions

**Decision:** resolve the PRD contradictions that cannot be left to engineering judgement. Each item changes acceptance criteria, content cost, or a safety claim.

### D-17.1 Pidgin at launch

The NFR says English and Nigerian Pidgin at launch; FR-47 makes Pidgin mode P1.

| Option | What it means | Consequence |
| --- | --- | --- |
| **A. Pidgin core UX + safety at launch (recommended)** | Pidgin for onboarding, consent/safety, check-in, path UI, companion fallback, and crisis copy; full library P1 | Meets the access intent without doubling all content; still needs native-speaker review |
| B. Full Pidgin launch | All UI and all 40–60 content items in Pidgin | Strongest NFR compliance; adds significant content, audio, and QA cost |
| C. English launch, Pidgin P1 | Defer all Pidgin | Cheapest; clear PRD NFR deviation and weaker inclusion |

### D-17.2 Path unlock threshold

FR-23 says unlock at 60%; the current app unlocks at five of seven steps (~71%).

| Option | What it means | Consequence |
| --- | --- | --- |
| **A. Four of seven (~57%) plus weekly review (recommended)** | Closest to the PRD’s 60%; slightly more permissive | Requires a path-rule change and tests |
| B. Five of seven (~71%) | Keeps current behaviour | Update the PRD/acceptance criterion; the “60%” claim must be removed |
| C. Other exact rule | e.g. 60% of assigned items including review | Must be documented and tested |

### D-17.3 Red-risk SLA

The brand goal says 100% within 15 minutes; the launch metric says ≥95%.

**Recommended:** 100% is the operational target **within approved coverage**, ≥95% is the measured launch floor, and every miss is incident-reviewed. Out-of-hours users see static crisis resources and must not be promised an in-app callback. Confirm this interpretation.

**Approval:** ☐ 100% target / ≥95% floor  ☐ Other: ____________________

### D-17.4 Weekly path composition

The PRD asks for 4–6 micro-practices, one reflection, one social/peer option, and one human option, but also describes a seven-day week.

**Recommended:** four micro-practices + one reflection + one social/peer day + one human-option day = seven days. Confirm with clinical/content.

**Approval:** ☐ Recommended  ☐ Other: ____________________

### D-17.5 Human callback vs persistent button

FR-46’s persistent “talk to a human” button is P1, while the MVP scope table says assisted human callback is included.

**Recommended:** the callback/escalation path is P0 through the red/amber flow (FR-61/62); the persistent button is only labelled “Talk to a human” when the staffed service is live. Do not advertise a live human service before D-06/D-07 are operating.

**Approval:** ☐ Recommended  ☐ Other: ____________________

**Owner:** Product + Clinical + Content + Legal  
**Needed by:** M0/M1, before acceptance criteria are frozen  
**Blocks:** P0-09, content production, path tests, safety copy, launch claims.

---

## D-18 — Intake burden, provisional map, and clinical validity

**Decision:** keep the current nine-step flow containing 16 screener items, or split it into a 90-second start and an optional calibration stage.

**Why now:** the current build asks for a lot before the user receives any value. The intro says “about five minutes,” while the PRD’s key flow says onboarding → intake → map → path in under 90 seconds. Users who are already distressed may rush or answer randomly; that corrupts the map, risk band, and path. The fix must reduce burden without weakening safety or validated scoring.

**Options**

| Option | What it means | Consequence |
| --- | --- | --- |
| **A. 90-second start + optional calibration (recommended)** | 5–6 core inputs (safety, concern, impact, track, time) → provisional map + first mission → optional full PHQ-9/GAD-7 and preferences before the first weekly review | Fast value; better data quality; needs a provisional-map state and clinical sign-off on sequencing |
| B. Keep the current five-minute intake | Keep all steps and screeners upfront | Meets the full baseline immediately; higher drop-off and random-answer risk |
| C. Adaptive short screen first | PHQ-2/GAD-2 triage, then full PHQ-9/GAD-7 only if elevated | Lower burden for low-risk users; requires clinical validation and a clear reliable-improvement rule |

**Recommendation:** A. It respects the user’s attention while preserving the full clinical baseline for anyone who continues. It also matches the PRD’s 90-second flow better than the current five-minute intro.

**Non-negotiable guardrails**

- Age gate and safety check stay in the first flow; never optional or buried.
- The upfront safety check must explicitly ask about self-harm/suicide and immediate safety; the deferred PHQ-9 item 9 cannot be the only signal.
- Item 9 and red/amber routing remain intact.
- A provisional map is clearly labelled non-clinical and remains editable.
- Full PHQ-9/GAD-7 should be completed before the first weekly review so the reliable-improvement baseline is not lost; the user can skip and return.
- No validated item, scoring rule, or risk threshold changes without clinical advisor sign-off.
- Do not infer skipped answers.
- PHQ-2/GAD-2 triage (option C) is not a drop-in replacement; it needs clinical validation and a defined denominator for improvement metrics.

**Owner:** Product + Clinical + Design  
**Needed by:** M1, before the intake UI and acceptance criteria are frozen  
**Blocks:** 6.7, intake/map implementation, P0-11 question analytics, clinical sign-off.

**Approval:** ☐ A  ☐ B  ☐ C  ☐ Conditions: ____________________

---

## D-19–D-23 — Video therapy service

**Decision:** whether, when, and how Ìwòsàn offers scheduled video sessions with licensed therapists.

**Why now:** a video therapy button is not a UI feature; it is a clinical human service. It creates licensure, duty-of-care, confidentiality, emergency, payment, and data-protection duties. The product must not imply that a therapist is available until a verified clinical partner and a staffed service exist. See [`VIDEO_THERAPY_SPEC.md`](VIDEO_THERAPY_SPEC.md).

**Recommended position**

- No video therapy at public launch; the static crisis screen remains the safety net.
- Start with a named Nigerian clinical partner or clinic, not an open therapist marketplace.
- Use a compliant video vendor with an approved region, DPA, encryption, waiting room, and no recording by default.
- Keep therapy records separate from anonymous wellness data; minimum necessary notes, role-based access, and a legal/clinical retention schedule.
- Defer payments; run a supervised, partner-funded pilot with 10–20 users after the G1 evidence gate.
- Write and drill the in-session risk and emergency protocol before the first session.
- Do not let AI act as a therapist, listen to sessions, or process session content without separate consent and clinical approval.

**What this blocks**

- Any **live or bookable** therapy entry point, booking flow, video integration, live therapist directory with real profiles, session record, payment flow, or public “video therapy” claim.
- A clearly labelled, non-functional preview is allowed for visual/UX work, including a **Therapist space** screen with illustrative sample profiles. The current demo has one at **You → Care options → Therapist space**; it says no therapist is bookable and has no applications, matching, video room, or session record.
- The first live session cannot happen until D-19–D-23 and the acceptance criteria in `VIDEO_THERAPY_SPEC.md` are satisfied.

**Owner:** Product + Clinical + Legal/Privacy + Safety Operations + Engineering  
**Needed by:** before any video therapy design sprint or pilot recruitment  
**Blocks:** therapy pilot, video vendor integration, clinical records, paid sessions, public copy.

**Approvals**

| ID | Decision | Recommendation | Approval |
| --- | --- | --- | --- |
| D-19 | Clinical partner and licensure | Established Nigerian clinic; verified, insured, supervised therapists | ☐ Approved partner: ____________________ |
| D-20 | Video vendor, region, DPA | Compliant vendor; approved region; short-lived tokens; no recording by default | ☐ Approved vendor/region: ____________________ |
| D-21 | Session records and retention | Minimum necessary notes; role-based access; legal/clinical schedule | ☐ Approved schedule: ____________________ |
| D-22 | Pricing and cancellation | Defer payments; pilot free or partner-funded; clear rules | ☐ Approved model: ____________________ |
| D-23 | In-session risk and escalation | Written protocol, drills, staffed rota, local emergency numbers | ☐ Approved protocol: ____________________ |

---

## D-24–D-26 — Guided circles and therapist guidance (post-MVP)

**Decision:** whether, when and how Ìwòsàn offers small facilitated peer circles and limited therapist guidance.

**Why now:** peer support and professional guidance can increase benefit, but an open group chat creates safeguarding, moderation, clinical-boundary, privacy and staffing duties. A live room must not exist before those duties can be met. This is a post-MVP programme and expands D-16 only for a gated pilot; it does not change the MVP self-care scope. See [`HUMAN_CARE_SPEC.md`](HUMAN_CARE_SPEC.md).

**Recommended position**

- Start with **closed, scheduled, clinician-facilitated circles** for 8–12 adults, not an always-on peer chat.
- Text-first, **topic-locked**, pseudonymous, time-bound and low-bandwidth.
- Allowed messages: a health/wellbeing concern relevant to the topic, a supportive reply, a relevant question, a facilitator prompt response, or a safety concern. Brief acknowledgements are allowed; general social chat is not.
- Off-topic messages are held for facilitator review or returned with a gentle prompt, never silently dropped. Crisis language always bypasses the topic filter.
- No participant DMs, no off-platform contact, no public discovery, no infinite feed, no likes or streaks.
- A licensed clinician facilitates; a trained co-host watches the room; a staff safety channel is available.
- No diagnosis, medication advice, detailed self-harm methods, images, links or voice notes in the first version.
- A crisis button is always visible; immediate risk routes to **Talk now**, not into the room.
- The room closes after the session; no transcript by default; safety incidents are logged and access-controlled.
- Therapist guidance is limited to anonymous group Q&A or short guidance, with a stated response window; it is not 1:1 therapy, diagnosis or emergency care.
- Open 24/7 peer chat requires a separate decision after pilot safety evidence and a funded moderation rota.
- No AI therapist, AI facilitator or AI moderation in the first version without a separate decision, vendor DPA and clinical review.

**What this blocks**

- Any live circle, group chat, participant DM, therapist Q&A, booking flow, matching, moderation console, transcript or session record.
- Any claim that peer chat or therapist guidance is available, staffed or a substitute for therapy or emergency care.
- A clearly labelled, non-functional preview is allowed. The current demo has one at **You → Care options**; it says the pilot is not live and has no group chat, facilitator, matching or booking.
- Pilot recruitment cannot start until D-24–D-26 and the acceptance criteria in `HUMAN_CARE_SPEC.md` are satisfied.

**Owner:** Product + Clinical + Legal/Privacy + Safety Operations + Engineering  
**Needed by:** before any human-care design sprint, moderation build or pilot recruitment  
**Blocks:** guided circles, therapist Q&A, community features, moderation console, community data.

**Approvals**

| ID | Decision | Recommendation | Approval |
| --- | --- | --- | --- |
| D-24 | Circle model and moderation | Closed, scheduled, facilitated 8–12 adult circles; no DMs or always-on chat | ☐ Approved model: ____________________ |
| D-25 | Clinician scope and supervision | Licensed facilitator; psychoeducational support and group Q&A; no diagnosis or emergency care | ☐ Approved scope: ____________________ |
| D-26 | Safety operations and data protection | Staffed moderation, report/block, incident response, retention and DPIA | ☐ Approved operations: ____________________ |

---

## 2. Minimum approvals to start work

The following are required before M1 engineering starts:

- D-01 architecture
- D-02 region/backend
- D-03 identity
- D-04 encryption
- D-05 AI vendor terms (or AI explicitly deferred)
- D-06 safety staffing
- D-11 clinical governance
- D-12 iOS path
- D-14 budget
- D-16 MVP/PRD Phase 2 scope boundary
- D-17 PRD conflict resolutions (at least the Pidgin, unlock, SLA, and weekly-composition items)
- D-18 intake burden and provisional-map approach

D-07, D-08, D-09, and D-10 can follow within the first two weeks if their dependent workstreams have not started. D-13 can be deferred. D-15 is required before any public beta copy. D-19–D-23 are **not** required for the M1 self-care build; they are required before any video therapy design sprint, vendor integration, pilot recruitment, or public therapy claim. D-24–D-26 are **not** required for the M1 self-care build; they are required before any guided-circle pilot, therapist-guidance pilot, moderation build, or community data.

## 3. Approval record

| Decision | Chosen option | Approved by | Date | Conditions |
| --- | --- | --- | --- | --- |
| D-01 | | | | |
| D-02 | | | | |
| D-03 | | | | |
| D-04 | | | | |
| D-05 | | | | |
| D-06 | | | | |
| D-07 | | | | |
| D-08 | | | | |
| D-09 | | | | |
| D-10 | | | | |
| D-11 | | | | |
| D-12 | | | | |
| D-13 | | | | |
| D-14 | | | | |
| D-15 | | | | |
| D-16 | | | | |
| D-17 | | | | |
| D-18 | | | | |
| D-19 | | | | |
| D-20 | | | | |
| D-21 | | | | |
| D-22 | | | | |
| D-23 | | | | |
| D-24 | | | | |
| D-25 | | | | |
| D-26 | | | | |

## 4. Conditions that remain true even after approval

- No production user data before the DPIA, RLS, encryption, and deletion controls are evidenced.
- No AI user-text processing before the vendor DPA, safety gateway, and clinical review.
- No human callback claim before a staffed rota and coverage hours are live.
- No clinical or emergency-service claim without clinical/legal sign-off.
- No unapproved content in production.
- No service-role or vendor secret in the Flutter client.
- No launch with an unresolved red incident or an open critical security finding.
- No claim that PRD Phase 2 circles or the guide marketplace are delivered until D-16 is expanded and a separate programme is approved.
- No 100% crisis-response claim outside staffed coverage; all missed in-coverage targets are incident-reviewed.
- No provisional Wellness Map is presented as a clinical assessment; no validated screener/scoring change without clinical sign-off.
- No video therapy claim, booking button, live therapist directory with real profiles, request-an-intro route, or session until D-19–D-23 are signed and the first-session acceptance criteria in `VIDEO_THERAPY_SPEC.md` are evidenced.
- No live group chat, participant DMs, therapist Q&A, moderation console or community transcript until D-24–D-26 are signed and the acceptance criteria in `HUMAN_CARE_SPEC.md` are evidenced.
- No open 24/7 peer chat without a separate owner decision, pilot safety evidence, and a funded moderation rota.
- No migration to React Native unless a separate owner decision explicitly reverses D-01.

## 5. Sign-off

| Role | Name | Signature | Date |
| --- | --- | --- | --- |
| Product owner | | | |
| Engineering lead | | | |
| Clinical advisor | | | |
| Legal/privacy | | | |
| Safety operations | | | |

**Until this record is signed, Phase 2 implementation is blocked.**

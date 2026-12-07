# PRD traceability and completeness review

**Status:** Working traceability record — not a readiness claim  
**Date:** 3 December 2026  
**PRD:** `Iwosan_PRD_v1.0.docx`, version 1.0, 13 November 2026  
**Purpose:** answer “did we leave anything behind?” requirement by requirement, and distinguish the MVP from the PRD’s later product phases.

## 1. What the product is meant to be

Ìwòsàn is a **private, culturally rooted, stepped-care wellness companion** for Nigerian adults (18+). The core purpose is not “another meditation app” or a therapy marketplace. It is:

1. **Make it safe to start** — anonymous-first onboarding, a short intake, and a plain-language Wellness Map.
2. **Create a daily habit** — a four-week path of small missions, daily check-ins, weekly reassessment, and a bounded companion.
3. **Show progress without pretending to diagnose** — PHQ-9/GAD-7 and mood trends presented as non-diagnostic signals.
4. **Escalate safely when needed** — static crisis resources, emergency contacts, a human-review ticket, and a staffed callback path.
5. **Later, widen the stepped-care ladder** — PRD Phase 2 adds anonymous peer circles and a verified guide marketplace, then Phase 3 adds clinical partnerships and broader access.

It is explicitly **not**: a therapist, diagnosis engine, 24/7 emergency service, public social network, engagement-at-all-costs product, or a replacement for clinical care.

## 2. Scope layers — the most important distinction

The PRD uses “Phase 2” twice in different senses. They must not be conflated.

| Layer | What it means | This build |
| --- | --- | --- |
| **PRD MVP** | PRD §8 functional requirements and §10 non-functional requirements, for the 16-week MVP | The current target of Phase 2 engineering |
| **PRD MVP P1** | P1 requirements inside the MVP scope, such as PDF export, Pidgin mode, payments, A/B testing | Deferred unless the owner makes one launch-critical |
| **PRD Phase 2** | Months 4–9 after MVP: HeartSpace circles and verified guide marketplace, both labelled P0 **within that phase** | Not in the MVP; needs a separate programme |
| **PRD Phase 3** | Months 9–15: clinical partnerships, voice AI, family/support partner, USSD, more languages | Out of scope |
| **PRD Phase 4** | Months 15–24: regional expansion, Ghana/Kenya, multi-country compliance | Out of scope |

**Correction to the first planning pass:** the engineering plan did not explicitly account for PRD §17.1 and §17.2. They are now tracked here as post-MVP Phase 2 scope. They are **not** missing from the product vision, and they should not be presented as delivered.

### 2.1 PRD MVP non-goals

These are requirements in the negative. They must remain true even after launch:

- No diagnosing or treating mental disorders; no clinical-result language.
- No self-serve treatment of severe mental illness, including psychosis, mania, or active suicidality; those route to the safety/clinical path.
- No 24/7 emergency-service claim; no police/ambulance dispatch promise.
- No live video/audio therapy, prescriptions, psychiatric assessment, or insurance claims.
- No open social feed or user DMs; no guide marketplace/guide payments or group cohorts in the MVP.
- No gamification (points, leaderboards, badges), wearables, extra languages beyond English/Pidgin, USSD, employer dashboards, or native desktop.
- No engagement tactics that encourage dependency, secrecy, or replacement of real-world support.

## 3. MVP functional requirements

Status key:

- **Local** — implemented and exercised on-device, but not production-connected.
- **Partial** — some behaviour exists; a production dependency or acceptance criterion is missing.
- **Missing** — no implementation.
- **Deferred** — explicitly P1/post-MVP; tracked but not in the MVP gate.
- **Post-MVP** — PRD later-phase scope.

| ID | Priority | Requirement | Current status | Plan / next evidence |
| --- | --- | --- | --- | --- |
| FR-01 | P0 | Account with phone/email and pseudonym; real name optional | Partial — local pseudonym only; no Supabase account or verified contact | P0-02; D-03 decides optional vs mandatory contact |
| FR-02 | P0 | 18+ age gate; under-18 blocked supportively | Local — self-attestation; production legal/copy review pending | P0-02; safeguarding path |
| FR-03 | P0 | Layered consent: terms, privacy, wellness, optional research | Local — version/timestamp/withdrawal; no append-only server record | P0-02 |
| FR-04 | P0 | Anonymous mode hides identity from guides/circles | Partial/vacuous — no guides/circles exist yet | P0-02 for pseudonym; post-MVP guide/circle RLS |
| FR-05 | P0 | PIN or biometric; auto-logout 1–30 minutes | Partial — 4-digit PIN, salted SHA-256, local auto-lock; no slow KDF/biometrics/secure storage | P0-02 |
| FR-06 | P1 | Social or Google sign-in | Missing | Deferred; optional identity work after P0 |
| FR-10 | P0 | Five-minute intake covering life stage, concern, severity, goals, language, faith, time, support | Local — nine-step flow with 16 screener items; high question burden; PRD also promises 90-second flow | 6.7/D-18: 90-second start + optional calibration; clinical/design sign-off |
| FR-11 | P0 | Validated PHQ-9/GAD-7 with adapted wording; item 9 risk | Local — screeners and item 9 routing | P0-02/P0-06; clinical validation; sequencing D-18; do not alter validated items |
| FR-12 | P0 | Wellness Map: drivers, strengths, goals, risk band | Local — generated and editable | P0-01; clinical sign-off |
| FR-13 | P0 | Recommend Student/Professional/Parent track; switch logged | Local — recommendation and switch logged locally | P0-01/P0-11 |
| FR-14 | P0 | Plain-language map meaning/limits; no diagnosis | Local — non-diagnostic copy | P0-09 clinical/legal review |
| FR-15 | P1 | Export/share map as PDF | Partial — JSON export only | Deferred P1; PDF/export work |
| FR-16 | P1 | Retake intake after 30 days; versioned history | Missing | Deferred P1 |
| FR-20 | P0 | Four-week path of daily 5–15 minute missions from rules-based template | Local — 28 missions, immediate generation | P0-09; server template/content |
| FR-21 | P0 | Vetted library tagged by concern, track, severity, language, faith, time | Partial — 28 hardcoded text missions; tags incomplete; no audio | P0-09 |
| FR-22 | P0 | Weekly structure: 4–6 micro, one reflection, one social/peer, one human option | Partial — seven steps per week; weeks 1/4 have social, weeks 2/3 have human; not every week has both; no clinical review | P0-09; resolve composition ambiguity |
| FR-23 | P0 | Simplify after two skips; escalate after three lows; unlock at 60% | Partial/mismatch — skip/swap/undo exist; no automatic simplification; 5/7 unlock is ~71%, not 60% | P0-06/P0-09; fix or approve 5/7 |
| FR-24 | P0 | Pause, reschedule, or swap a mission | Partial — skip/swap/undo; no explicit pause/reschedule | P0-09 |
| FR-25 | P1 | “Explain why this” on every mission | Local — implemented | Keep; verify after content migration |
| FR-26 | P2 | ML next-best-mission recommendation | Missing | Deferred P2 |
| FR-30 | P0 | 60-second check-in: mood, sleep, energy, trigger, win | Local — complete, offline | P0-04/6.1 for sync/encryption |
| FR-31 | P0 | Visual 7- and 30-day trend | Local — implemented | Keep; test after server sync |
| FR-32 | P0 | Weekly PHQ-9/GAD-7 in weeks 1, 2, 4 | Local — implemented with item 9 | P0-06; server history |
| FR-33 | P0 | Private journal with optional prompts | Local — edit/delete, local-only | P0-04 encryption/sync |
| FR-34 | P1 | Trigger tagging and pattern insight | Local — gated until seven check-ins | Deferred P1; privacy review |
| FR-35 | P1 | Export data as JSON or PDF | Partial — JSON only; clipboard | Deferred P1; PDF and secure share |
| FR-40 | P0 | Text chat with empathetic, bounded companion | Local — rule-based, no model | P0-05 |
| FR-41 | P0 | No diagnosis, medication, crisis counselling beyond safety scripting | Local — boundary rules | P0-05; adversarial validation |
| FR-42 | P0 | Retrieval-grounded suggestions from vetted content | Partial — mission grounding from local IDs | P0-05/P0-09 |
| FR-43 | P0 | Risk detection on every message: classifier, keywords, self-report | Partial — local keywords/self-report; no classifier | P0-05/P0-06 |
| FR-44 | P0 | Session/Wellness Map-scoped memory; clear history | Local — session-only, clear | P0-05; verify server session |
| FR-45 | P0 | Hard limits: no romance/sexual roleplay, legal/financial advice, clinician impersonation | Local — refusal/redirect | P0-05 adversarial suite |
| FR-46 | P1 | Suggested replies and persistent “talk to a human” button | Partial — persistent route, but it opens static crisis; no live human | P0-07; callback service |
| FR-47 | P1 | Nigerian Pidgin mode evaluated by native speakers | Partial — stored preference only | P0-09/6.5; conflicts with NFR “Pidgin at launch” |
| FR-50 | P0 | 40–60 vetted items across three tracks/eight concerns | Partial — 28 hardcoded items | P0-09 |
| FR-51 | P0 | Audio ≤5 min, text ≤600 words, guided exercise, faith/reflection | Partial — text only; no audio/guided/faith variants | P0-09 |
| FR-52 | P0 | Faith lens toggle: faith-based, traditional, secular, mix | Partial — captured at intake; no content filter | P0-09 |
| FR-53 | P0 | Crisis/referral content contextually surfaced | Partial — static national/Lagos list; no hospital/state directory | P0-07/P0-09 |
| FR-54 | P1 | Save, favourite, “not for me” feedback | Partial — skip/swap feedback only | Deferred P1 |
| FR-60 | P0 | Three-tier risk model reviewed by clinical advisor | Partial — local green/amber/red; no clinical sign-off | P0-06 |
| FR-61 | P0 | Red flow: pause AI, crisis resources, emergency contact, human ticket, 15-min acknowledgement | Partial — pause/static crisis/contact; no ticket or staffed acknowledgement | P0-06/P0-07 |
| FR-62 | P0 | Amber: human guide/callback, safety queue, 24-hour re-check | Partial — message; no queue/ticket/automated re-check | P0-06/P0-07 |
| FR-63 | P0 | Local hotline/hospital directory by state; quarterly verification, offline | Partial/inaccurate — national/Lagos hotlines only; no hospital/state directory; no quarterly workflow | P0-07; launch checklist requires Lagos, Abuja, Ibadan, Port Harcourt |
| FR-64 | P0 | Emergency contact with optional one-tap alert; consent/test mode | Local — add/edit/remove, call/SMS, test mode; no one-tap alert | P0-07 |
| FR-65 | P0 | Safety incident log with immutable audit trail | Partial — local event list; no immutable server store | P0-06 |
| FR-66 | P0 | Clinical advisor reviews all red incidents weekly | Missing | P0-06/P0-07 |
| FR-67 | P1 | Partner telehealth/clinic escalation with consent | Missing | Deferred P1/Phase 2–3 |
| FR-70 | P0 | One-tap panic exit leaves app and clears recent screen; configurable | Local — quick exit destinations; verify both platforms | 6.3 platform QA |
| FR-71 | P0 | One-click account and associated-data deletion | Partial — local wipe only; no account/server deletion | P0-04; 30-day commitment |
| FR-72 | P0 | Granular analytics, research, guide-sharing controls | Local — switches default off; no server enforcement | P0-02/P0-03/P0-11 |
| FR-73 | P0 | Encryption in transit/at rest; field-level journal encryption | Missing | P0-04 |
| FR-74 | P0 | No ad tracking; no third-party analytics SDK with personal data | Local — no SDKs; production audit needed | P0-11 |
| FR-75 | P0 | Data residency in Nigeria or approved jurisdiction | Missing | D-02; DPIA |
| FR-76 | P1 | Anonymous mode for circles/guides | Post-MVP — circles/guides not built | PRD Phase 2 |
| FR-80 | P0 | User-controlled check-in/mission/review reminders; default off; max two/day | Partial — in-app only | 6.2 notifications |
| FR-81 | P0 | Quiet hours and pause-all, honoured within five minutes | Partial — local only | 6.2/P0-10 |
| FR-82 | P0 | No guilt, streak pressure, or fear-based nudges | Local — copy reviewed informally | 6.2; formal copy checklist |
| FR-83 | P1 | WhatsApp/SMS fallback reminder, opt-in | Missing | Deferred P1 |
| FR-90 | P1 | Free/Premium with Paystack or Flutterwave; 60-second entitlement | Missing | D-13; defer unless owner makes launch-critical |
| FR-91 | P1 | Student verification and discounted tier | Missing | D-13 |
| FR-92 | P1 | Seven-day trial, cancel anytime, no dark patterns | Missing | D-13 |
| FR-93 | P1 | Receipts/subscription management in-app and email | Missing | D-13 |
| FR-100 | P0 | Admin console for anonymised users, risk queue, content, missions, flags | Missing | P0-08 |
| FR-101 | P0 | CMS review/approval; version history; clinical sign-off | Missing | P0-08/P0-09 |
| FR-102 | P0 | Risk queue assignment and SLA timer; escalation on breach | Missing | P0-06/P0-08 |
| FR-103 | P0 | Feature flags for staged rollout; kill switches for AI/payments | Missing | P0-10 |
| FR-104 | P1 | Cohort analytics and funnel dashboard, exportable | Missing | Deferred P1; partial dashboards in P0-11 |
| FR-110 | P0 | Event taxonomy covering onboarding, intake, path, mission, check-in, AI, escalation, paywall | Partial — local opt-in event list | P0-11 |
| FR-111 | P0 | Wellbeing score combining PHQ-9, GAD-7 and daily mood; reliable improvement defined | Local — 0–100 trend and reliable-improvement flag | P0-11; clinical definition/sign-off |
| FR-112 | P0 | Safety metrics: red events, response time, resolution; weekly report | Missing | P0-06/P0-11 |
| FR-113 | P1 | A/B testing framework, user-level randomisation | Missing | Deferred P1 |

## 4. Non-functional requirements

| Area | PRD requirement | Current evidence | Plan / gate |
| --- | --- | --- | --- |
| Performance | Cold start <3s mid-range Android; AI first token <3s p50; mission load <1.5s on 3G; onboarding→map→path <90s | Not measured on device; current intake is ~5 minutes | 6.7/D-18 intake redesign and P0-01/P0-05; device tests at G1/G2 |
| Offline | Check-in, journal, downloaded audio work offline and sync on reconnect | Local text/journal work; audio/sync absent | 6.1/6.3; 2GB Android test |
| Availability | 99.5% monthly uptime; graceful AI degradation | No production hosting | P0-01; monitoring/SLOs/status page |
| Scale | 25,000 registered users; 2,000 concurrent sessions | No backend/load test | P0-01 load test |
| Security | OWASP MASVS L1; penetration test; secrets management; least privilege | PIN only; no secure storage/pen test | P0-01/03/04; MASVS review and pen test |
| Privacy | NDPA 2023; DPIA; minimisation; documented retention | Local-first; no DPIA/retention schedule | D-02/D-10; DPIA and legal review |
| Accessibility | WCAG 2.1 AA; screen reader; 200% text; audio for low literacy | 200%/320px tests; no full WCAG audit; no audio | 6.4/P0-09; G1/G2 evidence |
| Localisation | English and Nigerian Pidgin at launch; all strings externalised | English UI, Pidgin preference; strings not externalised | P0-09/6.5; conflict with FR-47 P1; D-17 |
| Devices | Android 8+ and iOS 14+; usable on 2GB RAM | Android/web/Windows only; no iOS folder; no 2GB QA | 6.3; iOS/macOS CI and device lab |
| Data cost | Initial download <30MB; typical daily data <2MB | Not measured; web bundle | P0-01/P0-09; measure native build and audio packs |
| Support | In-app help and WhatsApp support, 24-hour response target | In-app crisis/privacy help; no WhatsApp/support rota | 6.6; launch checklist |
| Auditability | Admin/safety actions logged with actor, time, before/after | Local event list; no server audit | P0-03/P0-08; immutable audit |

## 5. PRD stage gates

| Gate | PRD timing | PRD pass criteria | Current position |
| --- | --- | --- | --- |
| G0 Readiness | Week 4 | Clinical advisor signed; DPIA started; P0 specs approved; design system ready | Design system/local UI ready; clinical/DPIA/spec approval missing |
| G1 MVP build | Week 13 | All P0 requirements; adversarial suite passes; DPIA signed | Not met |
| G2 Beta | Week 15 | D7 ≥30%; mission completion ≥50%; zero unresolved red incidents | Not measured |
| G3 Public launch | Week 16 | Activation ≥55%; crash-free ≥99.5%; safety SLA ≥95% | Not measured |
| G4 Phase 2 | Month 9 | Circle retention ≥40%; 100 guide sessions/month; conversion ≥8% | Post-MVP |
| G5 Phase 3 | Month 15 | Reliable improvement ≥45%; ≥5 paying employers | Post-MVP |
| G6 Phase 4 | Month 24 | Positive unit economics; two-country proof | Post-MVP |

**G6 brand goal vs G3 metric:** PRD §4.1 G6 says **100%** of red-risk events reach a human within 15 minutes; PRD §14.2 and G3 say **≥95%**. This is a PRD inconsistency. The plan treats **100% as the operational target within coverage** and **≥95% as the measured launch floor**, with all misses incident-reviewed. The owner/clinical lead should confirm that interpretation.

## 5.1 PRD product goals and metric definitions

The PRD has two different metric sets: §4.1 product goals and §20 stage gates. They are not identical.

| Goal | PRD target | Current position / plan |
| --- | --- | --- |
| G1 Safe start | ≥70% of new users complete intake | Not measured; P0-11 event pipeline |
| G2 Daily habit | ≥35% D7; ≥20% D30 | Not measured; stage gate G2 uses D7 ≥30%, a conflict to resolve/report |
| G3 Perceived progress | ≥60% report improvement at week 4 | No week-4 self-report instrument yet; P0-11 |
| G4 Clinical signal | ≥40% reliable improvement on PHQ-9 or GAD-7 | Definition exists in the PRD; clinical sign-off and measurement pending |
| G5 Monetise without excluding | ≥8% free-to-paid by month 6 | Payments deferred (D-13); not a P0 launch gate |
| G6 Operate safely | 100% of red-risk events reach a human within 15 minutes | 100% is the in-coverage target; ≥95% is the measured floor (D-17.3) |

**North-star definition:** percentage of activated users with reliable improvement at four weeks. Activated = completed intake and at least one mission within the first 24 hours. Reliable improvement = PHQ-9 drop of at least 5 points or GAD-7 drop of at least 4 points. These definitions must be implemented in P0-11 and must not be presented as a diagnosis.

**PRD stage-gate conflict:** §20 G2 says D7 ≥30%, while §4.1 G2 says ≥35%. The roadmap uses the stage-gate floor for beta and should report both; the owner should resolve which is the launch commitment.

### 5.2 PRD core metrics (§14.2)

| Metric | Definition | MVP target | Current |
| --- | --- | --- | --- |
| Activation | Intake complete + one mission within 24h | ≥55% | Not measured |
| D1 / D7 / D30 retention | Return within window | 45% / 35% / 20% | Not measured |
| Weekly path completion | ≥60% of assigned missions | ≥45% of active users | Not measured |
| Check-in frequency | Days with a check-in per active week | ≥3.5 | Not measured |
| AI engagement | Messages per active week | ≥8 | Not measured; AI not live |
| Reliable improvement | PHQ-9 drop ≥5 or GAD-7 drop ≥4 at week 4 | ≥40% of completers | Not measured |
| Perceived improvement | Self-report at week 4 | ≥60% | No instrument yet |
| Safety SLA | Red acknowledged within 15 min | ≥95% | Not measured |
| Free-to-paid | Conversion by day 30 | ≥5% at MVP; ≥8% by month 6 | Payments deferred (D-13) |
| Crash-free sessions | Sessions without a crash | ≥99.5% | Not measured |

**Reporting cadence:** daily safety/crashes/activation; weekly funnel/retention/mission completion/incidents; monthly outcomes/conversion/content performance/clinical review. P0-11 owns the pipeline and definitions.

### 5.3 Intake burden and question quality

The current build uses a **nine-step flow containing 16 PHQ-9/GAD-7 items** before the user receives a map. That is too much for a distressed user and conflicts with the PRD’s 90-second onboarding→map→path flow. Random or rushed answers would corrupt the map, risk band, and path. This is now a P0 design decision (D-18), not a cosmetic improvement.

**Proposed flow**

1. **Start (~90 seconds):** age gate, safety check, main concern, impact, life stage/track, available time → provisional map + first mission.
2. **Tune (optional):** full PHQ-9/GAD-7 baseline, goals, faith/language, support preference; skippable/resumable; completed before the first weekly review.
3. **Ongoing:** one mood tap daily with optional fields; short weekly pulse; full instruments at baseline and week four, subject to clinical approval.

**Question-budget rules**

- No more than six required inputs before the first map.
- Safety and item 9 stay upfront; never optional.
- Because the full PHQ-9 is deferred, the upfront safety check must ask directly about self-harm/suicide and immediate safety; the deferred item 9 cannot be the only signal.
- A question must change the next screen, mission, or safety path; otherwise cut/defer it.
- “Not sure” and “prefer not to say” are valid for non-critical items; skipped answers stay unknown.
- The provisional map is labelled non-clinical and replaced by the calibrated map.
- Validated items/scoring cannot be changed without clinical sign-off; PHQ-2/GAD-2 is only a clinically approved triage option, not a silent replacement.

**Acceptance evidence:** median time-to-map <90 seconds; ≤6 core inputs; safety routing 100%; calibration completion/skip rate; drop-off per question; answer consistency; clinical sign-off on flow and wording.

## 6. PRD Phase 2, 3 and 4 scope — not MVP

### 6.1 PRD Phase 2 P0: HeartSpace circles

PRD §17.1 labels this P0 **within Phase 2**, months 4–9. The MVP plan does not build it. If the owner wants it in the initial programme, it needs a separate scope and budget.

Required before launch:
- Anonymous, topic-based, time-boxed cohorts (six to eight weeks).
- Maximum 20 members; trained moderator; clear norms; report/block controls.
- Topics: breakup recovery, quit smoking, burnout, new mothers, grief, exam season.
- Text first; voice notes optional in Phase 3.
- Keyword/classifier monitoring, escalation path, **no direct messages**.
- Acceptance: ≥40% attend three or more sessions; ≥70% feel supported; zero unresolved safety incidents.
- Safety/legal: moderator training, safeguarding, community guidelines, data access, incident review, anonymity/RLS.
- Access rule: guides see only the consented summary (pseudonym, track, concern, intake summary) and never journals, raw AI conversations, or unrelated wellness data.

### 6.2 PRD Phase 2 P0: verified guide marketplace

PRD §17.2 labels this P0 within Phase 2. It includes counsellors, coaches, mediators, faith guides, and peer specialists.

Required before launch:
- Identity, credentials, references, background check, code of conduct.
- Booking, scheduling, payments, 15–20% commission.
- Clinical supervision and incident escalation.
- Ratings, complaints, and removal process.
- Acceptance: 30 verified guides; ≥100 sessions/month; average rating ≥4.5; no-show <5%.
- Legal/regulatory: marketplace terms, practitioner verification, insurance, payments/KYC, supervision, complaints, safeguarding, data-sharing consent.
- **Not a reason to delay the MVP**; it is a separate Phase 2 business with different risks.

### 6.3 Later PRD phases

- Phase 2 P1: cohort programmes, B2B/EAP dashboard, platform work (Yoruba, offline packs, WhatsApp check-ins, referral/rewards, guide console).
- Phase 3: clinical partnerships/telehealth, voice AI, family/support partner, USSD/SMS, Hausa/Igbo, outcomes registry, diaspora.
- Phase 4: Ghana/Kenya, Swahili/Twi, multi-country payments/compliance, guide network/training academy, franchising/licensing, Series A readiness.

These are tracked in `PRD_COVERAGE.md`; they are not part of the initial MVP gate.

## 7. PRD launch checklist — ownership

The PRD §16 checklist includes work that is not only engineering. It must not disappear into a code backlog.

| Area | Checklist item | Owner | Current status |
| --- | --- | --- | --- |
| Product | All P0 UAT; red flow end-to-end; offline check-in/audio on 2GB Android; deletion within 30 days; panic exit both platforms | Engineering + QA | Not met |
| Clinical/safety | Clinical sign-off; crisis directory for Lagos, Abuja, Ibadan, Port Harcourt; 150-prompt suite; runbook/rota | Clinical + Safety Ops + Engineering | Not met; directory needs expansion |
| Legal/compliance | DPIA; NDPA policy/terms/consent; vendor DPAs; app-store disclosures | Legal/Privacy | Not met |
| Operations | Admin roles/audit; support macros and WhatsApp line; payment reconciliation; monitoring/alerts/status page | Ops + Engineering | Not met |
| Go-to-market | Three campus ambassadors; two clinical/NGO partners; landing page/waitlist; 20 launch content pieces; referral mechanic | Growth/Content | Not in engineering plan; track separately |

**Support requirement:** the PRD’s 24-hour WhatsApp support target is not the same as the 15-minute red-risk clinical response. Both need owners. The current app has in-app crisis/privacy help but no WhatsApp support line or support macros.

## 8. PRD inconsistencies and decisions to resolve

These are not hidden omissions; they are places where the PRD conflicts with itself or with the current build. The working resolutions are recorded in [`RESOLVED_BASELINE.md`](RESOLVED_BASELINE.md); this table preserves the original conflict and rationale. The plan uses the safer interpretation and flags the rest.

| # | Conflict | Why it matters | Recommended resolution |
| --- | --- | --- | --- |
| 1 | G6 says 100% red-risk human contact within 15 min; G3/§14.2 say ≥95% | Cannot promise 100% without 24/7 staffed coverage | 100% target in coverage; ≥95% measured floor; all misses incident-reviewed |
| 2 | NFR says Pidgin at launch; FR-47 is P1 | Launch scope and content review cost | Decide: full Pidgin launch (adds content/QA) or Pidgin safety scripts + preference at MVP, full UI P1; owner decision D-17 |
| 3 | PRD 15.2 says 1 FTE safety ops at launch; 08:00–22:00 coverage needs ~2.45 FTE before breaks | Staffing cannot meet the SLA | 3.0 FTE or outsourced partner; owner D-06 |
| 4 | FR-23 says unlock at 60%; current 5/7 is ~71% | Acceptance mismatch | Choose 4/7 (~57%) or 5/7 (71%) and update PRD/tests; clinical/product decision |
| 5 | FR-22 asks for 4–6 micro + reflection + social/peer + human in a seven-day week | Ambiguous/possibly impossible composition | Define exact weekly template (e.g., 4 micro + 1 reflection + 1 social + 1 human) |
| 6 | FR-04 is P0 for guides/circles, but guides/circles are PRD Phase 2 | MVP has no such surfaces | Mark FR-04 as post-MVP-dependent; keep pseudonymity in MVP |
| 7 | FR-46 P1 “talk to a human” vs MVP scope “human callback assisted: Yes” | What is actually promised at MVP | Callback/escalation is P0 via FR-61/62; persistent button/live guide is later |
| 8 | Payments are P1, but the 16-week MVP delivery plan includes a payments phase | Scope/schedule conflict | D-13: defer unless commercial launch requires; add 3–4 weeks if included |
| 9 | Clinical partner timing: §11.3 says Phase 2; §22 lists telehealth Phase 3 | Planning ambiguity | Treat warm handoff as Phase 2 P1/Phase 3; no MVP claim |
| 10 | “Human callback” vs 24/7 emergency service | Risk of overpromising | Clear coverage hours and no-dispatch copy; D-15 |
| 11 | §4.1 G2 says D7 ≥35%; §20 G2 says D7 ≥30% | Beta/launch target ambiguity | Report both; use 30% as the stage-gate floor until the owner resolves it |
| 12 | Intake is described as five minutes, but §13.3 promises onboarding→map→path in under 90 seconds; 16 screener items create question fatigue | Poor data quality and drop-off, especially for distressed users | D-18: 90-second start + optional calibration; clinical sign-off; keep safety/item 9 upfront |

## 9. Verdict

- **The MVP P0 list is now fully traced**, with the current status and the workstream that owns each item.
- **The first planning pass did leave out** PRD §17.1 and §17.2 as post-MVP Phase 2 P0 scope, and did not explicitly cover crisis-adjacent/safeguarding, the weekly 100-conversation AI audit, several NFR/launch-checklist items, or the intake question-burden risk. Those are now recorded here and should be reflected in the plan/roadmap.
- **The app is still not production-ready.** The local demo is real and tested; the backend, encryption, AI, queue, admin, content, and staffed safety services are not.
- **Nothing in this document authorises implementation.** `OWNER_DECISIONS.md` remains the approval gate.

## 10. Documents that must stay aligned

- `PHASE_2_ENGINEERING_PLAN.md` — implementation detail and P0 workstreams.
- `P0_IMPLEMENTATION_ROADMAP.md` — order, dependencies, gates, staffing.
- `RESOLVED_BASELINE.md` — the chosen defaults for the 18 owner decisions and PRD conflicts.
- `OWNER_DECISIONS.md` — signature record, including scope and PRD-conflict decisions.
- `PRD_COVERAGE.md` — requirement tracker; FR-23, FR-22, FR-63, FR-10 and device statements were corrected to match this review.
- `AUDIT_REPORT.md` — dated snapshot; not a substitute for this traceability.

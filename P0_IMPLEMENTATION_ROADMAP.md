# P0 implementation roadmap

**Status:** Proposed — execution blocked until `OWNER_DECISIONS.md` is approved  
**Date:** 3 December 2026  
**Source plan:** `PHASE_2_ENGINEERING_PLAN.md`  
**Architecture:** `ARCHITECTURE_DECISION.md`  
**PRD:** v1.0, 13 November 2026

## 1. Planning assumptions

This roadmap is a dependency-ordered plan, not a delivery promise. It assumes:

- The owner retains the Flutter client.
- Two Flutter engineers, one full-stack TypeScript engineer, 0.5 product designer, one content lead, clinical advisor at 10 days/month, legal/privacy support, and 3 FTE safety operations at launch for 08:00–22:00 WAT coverage.
- Supabase managed hosting in an approved region, or a self-hosted equivalent if legal requires it.
- Clinical content production starts in parallel with engineering.
- No production user data is used before the DPIA, RLS, encryption, and clinical/safety gates.
- Estimates are in engineer-weeks (ew) and include implementation and tests, but not vendor procurement, clinical review, or legal time.

**Calendar target:** 14–16 weeks from approvals under the stated staffing.  
**If one Flutter engineer:** expect 20–24 weeks.  
**If the client is migrated to React Native:** add 12–18 ew before parity.

## 2. Priority rules

| Priority | Meaning | Rule |
| --- | --- | --- |
| P0-A | Launch blocker, security/safety critical, or on the critical path | Must be complete and evidenced before G1 |
| P0-B | Required for a safe beta/launch but can follow P0-A | Must be complete before G2/G3 |
| P1 | Valuable, not required for the P0 gate | Scheduled after the P0 launch decision |

The owner’s eleven areas are all P0. The ranking below combines dependency order with harm if omitted.

### 2.1 Scope boundary

This roadmap covers the **PRD MVP only**. The PRD’s own Phase 2 P0 items — HeartSpace circles and the verified guide marketplace — are a separate post-MVP programme with moderator, verification, payments, clinical supervision, and legal work. They are tracked in `PRD_TRACEABILITY.md` and are not in this 14–16 week plan.

## 3. Dependency graph

```mermaid
flowchart TD
  D[Owner decisions + clinical/legal readiness] --> P01[P0-01 Backend foundation]
  P01 --> P02[P0-02 Auth + consent + session]
  P01 --> P03[P0-03 RLS + isolation]
  P02 --> P03
  P01 --> P04[P0-04 Encryption + keys + deletion]
  P03 --> P04
  P01 --> P06[P0-06 Risk queue + clinical review]
  P03 --> P05[P0-05 AI orchestration + safety]
  P04 --> P05
  P06 --> P05
  P06 --> P07[P0-07 Human callback + escalation]
  P01 --> P08[P0-08 Admin/CMS]
  P06 --> P08
  P08 --> P09[P0-09 Clinical content library]
  P08 --> P10[P0-10 Flags + kill switches]
  P08 --> P11[P0-11 Analytics + safety monitoring]
  P09 --> G1[G1 Build gate]
  P05 --> G1
  P07 --> G1
  P10 --> G1
  P11 --> G1
  P02 --> G1
  P03 --> G1
  P04 --> G1
  P01 --> G1
```

P0-04 can run in parallel with P0-02/03 after the schema is stable. P0-09 content production can start before the CMS is finished, but publication waits for the CMS gate. P0-10 and P0-11 depend on the admin foundation and can overlap. The low-burden intake (6.7/D-18) runs alongside P0-02/P0-09 after the clinical/design sign-off; it is not on the critical path but is a G1 acceptance item.

## 4. Workstream ranking

| Rank | Workstream | Priority | Effort | Depends on | Why this rank |
| ---: | --- | --- | ---: | --- | --- |
| 1 | P0-01 Backend, database, environments, platform | P0-A | 4–6 ew | Decisions, credentials, staffing | Nothing production-grade can be built without it |
| 2 | P0-02 Anonymous auth, consent, account, session | P0-A | 3–4 ew | P0-01 | Identity and consent are prerequisites for private data |
| 3 | P0-03 RLS and user isolation | P0-A | 2–3 ew | P0-01, P0-02 | Cross-user exposure is a severe privacy breach |
| 4 | P0-06 Risk detection and human-review queue | P0-A | 3–4 ew + ops | P0-03, clinical scripts | Safety incidents need a destination before AI is enabled |
| 5 | P0-07 Human callback and escalation | P0-A | 2–3 ew + ops | P0-06, staffing, telephony | The current “Talk to a human” is not a service |
| 6 | P0-04 Journal encryption, key management, deletion/export | P0-A | 3–5 ew | P0-02, P0-03, encryption decision | Highest-sensitivity data is currently plaintext |
| 7 | P0-05 AI orchestration and safety | P0-A | 5–7 ew | P0-03, P0-04, P0-06, vendor/DPA | AI must not launch before queue, red rules, and adversarial tests |
| 8 | P0-08 Admin console, CMS, operations | P0-A | 4–6 ew | P0-01, P0-03, P0-06 | Required to operate queue, content, flags, and audit |
| 9 | P0-09 Clinical content and review | P0-A | 3–4 ew + content production | P0-08, clinical/cultural reviewers | 28 hardcoded items are not the vetted library |
| 10 | P0-10 Feature flags and kill switches | P0-A | 1–2 ew | P0-01, P0-08 | Needed to disable AI/callback/payments safely |
| 11 | P0-11 Analytics and safety monitoring | P0-A | 3–4 ew | P0-01, P0-03, P0-06, P0-08 | Required for safety SLAs and launch metrics |

### 4.1 Supporting work ranked alongside

| Work | Priority | Effort | Depends on |
| --- | --- | ---: | --- |
| Encrypted local database and offline sync | P0-B | 3–4 ew | P0-01, P0-02, P0-04 |
| OS notifications and quiet hours | P0-B | 2–3 ew | P0-01, P0-10, platform permissions |
| Android/iOS release hardening and device QA | P0-A/B | 2–3 ew + device lab | P0-01, iOS/macOS capacity |
| Accessibility/device regression | P0-B | 1–2 ew | Client changes |
| Low-burden intake and provisional map | P0-A | 2–3 ew + design/clinical | D-18, P0-02, P0-09, P0-11 |
| Penetration test and remediation | P0-A | 2–4 ew external | P0-01–04, staging |
| DPIA/NDPA/legal review | P0-A | external | Data map, vendors |
| Clinical/UAT and safety drills | P0-A | 2–3 ew | P0-06, P0-07, P0-09 |
| In-app help, WhatsApp support line, 24-hour response | P0-B | 1–2 ew + ops | P0-01, support staffing, macros |
| PRD post-MVP Phase 2 P0 (circles, guide marketplace) | Post-MVP | separate programme | MVP launch, moderation/legal/clinical readiness |
| PDF export, intake retake, full Pidgin, payments | P1 | 4–8 ew | After P0 gate |

## 5. Milestones and exit criteria

### M0 — Approval and readiness (week 0–1)

**Goal:** make the build legal, clinically supervised, and technically directed before writing production code.

- Owner signs `OWNER_DECISIONS.md` for architecture, region, identity, encryption, AI vendor, safety staffing, admin, analytics, iOS, MVP scope boundary, Pidgin launch scope, and the low-burden intake.
- Owner/clinical lead sign the working resolutions in `RESOLVED_BASELINE.md`: 100% vs ≥95% red-risk SLA, 60% vs 5/7 unlock, weekly path composition, payments in MVP, and five-minute intake vs 90-second first value.
- Clinical advisor contracted; cultural/lived-experience reviewers identified; named safeguarding lead agreed.
- DPIA started; data map and subprocessor list drafted.
- Supabase staging/production plan approved; region approved by legal.
- Safety coverage and staffing budget approved.
- Content audit and production plan approved.
- Repo hygiene: no secrets in git; environment variables documented; branch protection and review rules set.
- iOS/macOS CI capacity confirmed.

**Exit evidence:** signed decision record, clinical contract, DPIA kickoff, approved region, staffing plan, RACI.

**Do not start:** production data, AI vendor calls with user text, callback operations, or content publication.

### M1 — Backend foundation (weeks 1–4)

**Goal:** a real, isolated backend with auth, schema, RLS, CI, and a staging app.

- Create staging/production Supabase projects and secrets.
- Add schema/migrations for profiles, consent, intake, assessments, maps, paths, missions, check-ins, journals, risk, content, flags, analytics, audit.
- Enable RLS and add pgTAP isolation tests.
- Wire anonymous auth and a repository/sync boundary in Flutter.
- Add Android release network permission, backup restrictions, and iOS scaffold.
- Add CI gates: format, analyze, tests, SQL lint/RLS, secret scan, dependency scan.
- Stand up backups, logs, uptime, and a restore drill plan.

**Exit evidence:** migrations apply; RLS matrix passes; Flutter staging app signs in anonymously; CI blocks failures; backup restore rehearsed; no service-role key in client.

### M2 — Privacy and data controls (weeks 3–6)

**Goal:** make sensitive data safe at rest and deletable.

- Implement encryption model, KMS/key wrapping, ciphertext columns, key versions.
- Replace sensitive `shared_preferences` with encrypted local DB; remove plaintext keys.
- Add server consent records, account deletion, export, and confirmation.
- Add session security: PIN/biometric unlock, attempt limits, app-switcher redaction.
- Add privacy-safe logging and Sentry scrubbing.
- Implement the approved low-burden intake (D-18): 5–6 core inputs, provisional map + first mission, optional full calibration before the first weekly review; instrument time-to-map, drop-off, and skip rate.
- Add encryption/key-rotation/deletion tests.

**Exit evidence:** database inspection shows ciphertext; local files show no plaintext; deletion removes server/local data and keys; export works with verified session; security review signs off; intake median time-to-map is under 90 seconds and safety remains 100%.

### M3 — Safety operations and AI (weeks 5–9)

**Goal:** a staffed risk path and a bounded AI companion, or AI disabled.

- Build risk events, queue, assignment, SLA, immutable audit, and clinical review.
- Build callback request, queue, telephony/WhatsApp, missed-response ladder, and rota.
- Document tiers/scripts with clinical advisor and safeguarding lead; run red/amber/crisis-adjacent drills.
- Build AI orchestration, safety gateway, prompt registry, retrieval, output checks, fallback, and kill switch.
- Run the 150-prompt adversarial suite; fix findings; start the weekly 100-sampled-conversation audit and model/prompt sign-off process.
- Add 24-hour re-check jobs and weekly red/amber review reports.

**Exit evidence:** red drill acknowledged within 15 minutes during coverage; amber ticket/re-check works; 150-prompt suite passes; AI kill switch blocks server requests; no harmful outputs; queue audit is immutable.

### M4 — Admin, content, flags, analytics (weeks 7–11)

**Goal:** operators can run the product safely and measure it.

- Deploy Next.js admin with MFA/SSO, RBAC, audit.
- Build risk queue, CMS, flags, and dashboards.
- Approve 40–60 content items with clinical/cultural/lived-experience sign-off.
- Add audio downloads, faith/language filters, Pidgin review.
- Add first-party event pipeline, taxonomy, validation, dashboards, and reports.
- Add OS notifications and quiet hours.
- Verify the crisis directory for the PRD launch set — Lagos, Abuja, Ibadan, Port Harcourt — including hospitals/clinics, offline and versioned.
- Launch in-app help, support macros, and a monitored WhatsApp support channel with a 24-hour response target.
- Measure cold start, mission load on 3G, onboarding→map→path time, app size, and daily data cost on production-like builds.

**Exit evidence:** role matrix passes; content cannot publish without sign-off; flags propagate and are audited; dashboards match source; notifications respect quiet hours/two-per-day; content is approved and offline-capable; directory coverage is documented; support test tickets are answered within 24 hours; NFR measurements are recorded.

### M5 — Hardening and beta (weeks 10–14)

**Goal:** prove the system with synthetic/closed-beta users and independent review.

- Run integration/E2E across Flutter, Supabase, AI, queue, callback, admin.
- Complete penetration test; close critical/high findings.
- Complete DPIA/NDPA review; sign DPAs.
- Run load tests at 25k/2k target; optimize queries/pooling.
- Run 2GB Android, 3G, iOS, TalkBack/VoiceOver, notification, quick-exit tests.
- Verify NFR targets: cold start <3s, mission load <1.5s on 3G, onboarding→map→path <90s, initial download <30MB, daily data <2MB, 99.5% availability evidence, and AI p50 first-token <3s.
- Run the intake usability test: time-to-map, question drop-off, skip rate, answer consistency, calibration completion, and clinical review of any random-answer risk.
- Run backup restore, key rotation, vendor outage, and queue outage drills.
- Closed beta with 100 users; two iteration sprints; safety review; first weekly 100-conversation AI audit evidence.

**Exit evidence:** G1 evidence complete; G2 metrics; zero unresolved red incidents; critical vulnerabilities closed; DPIA signed; device QA pass.

### M6 — Launch readiness (weeks 14–16)

**Goal:** controlled public launch.

- UAT sign-off against all P0 acceptance criteria.
- On-call rota, escalation tree, status page, incident runbook live.
- App-store disclosures and privacy policy published; DPIA, NDPA policies, and vendor DPAs signed.
- Clinical advisor signs intake, screeners, risk scripts, content, and marketing claims; safeguarding lead confirmed.
- Support macros and WhatsApp line live with a 24-hour response target.
- Crisis directory verified for Lagos, Abuja, Ibadan, and Port Harcourt.
- Feature flags set to safe launch values (AI/callback/payments only if gates passed).
- Launch monitoring and daily safety review for the first two weeks.
- Non-engineering launch checklist owners confirmed: campus ambassadors, clinical/NGO partners, landing page/waitlist, 20 content pieces, referral mechanic.

**Exit evidence:** G3 gate; no unresolved critical risks; safety SLA measured; rollback plan rehearsed; support and directory evidence attached.

## 6. Critical path

The longest chain is:

**Decisions/clinical readiness → P0-01 backend → P0-02/03 auth/RLS → P0-06 queue → P0-07 callback → P0-05 AI safety → G1**

P0-09 content runs in parallel but can block G1 if clinical review starts late. P0-04 encryption can overlap with P0-02/03 but must finish before journal sync and AI message storage. P0-08 admin is required before content publication and flag operation.

**If any of these slip, G1 slips:** clinical advisor contract, region/DPIA approval, safety staffing, iOS/macOS capacity, AI vendor DPA, content production.

## 7. First 10 working days after approval

Only after the required decisions are signed:

1. Create the decision record and RACI; assign owners.
2. Contract clinical advisor; schedule DPIA kickoff; confirm cultural/lived-experience reviewers.
3. Provision staging only (not production data); configure secrets and access.
4. Add schema/migrations and the first RLS tests; make CI fail on violations.
5. Wire anonymous auth and a repository/sync skeleton in Flutter.
6. Add Android release network permission and backup restrictions; scaffold iOS/macOS CI.
7. Replace sensitive local storage with an encrypted-DB spike; do not migrate production data.
8. Shortlist AI vendor/telephony/KMS/paging with DPA requirements.
9. Draft risk tiers, callback SLA, and content audit with clinical advisor.
10. Prototype the 90-second intake with 5–8 users; review time-to-map, drop-off, and safety with clinical/design.
11. Stand up the admin skeleton and audit log.

**Not in the first 10 days:** public beta, production data, AI enabled for users, callback promises, content publication, or payment work.

## 8. Gate evidence checklist

### G0 — Readiness

- [ ] Architecture decision signed
- [ ] Data-residency/legal decision signed
- [ ] Identity/FR-01 decision signed
- [ ] Encryption decision signed
- [ ] AI vendor/DPA approved
- [ ] Safety coverage/staffing approved
- [ ] Clinical advisor and named safeguarding lead contracted/confirmed
- [ ] DPIA started
- [ ] Content plan approved
- [ ] iOS/macOS capacity confirmed
- [ ] MVP scope boundary approved: PRD Phase 2 circles/guides are post-MVP
- [ ] Pidgin launch scope and 60% vs 5/7 path rule approved
- [ ] 100% vs ≥95% red-risk SLA interpretation approved

### G1 — Build

- [ ] All P0 workstreams implemented
- [ ] RLS/security tests pass
- [ ] Encryption/key management review passed
- [ ] 150-prompt adversarial suite passes
- [ ] Red/amber end-to-end drills pass
- [ ] Callback rota and 15-minute target proven
- [ ] 40–60 content items approved
- [ ] Admin roles/audit tested
- [ ] Backup restore and key rotation drills pass
- [ ] No critical/high security findings open
- [ ] OWASP MASVS L1 review and penetration test complete
- [ ] Cold start, 3G mission load, 90-second onboarding flow, app size, and data cost measured
- [ ] Low-burden intake accepted: ≤6 core inputs before first map, median time-to-map <90s, direct safety question with 100% routing, calibration skippable/resumable
- [ ] Offline check-in and audio verified on a 2GB Android device
- [ ] DPIA signed

### G2 — Closed beta

- [ ] 100 beta users
- [ ] Intake completion ≥70%; median time-to-map <90s; calibration completion and skip rate reported
- [ ] D1/D7/D30 reported; D7 meets the stage-gate floor of ≥30% (product goal ≥35%)
- [ ] Mission completion ≥50%
- [ ] Weekly path completion and check-in frequency reported against PRD targets
- [ ] Reliable and perceived improvement reported once enough week-4 completers exist
- [ ] Zero unresolved red incidents
- [ ] Safety SLA measured
- [ ] Crash-free sessions ≥99.5%
- [ ] 2GB Android/3G/iOS/accessibility QA passed
- [ ] No P0 regression

### G3 — Public launch

- [ ] Activation ≥55%
- [ ] D30 ≥20%, weekly path completion ≥45%, check-in frequency ≥3.5 reported
- [ ] Reliable improvement ≥40% and perceived improvement ≥60% tracked; clinical sign-off on definitions
- [ ] Safety SLA ≥95% measured, with a 100% in-coverage acknowledgement target and every miss incident-reviewed
- [ ] Pen test criticals closed
- [ ] On-call rota live
- [ ] Store disclosures/privacy policy approved
- [ ] Clinical sign-off on all user-facing safety content
- [ ] Crisis directory verified for Lagos, Abuja, Ibadan, and Port Harcourt
- [ ] Support macros, WhatsApp line, and 24-hour response evidence live
- [ ] Monitoring, alerts, and status page live
- [ ] Launch flags set to safe values

## 9. Staffing and budget notes

| Role | Minimum | Why |
| --- | --- | --- |
| Flutter engineer | 2 | Client security, sync, notifications, accessibility |
| Full-stack TypeScript engineer | 1 | Supabase functions, admin, AI orchestration |
| Product designer | 0.5 | Safety flows, admin usability, accessibility |
| Clinical advisor | 10 days/month | Screeners, scripts, content, incidents |
| Cultural/lived-experience reviewers | Contract | Content and Pidgin parity |
| Content lead | 1 | 40–60 items, audio, review workflow |
| Safety operations | 3 FTE at launch | 08:00–22:00 WAT coverage (98 hours/week), callback, escalation |
| Legal/privacy | Contract | DPIA, NDPA, DPAs, policies |
| Security reviewer/pen tester | Contract | RLS, crypto, mobile, admin |

**Vendor budget categories:** Supabase, KMS, LLM API, telephony/WhatsApp, paging/on-call, Sentry/monitoring, audio production, app-store/macOS CI. No vendor is approved by this document.

## 10. Stop conditions and change control

Stop and escalate if:

- clinical advisor, DPIA, or safety staffing is missing;
- data residency is unresolved but production data is proposed;
- a critical security finding is open;
- RLS tests fail;
- plaintext journals or AI bodies are found in production storage/logs;
- the red/amber drill fails;
- AI adversarial suite fails;
- content is published without sign-off;
- the client migration is proposed mid-P0 without a new decision.

Any scope change that adds a P0-adjacent feature must state its effect on the critical path and gate evidence.

## 11. Approval

| Field | Value |
| --- | --- |
| Roadmap approved by | ____________________ |
| Date | ____________________ |
| Staffing/budget approved | ____________________ |
| Clinical advisor | ____________________ |
| Safety operations owner | ____________________ |
| Conditions | ____________________ |

**No implementation starts from this roadmap alone.** The owner decisions and clinical/legal readiness conditions must be approved first.

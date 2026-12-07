# Resolved planning baseline

**Status:** Working baseline — product/engineering choices are resolved; external signatures, appointments, and funding are still required  
**Date:** 3 December 2026  
**Purpose:** turn the open owner decisions and PRD contradictions into one default plan so the team is not blocked by ambiguity  
**Important:** this is not an owner signature, a clinical approval, a legal opinion, or authorisation to collect production data.

## 1. Product resolution

Ìwòsàn is a **private, culturally rooted, stepped-care wellness companion** for Nigerian adults 18+.

The MVP is:

- Anonymous-first onboarding, 18+ gate, consent, and a low-burden intake.
- A provisional Wellness Map, followed by a calibrated map.
- A four-week path, daily check-ins, weekly review, journal, and bounded companion.
- Static crisis resources, emergency-contact actions, a risk queue, and a staffed callback path during defined coverage.
- First-party analytics, admin/CMS, flags, and safety reporting.

It is not a therapist, diagnosis engine, 24/7 emergency service, open social network, or guide marketplace.

**MVP boundary:** PRD Phase 2 P0 capabilities — HeartSpace circles and the verified guide marketplace — are a separate post-MVP programme. They are not in this build and must not be presented as delivered.

## 2. Decision baseline

Legend:

- **Resolved** — product/engineering default; can be overridden only by an explicit owner decision.
- **Conditional** — choice is made, but an external approval, appointment, capacity, or procurement gate is required.
- **External gate** — cannot be completed by planning; must be evidenced before the relevant launch gate.

| ID | Decision | Resolved baseline | Status |
| --- | --- | --- | --- |
| D-01 | Client architecture | Retain Flutter; no React Native migration in P0 | Resolved |
| D-02 | Backend and data residency | Managed Supabase in a counsel-approved region; planning default EU/Frankfurt, with Nigeria self-host if legal requires residency. No production data until approved | Conditional — legal/DPIA |
| D-03 | Identity and FR-01 | Anonymous-first; verified phone/email optional for callback, recovery, or multi-device. Record as a documented FR-01 deviation | Conditional — legal/clinical copy |
| D-04 | Journal encryption | Server-side KMS envelope encryption (AES-256-GCM, per-user key, ciphertext only); not zero-knowledge | Conditional — security review |
| D-05 | AI vendor and posture | Vendor-agnostic zero-retention/ no-training DPA; server-side orchestration only; AI off until G1 evidence | Conditional — DPA/procurement |
| D-06 | Safety operations | 3.0 FTE for 08:00–22:00 WAT, seven days, plus clinical on-call; out-of-hours static crisis only | Conditional — funding/recruiting |
| D-07 | Callback channel | Masked business telephony with approved WhatsApp fallback; minimal encrypted contact; no personal numbers | Resolved |
| D-08 | Admin/CMS | Separate Next.js/TypeScript console with SSO/MFA, RBAC, and immutable audit | Resolved |
| D-09 | Analytics | First-party, enum-only event pipeline; no ad SDKs or free text | Resolved |
| D-10 | Retention/deletion | AI bodies 90 days unless saved; risk/audit records per legal advice (PRD proposes 7 years); analytics aggregated after 24 months; 30-day server deletion commitment | Conditional — legal review |
| D-11 | Clinical/content governance | Licensed clinical advisor, cultural advisor, lived-experience reviewer, and named safeguarding lead; content review board | Conditional — appointments |
| D-12 | iOS/platform | macOS CI + TestFlight before public launch; Android-only closed beta allowed with explicit messaging | Conditional — macOS capacity |
| D-13 | Payments | Defer P1 payments; not a P0 launch gate | Resolved |
| D-14 | Budget | Approve the named vendor/security/operations categories; funded envelope required before M1 | External gate — finance |
| D-15 | Emergency/clinical claims | No dispatch, 24/7, therapist, diagnosis, or guaranteed-response claims; coverage hours shown | Resolved |
| D-16 | MVP vs PRD Phase 2 | MVP only; circles and guide marketplace are post-MVP P0 within PRD Phase 2 | Resolved |
| D-17 | PRD conflicts | Resolved in §3 below | Resolved/conditional |
| D-18 | Intake burden | 90-second start + provisional map + optional full calibration; safety stays upfront | Resolved; clinical sign-off required |

## 3. PRD conflict resolutions

| # | Conflict | Resolution | Consequence |
| --- | --- | --- | --- |
| 1 | G6 says 100% of red-risk events reach a human within 15 minutes; G3/§14.2 say ≥95% | **100% is the in-coverage operational target; ≥95% is the measured launch floor**; every miss is incident-reviewed | No 100% promise outside coverage |
| 2 | NFR says Pidgin at launch; FR-47 is P1 | **Pidgin core UX + safety scripts at launch; full content library P1** | Documented partial NFR; native-speaker review required |
| 3 | PRD 1 FTE safety at launch vs 98 coverage hours/week | **3.0 FTE + clinical on-call**; out-of-hours static resources | Staffing budget and recruiting required |
| 4 | FR-23 says 60% unlock; current 5/7 is ~71% | **4/7 (~57%) plus weekly review**; update tests and copy | Current app rule must change or be approved as a deviation |
| 5 | Five-minute intake vs onboarding→map→path under 90 seconds | **90-second start + optional calibration** (D-18) | Start flow ≤6 inputs; full PHQ-9/GAD-7 before first weekly review |
| 6 | FR-22 wants 4–6 micro + reflection + social + human in a seven-day week | **4 micro + 1 reflection + 1 social/peer day + 1 human-option day = 7 days** | Content/path template fixed |
| 7 | FR-04 is P0 for guides/circles, but guides/circles are PRD Phase 2 | **FR-04 is post-MVP-dependent; MVP remains pseudonymous with no guide/circle surfaces** | No false claim of guide privacy controls |
| 8 | FR-46 persistent “talk to a human” is P1; MVP scope includes assisted callback | **Callback/escalation is P0 through FR-61/62; the persistent button is labelled only when staffed** | No live-human claim before rota |
| 9 | Payments are P1 but the MVP delivery plan includes a payments phase | **Defer payments (D-13)**; add 3–4 weeks if the owner later includes them | Commercial launch not blocked by payments |
| 10 | Telehealth partner by Phase 2 vs Phase 3 dependency | **Warm handoff/partner directory is Phase 2 P1; formal telehealth/clinical integration is Phase 3** | No MVP telehealth claim |
| 11 | §4.1 G2 says D7 ≥35%; §20 G2 says D7 ≥30% | **30% is the closed-beta stage-gate floor; 35% is the public-launch product target** | Report both; do not conflate |
| 12 | “Human callback” vs a 24/7 emergency service | **Defined coverage hours + static out-of-hours resources; no dispatch** | Copy and operations must match D-06/D-15 |
| 13 | PRD says five-minute intake; build intro says five minutes; 16 screener items | **Question budget and two-stage intake** (D-18) | Safety question stays upfront; validated items unchanged |

## 4. What is still genuinely unresolved

These are not product ambiguities. They are external prerequisites that planning cannot invent:

| Prerequisite | Owner | Blocks |
| --- | --- | --- |
| Clinical advisor and safeguarding lead appointments | Owner/Clinical | G0, content, risk scripts, AI safety |
| DPIA, NDPA review, data-region approval, vendor DPAs | Legal/Privacy | Production data, G1/G3 |
| Safety staffing funding and recruitment | Owner/Operations/Finance | Callback, queue, G1/G3 |
| AI vendor selection and DPA | Product/Legal/Engineering | AI enablement |
| Funded budget envelope | Owner/Finance | M1 procurement |
| macOS/TestFlight capacity | Engineering/Finance | iOS public launch |
| Supabase staging/production credentials and region | Engineering | M1 |
| 40–60 approved content items and audio | Content/Clinical | G1 |
| Penetration test and independent security review | Security vendor | G1/G3 |
| 5–8 user intake prototype | Design/Research | D-18 acceptance evidence |

## 5. What can proceed now

With this baseline, these are the only safe next actions **before** production implementation:

1. Owner signs the blocking decisions in `OWNER_DECISIONS.md`.
2. Clinical advisor and safeguarding lead are appointed.
3. Legal/privacy starts the DPIA and region/DPA review.
4. Design prototypes the 90-second intake with 5–8 users.
5. Engineering prepares the staging project plan, schema, and RLS tests; no production data.

## 6. What still does not start

- No production user data.
- No AI processing of user text.
- No staffed-callback claim.
- No unapproved content publication.
- No payments implementation.
- No React Native migration.
- No PRD Phase 2 circles/guide marketplace work.

## 7. Approval

This baseline is the proposed default, not a signed approval. The signature record remains `OWNER_DECISIONS.md`.

| Field | Value |
| --- | --- |
| Baseline approved by | ____________________ |
| Date | ____________________ |
| Conditions | ____________________ |
| Clinical advisor | ____________________ |
| Legal/privacy | ____________________ |
| Safety operations | ____________________ |

**Until the blocking decisions are signed, implementation and production data remain blocked.**

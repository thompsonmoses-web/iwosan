# Therapist Pilot Playbook

**Status:** Planning and verification checklist. **Not a live clinical service.**
No therapist is listed, bookable or contactable through the app in this build.
D-19–D-23 in [`OWNER_DECISIONS.md`](OWNER_DECISIONS.md) remain unsigned. This
document describes the smallest responsible pilot; it is not legal, regulatory or
clinical advice.

The public **For therapists** page and its application route are implemented. The
button is disabled until the owner supplies a secure form URL or enquiry email;
see [`DEPLOYMENT.md`](DEPLOYMENT.md). It does not store applications or create a
therapist account.

## 1. Pilot shape

Start with one supervised, invitation-only pilot rather than an open directory.

| Item | Pilot target |
| --- | --- |
| Clinical partner | One named Nigerian clinic, hospital or clinical practice |
| Therapists | 2–3 licensed therapists, verified by the clinical partner |
| Users | 10–20 invited adults, with informed consent and a safety route |
| Duration | 8–12 weeks, then a safety and learning review |
| Session type | Scheduled 1:1 video, audio fallback, no recording by default |
| Matching | Manual or requested; no instant/random matching |
| Payment | Partner-funded/free for the pilot, or a clearly disclosed fixed price |
| Hours | Limited, staffed hours; no unattended after-hours service |
| Emergency cover | A named responder and an agreed escalation rota |

The pilot must be small enough for the clinical partner to know every therapist
and review every safety incident.

## 2. Roles and accountable owners

| Role | Responsibility |
| --- | --- |
| Clinical lead | Clinical governance, scope of practice, supervision, incident review |
| Verification officer | Licence, identity, insurance and reference checks; approval record |
| Safety responder | Staffed escalation route during pilot hours; incident log |
| Therapist supervisor | Regular supervision and case escalation for therapists |
| Data protection lead | DPIA, retention, consent, vendor DPAs, access reviews |
| Product/operations owner | Scheduling, communications, test calls, rollback |
| Legal counsel | Therapist agreement, user terms, privacy notice, complaints route |

One person may hold more than one role in a tiny pilot, but the **clinical** and
**safety** responsibilities must have a named, reachable human.

## 3. Therapist verification checklist

Every item must be complete before a profile can be shown to users.

| Check | Evidence | Decision |
| --- | --- | --- |
| Identity | Government-issued ID plus a live identity check | Match the name on the licence |
| Licence/registration | Current registration with the relevant Nigerian statutory regulator or professional body, confirmed by the clinical partner | Active and in good standing |
| Scope of practice | Written scope; confirmed against the pilot's accepted concerns | Approved scope recorded |
| Indemnity insurance | Current professional indemnity cover | Coverage matches pilot activity |
| References | Two professional references, contacted directly | No unresolved concerns |
| Supervision | Named supervisor and agreed frequency | Supervision agreement signed |
| Safeguarding | Safeguarding and crisis-protocol briefing; scenario check | Passed |
| Data protection | Confidentiality, recording, retention and incident briefing | Agreement signed |
| Disciplinary history | Self-declaration plus verification where available | Reviewed by clinical lead |
| Test call | Video, audio fallback, waiting room, crisis button and connection check | Passed |
| Profile review | Real name, credentials, languages, focus, faith lens (optional), price and availability | Approved by clinical lead |

**Decision states:** `pending`, `approved`, `conditional`, `declined`,
`suspended`. Record the decision, reviewer, date and next review date. A
`conditional` approval must state the exact condition and expiry.

Do not collect licence or identity documents in ordinary email. Use a secure
upload route with access control and a retention date.

## 4. Therapist agreement outline

The signed agreement should cover:

- scope of practice and the concerns the therapist may accept;
- session type, length, price and cancellation rules;
- no recording by default; any recording requires separate explicit consent;
- no off-platform contact with pilot users;
- crisis and emergency protocol, including the in-session crisis button;
- duty to report incidents and near misses within the agreed window;
- supervision attendance and case-escalation expectations;
- confidentiality, data protection, retention and deletion;
- conflicts of interest and outside work that could affect the pilot;
- complaint and suspension process;
- termination, wind-down and user-transition arrangements;
- no claim of emergency, diagnosis or medication service.

## 5. User journey

1. **Consent and age gate.** The user completes the existing adult gate and
   privacy/safety consent. No real name is required for the user's display name.
2. **Check-in and intake.** The user can start with the current intake and be
   shown the therapist option only after the safety route and scope are clear.
3. **Request an intro.** The user chooses focus, language, faith lens and
   availability. The request is reviewed by a human; it is not an instant match.
4. **Match and schedule.** A named therapist accepts or declines. The user gets
   a proposed time and clear instructions; no fake availability.
5. **Waiting room.** The user sees the therapist's verified name, the session
   time, the audio fallback and the crisis route.
6. **Session.** Scheduled 1:1 video or audio. No recording by default. The
   therapist can end the session if safety requires it.
7. **Aftercare.** A short feedback form, a safety check and the next-step card.
   A complaint route is visible and staffed.
8. **Incident review.** Every crisis, safeguarding event or near miss is logged
   and reviewed by the clinical lead.

Users may use a pseudonym. Therapists must use a verified real name and
credentials. A private clinical identity and emergency contact may be required
for duty of care; explain why and keep it access-controlled.

## 6. Safety protocol

- The service is **not** an emergency line. The crisis screen and local
  emergency numbers remain one tap away.
- A staffed responder covers pilot hours. Outside those hours, the app says the
  service is closed and shows the crisis route.
- The therapist has an in-session crisis button and a written escalation script.
- The user can leave a session at any time. A follow-up safety check is offered
  after a red/urgent event.
- Record only what is necessary. Do not record sessions by default.
- Log incidents with date, people involved, action taken, outcome and reviewer.
  Keep clinical details in the secure clinical record, not in analytics.
- Suspend a therapist immediately if there is a credible safety concern; review
  before any return.

## 7. Data protection and technology gates

Before any live session:

- Complete a DPIA covering therapy requests, clinical notes, crisis events,
  identity documents and vendor transfers.
- Use authenticated accounts with role separation: user, therapist, reviewer,
  clinical lead, administrator. No role in editable client metadata.
- Enforce row-level security and deny-by-default access. Test user A vs user B,
  therapist vs therapist, and admin boundaries.
- Store identity and licence documents in a private, encrypted bucket with
  short-lived access and an audit trail. Do not put them in the app's local
  storage.
- Choose a video vendor with a signed DPA, an appropriate data region, waiting
  rooms, audio fallback, no default recording and a documented retention setting.
- Add booking, cancellation, reminder and payment records only when the clinical
  and legal route is ready.
- Keep analytics free of free text, clinical notes, names and crisis details.
- Define retention and deletion for applications, verification documents,
  session records, incident logs and complaints.
- Provide export/delete for the user's own data.

## 8. Go-live gates

The pilot cannot open until all of these are true:

- [ ] D-19–D-23 signed by the owner.
- [ ] Named clinical partner and signed clinical governance agreement.
- [ ] Therapist agreement and user terms reviewed by Nigerian counsel.
- [ ] DPIA approved; privacy notice and retention schedule published.
- [ ] Video vendor DPA signed; data region and recording settings confirmed.
- [ ] Backend/auth/roles/RLS and secure document storage tested.
- [ ] 2–3 therapists fully verified and approved.
- [ ] Staffed safety rota, escalation numbers and incident log ready.
- [ ] Test calls and a safety drill completed on Android and iOS.
- [ ] 10–20 users invited; consent and safety route explained.
- [ ] Rollback and service-closure plan agreed.
- [ ] Weekly safety and learning review scheduled.

## 9. Pilot measures

Track only what helps safety and care:

- time to human acknowledgement for urgent events;
- incident and near-miss count, with review completion;
- session completion and no-show rate;
- time from request to first offered slot;
- therapist verification completeness and expiry;
- user feedback and complaints, with themes;
- whether users understood the limits and the crisis route.

Do not turn these into marketing claims or a public “best-in-class” statement.
The pilot is evidence-gathering, not proof of clinical effectiveness.

## 10. What not to do

- Do not open a self-serve therapist directory.
- Do not show fake therapists, fake availability or scripted “live” sessions.
- Do not use an AI therapist or an AI-generated clinical answer.
- Do not record sessions by default.
- Do not take payment before verification, consent and the cancellation route are
  clear.
- Do not promise emergency response, diagnosis, medication or a cure.
- Do not launch with more therapists or users than the clinical partner can
  supervise and review.

## 11. Immediate next inputs

1. Name the clinical partner and the clinical lead.
2. Choose the application destination: secure form URL or enquiry email.
3. Sign D-19–D-23, or record the exact changes needed.
4. Choose the pilot funding model: partner-funded/free or fixed price.
5. Confirm who owns the safety rota and incident review.
6. Confirm the video vendor and DPA owner.

Until these are in place, the app can show the public therapist entry and the
non-live therapist-space preview, but it must not list, match, book or call a
real therapist.

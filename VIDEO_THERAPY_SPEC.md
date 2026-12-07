# Video Therapy — Product, Safety and Delivery Specification

**Status:** Concept and gating specification. A clearly labelled, non-functional preview now sits in **You → Care options**; the video therapy service itself is **not implemented and not available**.

**Why this exists:** the owner has asked for video therapy sessions. A real session is a clinical human service, not a screen we can fake. This document defines what must be true before the first session, so engineering does not build a misleading “video therapy” button that cannot safely connect anyone to a therapist.

**Related:** small facilitated peer circles and limited therapist guidance are a separate, lower-bandwidth human-care layer in [`HUMAN_CARE_SPEC.md`](HUMAN_CARE_SPEC.md). They do not replace this clinical service.

---

## 1. What video therapy is — and is not

**It is:** an optional, scheduled video session with a verified, licensed therapist, delivered through a compliant video vendor, with consent, a safety plan, and a clear escalation path.

**It is not:**

- An AI therapist or a chatbot with a video skin.
- An emergency service.
- A replacement for the crisis screen.
- A marketplace where anyone can call themselves a therapist.
- A feature that can be enabled by a UI change alone.

The app can design and build the surrounding experience — eligibility, consent, matching, scheduling, device check, waiting room, session safety, follow-up. It cannot provide the clinical service without a clinical partner and staffed operations.

---

## 2. Why it cannot be faked

A video therapy feature creates real clinical, legal and safety duties:

- **Licensure and competence:** the therapist must be verified, insured, supervised, and competent in the relevant language and cultural context.
- **Duty of care:** the product must know what happens if a user discloses immediate risk during a session.
- **Confidentiality and data protection:** video, identity, contact details and clinical notes are sensitive personal data under the NDPA and require a DPIA, lawful basis, retention rules, and vendor DPAs.
- **Emergency boundaries:** the service must not imply it can dispatch help, guarantee response times, or replace 112.
- **Payments and consumer protection:** pricing, cancellation, refunds and no-show rules must be clear and lawful.
- **Clinical governance:** notes, complaints, incidents, supervision and quality review need an accountable clinical owner.

Until those exist, a “Start video session” button would be a false promise. We will not build one.

---

## 3. Product boundary

| Area | MVP position |
| --- | --- |
| Public launch | No video therapy at launch. The static crisis screen remains the safety net. |
| Pilot | A small, supervised pilot with a partner clinic and 10–20 users, after the G1 evidence gate. |
| Eligibility | Adults 18+, in a supported location, able to consent, not in immediate danger. |
| Access | Optional; never required to use the self-care app. |
| Emergency | In-session and out-of-session crisis routing always available. |
| AI | No AI therapist. AI may help with admin or summarisation only after separate approval. |
| Recording | Off by default. Any recording requires explicit, separate consent and a clinical reason. |
| Payments | Deferred (D-13). If introduced, use a compliant payment provider and clear pricing. |

---

## 4. User journey

### 4.1 Entry point

The **bookable** entry point should appear only when the service is live and staffed. It should sit under a **Care** or **Support** surface, not compete with the daily practice. A clearly labelled preview can appear earlier; the current build uses **You → Care options** for that, with no booking, matching, video room or session record. The live session must launch in the native Flutter app; the web build is a review preview, not a clinical client.

> **Talk to a therapist by video**
> A scheduled, private session with a licensed therapist. Not an emergency service. [Learn what to expect]

### 4.2 Learn

Before asking for personal details, explain:

- Who the therapists are and how they are verified.
- What the session is and is not.
- Price, cancellation, and no-show rules.
- Confidentiality and its limits.
- What happens if there is immediate danger.
- How to leave the session quickly.
- How to request a language, faith-lens, or gender preference.

### 4.3 Eligibility and consent

- Confirm age 18+.
- Confirm location and whether the service is available there.
- Ask a brief safety question. If there is immediate risk, route to the crisis screen; do not continue to booking.
- Record separate consents for the service, data processing, and any recording.
- Explain that the therapist may need to break confidentiality where there is serious risk, as required by law and professional duty.

### 4.4 Matching

Match on:

- Concern and preferred approach.
- Language (English, Pidgin, Yoruba, Igbo, Hausa — only where the therapist is competent).
- Faith lens, if the user wants it.
- Gender preference, where available.
- Availability and time zone.
- Therapist verification, licence, insurance, and supervision status.

Never rank therapists by engagement or upsell. Show credentials and fit, not popularity.

### 4.5 Scheduling

- Show real availability, not a fake “online now.”
- Send confirmation and reminders.
- Allow reschedule/cancel with clear rules.
- Provide a phone/audio fallback for low bandwidth.
- Explain what happens if the therapist is late or the connection fails.

### 4.6 Device check

Before the session:

- Camera and microphone permission.
- Speaker and network check.
- A private-space prompt.
- A “leave quickly” option.
- A backup phone number or audio option.
- A reminder of the crisis screen and emergency number.

### 4.7 Waiting room

- Show therapist name, credentials, and start time.
- Allow the user to test audio/video.
- Show a clear “session has not started” state.
- Never leave the user in an indefinite spinner.
- Offer “reschedule” or “get help now” if the therapist does not arrive.

### 4.8 Session

- Video vendor with a compliant data region, DPA, and encryption in transit.
- No recording by default.
- In-session safety control always visible: “I need help now” → crisis screen / emergency number.
- Therapist can trigger the safety protocol.
- If the user discloses immediate risk, the therapist follows the clinical escalation protocol; the app surfaces local emergency resources and the user’s emergency contact (with consent).
- No AI listening, transcription, or sentiment analysis without separate consent and clinical approval.

### 4.9 After the session

- A short “What would help next?” step.
- Optional private note.
- A safety plan the user can keep.
- Follow-up booking, only if the user wants it.
- Clear instructions for complaints, safeguarding, and data requests.
- No dark-pattern retention.

---

## 5. Clinical and safety requirements

### 5.1 Clinical partner

- A named clinical provider or partner clinic accountable for the service.
- Verified licences, indemnity, supervision, and continuing development.
- A clinical lead with authority to pause the service.
- Cultural and language competence, including Nigerian context.
- A clear scope: what therapists can and cannot treat; when to refer.
- No prescribing unless the professional is authorised to prescribe.

### 5.2 Safeguarding

- Adults only.
- A documented in-session risk protocol.
- Location capture at session start, with consent, so emergency help can be directed.
- Emergency contact with consent.
- A “leave quickly” control and a neutral screen.
- Incident reporting, root-cause review, and a duty-of-care log.
- Out-of-hours cover or a clear, honest boundary.

### 5.3 Clinical records

- Minimum necessary notes.
- Separate from anonymous wellness data.
- Role-based access; audit logs.
- Retention and deletion schedule approved by legal/clinical.
- No journal text or AI chat used for therapy notes without explicit consent.
- A data subject request process.

### 5.4 Escalation

| Situation | Action |
| --- | --- |
| Immediate danger in session | Therapist follows emergency protocol; app surfaces 112 and emergency contact; incident logged. |
| Immediate danger outside session | Crisis screen; no waiting for a therapist. |
| Therapist no-show | Apology, reschedule, and a support option; incident reviewed. |
| Technical failure | Audio/phone fallback; reschedule; no charge where the service failed. |
| Complaint | Clear route, acknowledgement SLA, clinical review. |

---

## 6. Technical architecture (proposed)

- **Flutter client:** booking, consent, device check, waiting room, session entry, safety controls, follow-up.
- **Supabase:** therapist directory, availability, bookings, consent records, session metadata, safety-plan records. RLS and least-privilege access.
- **Next.js admin:** therapist verification, scheduling, incident review, audit, and clinical governance. No service-role keys in the client.
- **Video vendor:** a compliant provider with a DPA, approved region, waiting room, encryption, and audit support. The client receives short-lived tokens only.
- **Payments:** deferred; if added, use a PCI-compliant provider and do not store card data.
- **Notifications:** appointment reminders with minimal content; no clinical details in push notifications.
- **Analytics:** no session content; only operational events with consent and aggregation.

### Non-negotiable security rules

- No vendor secret or service-role key in the Flutter client.
- No recording without separate consent.
- No AI processing of session audio/video by default.
- No public therapist sign-up without verification.
- No production data before the DPIA, DPAs, RLS, encryption, retention, and incident process are evidenced.

---

## 7. UX principles

- **Warm, not marketplace-like.** This is care, not a gig listing.
- **One clear next step.** Learn → consent → match → schedule → check device → session.
- **No false urgency.** Never show “3 therapists online” unless it is true and staffed.
- **No false reassurance.** Say what the service can and cannot do.
- **Safety is always visible.** A small, consistent “Get help now” control on every therapy screen.
- **Dignity.** No shame about cost, cancellation, or crisis.
- **Cultural specificity.** Language, faith lens, family context, and local realities are part of matching, not decoration.
- **Low bandwidth.** Audio fallback and a phone option are first-class.

---

## 8. Delivery phases

### Phase 0 — Partner and governance (blocked)

- Appoint clinical partner and clinical lead.
- Define licensure, supervision, scope, and escalation.
- Complete DPIA, legal review, and vendor DPAs.
- Approve the video vendor and data region.
- Staff the safety rota.
- Agree pricing and cancellation policy.

### Phase 1 — Closed pilot

- 5–10 verified therapists.
- 10–20 users, recruited with informed consent.
- Booking, consent, device check, waiting room, video, safety plan, follow-up.
- Incident drills and clinical supervision.
- Measure access, completion, safety events, complaints, and trust.

### Phase 2 — Limited release

- Expand languages and availability.
- Add payments if approved.
- Add partner referrals.
- Publish transparent outcomes and limitations.
- Only then consider a public “video therapy” claim.

---

## 9. Acceptance criteria for the first live session

The first live session must not happen until all are true:

- [ ] Clinical partner and clinical lead named and contracted.
- [ ] Therapist licences, indemnity, supervision, and training verified.
- [ ] DPIA and NDPA review completed.
- [ ] Video vendor DPA, region, encryption, and retention approved.
- [ ] Consent, privacy notice, and confidentiality limits reviewed by legal and clinical.
- [ ] In-session risk protocol and emergency drill completed.
- [ ] Out-of-hours boundary documented and visible.
- [ ] Staffed safety rota and escalation contacts live.
- [ ] Device/network QA on low-bandwidth Android.
- [ ] Incident reporting and complaints process live.
- [ ] Pricing, cancellation, and refund policy approved.
- [ ] Pilot users have given informed consent.
- [ ] No unresolved critical security or clinical finding.

---

## 10. Decisions required

These are new owner decisions and should be added to `OWNER_DECISIONS.md` before any implementation:

| ID | Decision | Recommendation |
| --- | --- | --- |
| D-19 | Clinical partner and therapist licensure model | Partner with an established Nigerian clinic; no open marketplace |
| D-20 | Video vendor, data region, and DPA | Compliant vendor with an approved region; short-lived tokens; no recording by default |
| D-21 | Session records, retention, and access | Minimum necessary notes; role-based access; legal/clinical retention schedule |
| D-22 | Pricing, payments, and cancellation | Defer payments; pilot free or partner-funded; publish clear rules |
| D-23 | In-session risk and emergency escalation | Written protocol, drills, staffed rota, local emergency numbers |

---

## 11. What not to do

- Do not ship a “video therapy” button before a therapist can actually answer.
- Do not call an AI a therapist.
- Do not record sessions by default.
- Do not promise confidentiality without its legal limits.
- Do not imply emergency dispatch or a guaranteed response time.
- Do not use a public marketplace without verification.
- Do not put clinical data in analytics, push notifications, or AI prompts.
- Do not launch without clinical, legal, safeguarding, and data-protection sign-off.

---

## 12. Bottom line

Video therapy is the right long-term human-care layer for Ìwòsàn. It is not the next screen to build. It is the next **service** to establish. The app can be ready to receive it; the service must exist first.

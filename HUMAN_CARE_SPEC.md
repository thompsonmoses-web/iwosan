# Human Care — Guided Circles and Therapist Guidance

**Status:** Product, safety and gating specification. A clearly labelled, non-functional preview sits in **You → Care options**, including a **Therapist space** screen with illustrative profiles. A public **For therapists** page on Welcome explains the verification-first route; it is not a live directory and, by default, does not accept applications. When the gated account backend is explicitly enabled after approval, an authenticated applicant can submit a pending application; it is still not a listing, approval, booking or session. There is **no live group chat, matching, moderation queue, real therapist listing, booking, or session record** in this build. The app never pretends an application was received when no account backend or external enquiry route is configured.

**Why this exists:** peer support and professional guidance can increase the benefit of Ìwòsàn, especially where stigma, cost and distance make private help hard to find. They can also cause harm if they are open, unmoderated, or presented as a clinical service before the people and protocols exist. This document defines the restrictions and gates.

---

## 1. Product position

The daily loop remains the core:

> **Notice → Practise → Reflect → Carry**

Human care is a layer around that loop, not a replacement for it. A group chat must not become the main screen, an always-on feed, or a substitute for crisis support.

The care ladder:

| Layer | What it is | Current status |
| --- | --- | --- |
| **Talk now** | Crisis resources and helplines | Available |
| **Guided practice** | The private daily practice and reflection | Available |
| **Guided circles** | Small, scheduled, facilitated group chats | Preview only |
| **Therapist space** | A directory of verified therapists with a request-an-intro route | Preview only; illustrative profiles |
| **Therapist guidance** | Anonymous questions answered by a licensed clinician in a group Q&A | Design only |
| **1:1 video therapy** | Scheduled video sessions with a licensed therapist | Spec only; see [`VIDEO_THERAPY_SPEC.md`](VIDEO_THERAPY_SPEC.md) |
| **Open peer chat** | Always-on, public or semi-public peer chat | Not approved |

---

## 2. Guided circles — the recommended first human layer

A guided circle is a **small, scheduled group chat**, not an open room.

### 2.1 Format

- 8–12 adults per circle.
- 45–60 minutes, at a scheduled time.
- Text-first and low-bandwidth.
- Delivered in the **native Flutter app** (Android/iOS), not a website. The web build is a review preview only. The room uses native app lock, quick exit, and notification controls.
- Closed cohort for a defined topic and number of sessions.
- Pseudonymous participants.
- One verified, licensed clinician facilitator and one trained co-host.
- A short group agreement before entry.
- A crisis button visible throughout.
- One small practice at the end, with optional private reflection.
- The room closes after the session. No public transcript by default.

### 2.2 Topic examples

- Sleep and worry.
- Work pressure and burnout.
- Grief and loss.
- Faith, prayer and anxiety.
- Relationships and boundaries.
- Parenting and family pressure.
- Living with a long-term condition.

Topics must be reviewed by the clinical and cultural advisory group. They must not become diagnosis-specific treatment groups without a separate clinical protocol.

---

## 3. Group chat restrictions

Restrictions are structural, not just a list of banned words. The following must be enforced by product design, facilitator practice, and backend controls before a live circle.

### 3.1 Access restrictions

- Adults 18+ only.
- Completed onboarding, consent and the group agreement.
- A brief safety check before entry. Immediate risk routes to **Talk now**, not into the room.
- Recent serious risk requires clinician review before entry; it is not an automatic permanent exclusion.
- Service only in locations where the clinical partner is licensed and able to operate.
- No public discovery, no open invite links, no anonymous unverified guests.
- A waiting list or invite is not a booking confirmation.

### 3.2 Identity and contact restrictions

- Pseudonyms only. No real names, phone numbers, email addresses, home addresses, workplace names, or social handles.
- **No participant-to-participant DMs.** The only private channel is a staff safety channel opened by the facilitator.
- No off-platform contact, including WhatsApp, Telegram, calls or meet-ups.
- No sharing of another person’s story or screenshots. This is a group agreement, not a technical guarantee; the confidentiality limits must be explained honestly.
- Facilitators may use a staff-only safety channel, with access controls and audit logs.

### 3.3 Topic-locked message policy

The room is **not a general chat**. A message must do at least one of these:

1. Share a health or wellbeing concern relevant to the circle topic.
2. Offer support, empathy, or a clarifying question to another participant.
3. Ask the facilitator a relevant question.
4. Respond to a facilitator prompt.
5. Raise a safety concern. Safety messages are **always allowed** and routed to support; they are never blocked as “off-topic.”

“Health and wellbeing” includes emotional, relational, sleep, work-stress, grief, faith-and-anxiety, and similar concerns. It does **not** include diagnosis, medication advice, or detailed self-harm methods.

Brief human acknowledgements such as “thank you,” “I hear you,” or “that helps” are allowed as supportive replies. Blocking every non-clinical sentence would make the room cold and could stop people from offering the peer support the circle exists for.

Everything else is off-topic:

- General social chat, memes, jokes, politics, sports, entertainment or celebrity gossip.
- Advertising, spam, referral codes or self-promotion.
- Links, images, video or voice notes in the first version.
- Personal contact details, off-platform meet-ups or participant DMs.
- Romance, sexual contact, grooming or solicitation.
- Diagnosis, medication advice, or pressure to stop or change treatment.
- Graphic descriptions of self-harm, suicide or eating-disorder behaviour.
- Hate, harassment, discrimination, threats or shaming.

Enforcement must be human-reviewed, not a silent keyword block:

- Off-topic messages are **held for facilitator review** or returned with a gentle prompt: “This circle is for sleep and worry. Try sharing the concern in your own words, or use Talk now if this is urgent.”
- Repeated off-topic messages lead to a warning, mute or removal under §3.7.
- Ambiguous messages are held, not silently deleted.
- Crisis language bypasses the topic filter and goes straight to the safety route.
- The policy must be tested in English, Nigerian Pidgin and common code-switching patterns; a simple keyword filter is not enough.
- No automated-only classifier and no AI vendor in the first version without a separate decision, DPA and bias testing.

Participants are asked to:

- Speak from their own experience using “I” statements.
- Avoid telling others what they must do.
- Respect a facilitator’s request to pause or close a topic.
- Use the crisis button if they or someone else may be in immediate danger.

### 3.4 Structure restrictions

- Scheduled sessions only. **No 24/7 room.**
- No infinite feed, follower counts, likes, public rankings, or streaks.
- Slow mode and message-length limits.
- Facilitator can pause the room, remove a message, mute a participant, or close the session.
- No participant-created rooms in the first version.
- No public transcript. A safety incident log is separate and access-controlled.
- No AI moderation or AI-generated facilitator in the first version. Any AI use requires a separate decision, vendor DPA and clinical review.

### 3.5 Safety restrictions

- The crisis button is always one tap away.
- The facilitator can route a participant to **Talk now** without debate.
- A written escalation protocol covers immediate danger, disclosure of risk, medical emergency, and a participant leaving abruptly.
- The service never claims to dispatch emergency help or guarantee a response time.
- Report and block are available to every participant.
- A facilitator can remove a participant; removal is logged and reviewed.
- Post-incident follow-up is required for serious events.
- Local emergency numbers and the participant’s emergency contact (if they chose one) are available on the crisis screen.

### 3.6 Data restrictions

- No transcript by default.
- Safety incident records are kept separately, with minimum necessary detail, role-based access, and a legal/clinical retention schedule.
- Consent covers the group, confidentiality limits, data processing, and incident reporting.
- Participants can delete their account data under the app’s data controls, subject to legal/clinical retention duties.
- No AI processing of group content in the first version.
- A DPIA, vendor DPAs, and NDPA review are required before any live group data exists.

### 3.7 Moderation and enforcement

- A trained facilitator and co-host are present for every live circle.
- A written group agreement and the topic-locked message policy are shown and accepted before entry.
- The room shows the topic and the allowed message types at all times.
- Off-topic messages go to a facilitator review queue or receive a gentle return prompt; they are not silently deleted.
- Enforcement ladder: quiet reminder → warning → mute → removal → ban.
- Serious safety concerns bypass the ladder and go straight to escalation.
- Every removal, held message and serious incident is logged and reviewed.
- Appeals are handled by a named moderation lead.
- Moderation response targets and staffing coverage are published internally; they are not marketed as 24/7 until true.
- No automated-only moderation. Filters can support, not replace, a human.
- False-positive and language-bias reviews are part of every pilot cycle.

### 3.8 Clinical governance

- The facilitator is a verified, licensed clinician (clinical psychologist, psychiatrist, or licensed counsellor, as defined by the clinical partner).
- The clinician is insured, supervised, and trained in the group protocol.
- The circle is a **facilitated psychoeducational support group**, not individual therapy, diagnosis, or emergency care.
- Clinical notes are minimum necessary, access-controlled, and retained under D-21.
- The clinical lead reviews incidents, complaints, and facilitator performance.
- The service has a named clinical owner and a named safety operations owner.

---

## 4. Therapist guidance — the second layer

Therapist guidance is a limited, asynchronous layer. It is not open 1:1 therapy.

### 4.1 Format

- A participant submits one or two anonymous questions.
- A licensed clinician answers in a group Q&A, short voice note, or written guidance.
- The answer is general guidance, psychoeducation, coping options, and referral signposting.
- No diagnosis, medication advice, or emergency response.
- A stated response window (for example, 48 hours on working days), never an implied 24/7 service.
- No ongoing 1:1 clinical relationship in this layer.

### 4.2 Restrictions

- Adults 18+ only.
- A safety check before submission. Immediate risk routes to **Talk now**.
- No personal identifiers in the question; the form warns against sharing them.
- Questions may be edited or declined for safety, privacy, or scope.
- Answers are reviewed under the clinical governance protocol.
- No AI-generated therapist answers.
- No claim that the answer is therapy or a diagnosis.
- Records follow the same minimum-necessary and retention rules as guided circles.

### 4.3 What this is not

- Not a crisis line.
- Not a diagnosis.
- Not a prescription or medication service.
- Not a replacement for 1:1 therapy when that is needed.
- Not an open therapist marketplace.

### 4.4 Therapist space — visual preview

The app now has a dedicated **You → Care options → Therapist space** screen. It is a design preview, not a live directory.

What it shows:

- Sample therapist profiles, clearly tagged **Sample profile**.
- Focus filters, language tags and a faith-lens mention.
- A disabled **Request an intro** button inside a sample profile.
- A **For therapists** entry point that opens the therapist-pilot page.

The public entry is also available directly on **Welcome**, without creating an
individual profile. It is a real page, not a sample profile and not a listing.
It explains the verification-first route. Applications are **not open by
default**. An application is possible only when the gated Supabase account
backend is configured and `AUTH_ENABLED` is explicitly on, or an external form
URL or enquiry email is supplied at build time. The in-app form stores only the
application fields plus a consent version and timestamp in the RLS-protected
table; it cannot self-verify, create a client list, or enable sessions. Without
a backend or external route, the app does not store an application and never
shows a false “application received” state. The external route, when enabled, is
an enquiry only — not licence verification, approval, listing or booking.

What it must not do in this build:

- List a real therapist or imply that one is available.
- Accept licence or identity documents inside the app.
- Match, book, charge, message or open a video room.
- Claim that a sample profile or applicant has been licence-verified.
- Pretend an application was received when no account backend or external route
  is configured.

Before the space becomes live:

The smallest responsible pilot shape, the verification checklist, the therapist
agreement outline, the safety protocol and the technology gates are in
[`THERAPIST_PILOT_PLAYBOOK.md`](THERAPIST_PILOT_PLAYBOOK.md).

1. A named Nigerian clinical partner owns therapist verification, scope of practice and supervision.
2. Every therapist completes licence verification, identity checks, an interview, a supervision agreement and a profile review.
3. The directory states language, faith lens, focus, session type, price, availability and the emergency route.
4. A staffed intro-request workflow, consent, data protection, retention and complaint route exist.
5. 1:1 video sessions still meet the separate D-19–D-23 gates in [`VIDEO_THERAPY_SPEC.md`](VIDEO_THERAPY_SPEC.md).

No self-serve therapist listing. No open marketplace. No fake availability.

---

## 5. 1:1 video therapy

This remains a separate clinical service. It is gated by **D-19–D-23** and the acceptance criteria in [`VIDEO_THERAPY_SPEC.md`](VIDEO_THERAPY_SPEC.md).

The current preview must never imply that a therapist is online, that a session is booked, or that a room exists.

---

## 6. What is explicitly not allowed in this phase

- An always-on, public or semi-public peer chat.
- Participant DMs.
- An open therapist marketplace.
- An AI therapist or AI-generated group facilitator.
- Fake participants, fake therapists, fake availability, or scripted “live” sessions.
- A “Join circle” button that cannot connect to a staffed room.
- Claims that a circle replaces therapy, crisis care, or emergency services.
- Public marketing of peer chat before moderation and clinical operations are evidenced.

---

## 7. Pilot phases

### Phase 0 — Preview (current)

- Labelled, non-functional Care options preview.
- No live chat, booking, matching, therapist presence or records.
- User testing of comprehension and trust.

### Phase 1 — Closed clinician-led circles

- 10–20 adults, 4–6 sessions, one clinical partner.
- One topic, one language, one cultural/faith lens.
- Staffed facilitator and co-host.
- Safety drill before the first session.
- Weekly incident review.
- Success requires safe delivery, not just engagement.

### Phase 2 — Therapist guidance

- Add anonymous group Q&A after Phase 1 safety evidence.
- Clinical review of every answer format and scope.
- No 1:1 relationship.

### Phase 3 — 1:1 video therapy

- Only after D-19–D-23 and the video-therapy acceptance criteria.
- Separate consent, records, pricing and emergency protocol.

### Phase 4 — Peer community expansion

- Only with evidence from Phases 1–3, a moderation staffing plan, and a separate owner decision.
- Open 24/7 chat is not the default next step.

---

## 8. Measures

Do not measure success by messages sent or time in chat.

Measure:

- Practice completion after a circle.
- 7-day return to a practice.
- User-reported “I felt less alone” and “I know what to do next.”
- Safety incidents per 1,000 sessions.
- Off-topic hold rate, false positives and false negatives, reviewed in English and Nigerian Pidgin.
- Crisis messages correctly routed, not blocked as off-topic.
- Moderation response time.
- Facilitator coverage and no-show rate.
- Complaints and appeals resolved within target.
- Referral to crisis support and follow-up completion.
- No open critical safety or privacy incident.

---

## 9. Acceptance criteria before a live circle

- Named clinical partner and licensed facilitator.
- Signed D-24–D-26 (and D-19–D-23 where video is involved).
- Written group agreement, topic-locked message policy, facilitator playbook, and escalation protocol.
- Topic-policy and crisis-routing tests in English and Nigerian Pidgin.
- Trained facilitator and co-host; supervised.
- Backend access controls, report/block, audit logs and retention controls.
- DPIA and legal review completed.
- Crisis route tested end to end.
- Safety drill completed.
- Pilot recruitment and consent materials approved.
- A rollback plan to close the room and support participants.

Until these are true, the product may show a clearly labelled preview only.

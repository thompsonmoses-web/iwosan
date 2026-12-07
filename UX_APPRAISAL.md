# Ìwòsàn — Product & UX Appraisal

**Status:** Working appraisal and redesign direction. Visual/UX work only; no production, clinical, or backend changes are authorised by this document.

**Date:** 4 December 2026

---

## 1. The one-word answer

The product’s one-word job is **practice**.

Not “healing.” Healing is the outcome we hope to support. An app cannot promise or deliver healing, and claiming that would be unsafe and untrue. What this product can actually do is help someone **practise** small, evidence-informed things that make carrying life a little easier: noticing, breathing, naming, connecting, resting, asking for help.

The current build does not make that job legible. It reads as:

> answer questions → receive a map → get recommendations → call a number if things are bad.

That is a referral and advice system, not yet a practice companion. The crisis number is necessary, but it is the **guardrail**, not the product.

**Product promise to design around:**

> A private place to practise the small things that help you carry life.

---

## 2. What is genuinely working

These are not small things, and they should be protected:

- **Safety is explicit.** The age gate, direct safety check, item 9 routing, validated PHQ-9/GAD-7 scoring, companion risk pause, and crisis directory are real safeguards.
- **The tone is non-judgemental.** “Nothing here is a streak you can lose,” “Not today. That is allowed,” and “That counts” are good product writing.
- **Privacy is visible.** Local-first storage, pseudonyms, quick exit, and the “saved on this device” language build trust.
- **The visual language is coherent.** Cream, sage, forest, clay and gold feel calm and specific. The supplied sunrise, brain/orbit Welcome artwork and seedling fallback give it warmth.
- **The app is low-bandwidth and offline-capable.** That matters for the intended Nigerian context.
- **The four-week arc is a good container.** Notice → Regulate → Connect → Sustain is a credible, non-clinical progression.

The problem is not that the app is ugly. The problem is that the **core experience is administrative**.

---

## 3. The honest diagnosis

### 3.1 The purpose is buried

A new user cannot answer “What do I do here every day?” in one sentence. The Home screen offers a reminder card, a sunrise, a check-in card, a mission card, a path preview, a mood chart, a privacy strip and a support card. Each is individually reasonable; together they compete.

### 3.2 The daily loop has no felt therapeutic action

The mission card is a recommendation with a “Mark done” button. A person can complete it without doing anything. There is no guided moment, no pacing, no reflection, and no completion experience. The app tells you what might help; it does not help you **do** it.

### 3.3 The crisis path dominates the emotional narrative

“Talk to someone now” appears on the check-in screen, the support card, the low-mood nudge, the companion, and the map. Safety visibility is good. But when the crisis link is the most repeated action in the product, the user learns that the app’s answer to distress is to leave the app. The safety net must remain one tap away; it should not be the main character.

### 3.4 The intake is a gate, not a welcome

Nine steps and sixteen PHQ-9/GAD-7 items take about five minutes before the user receives anything experiential. That is a long time to ask for trust. The proposed 90-second start with optional full calibration is the right direction, but it is not implemented.

### 3.5 The UI is card-heavy and form-like

The app is a stack of rounded cards. That is safe and readable, but it has no single focal point. The check-in is a form. The mission is a to-do. The path is a syllabus. The companion is a chat box. The visual system is stronger than the interaction model.

### 3.6 The path is course-like, not lived

“Week 1, Week 2, Week 3, Week 4” with unlock percentages feels like a course. A healing product should feel like a rhythm you return to, not a curriculum you can fall behind on. The copy says there is no streak, but the structure still implies one.

### 3.7 The companion is bounded, but thin

The rule-based companion is honest about its limits. But it mostly reflects and suggests missions; it does not reliably move a person from “I feel awful” into a short practice. The most valuable AI move is not a better chat persona; it is a better **bridge from conversation to action**.

### 3.8 There is no human layer yet

The app redirects to a static crisis directory. That is appropriate for an MVP safety net, but it is not “support” in the warm, relational sense. The product needs a real human option before it can credibly call itself a companion.

---

## 4. Benchmark: what the best apps actually do

I reviewed public product descriptions and UX analyses rather than treating screenshots as proof. The useful patterns are consistent.

| Product | What it does well | What to borrow | What to avoid |
|---|---|---|---|
| **Headspace** | One clear daily session; structured courses; friendly, non-mystical tone | A single daily practice, a calm voice, a visible progression | Content overload and paywall pressure |
| **Calm** | Immersive, premium atmosphere; nature-led calm | Restraint, atmosphere, a sense of place | Too much content; decisions before relief |
| **Finch** | Gentle habit-building with a pet; tiny wins; low shame | Warmth, personality, “small is enough” | Gamification that trivialises distress |
| **How We Feel** | Fast emotion check-in; granular feelings; gentle insight | A quick check-in that leads somewhere useful | Data dashboards that feel like a score |
| **Wysa** | AI conversation connected to CBT-style exercises; explicit boundaries | Conversation-to-exercise bridge; safety boundaries | Pretending the bot is a therapist |
| **BetterHelp / Talkspace** | Human care, matching, scheduling, trust | A real human escalation path and clear expectations | Marketplace pressure and false immediacy |
| **Medisafe / Ada / K Health** | One next action, clarity, trust signals | Legibility, one primary action, no ambiguity | Clinical coldness and form-first design |

**The pattern behind the best products:**

1. One clear next action, not a menu.
2. A short guided experience the person can feel.
3. Visible progress that is not a streak or a score.
4. A human safety net that is always reachable but not constantly foregrounded.
5. Language and imagery that feel culturally specific, not generic wellness.
6. A clear boundary: “This is practice, not treatment.”

Ìwòsàn can compete on the last two better than most global apps. It will not win by adding more cards or more AI. It wins by making the daily practice feel real, private, and culturally yours.

---

## 5. AI and design tools: what is actually useful

The bottleneck is not a lack of AI image generation. It is product clarity. Still, a design copilot can shorten concept exploration.

| Tool | Best use | Constraint |
|---|---|---|
| **Google Stitch** | Free prompt-to-UI concept exploration; quick screen directions | Output is a concept, not production Flutter |
| **Figma AI / Figma Make** | Editable design system and collaborative refinement | Requires a Figma workflow/account |
| **Uizard / Visily** | Fast wireframes from prompts or sketches | Best for early structure, not final polish |
| **FlutterFlow AI** | Flutter-specific screen generation | Generated code still needs review; avoid adding a platform dependency casually |

**Recommendation:** Use **Google Stitch** for three concept directions if the owner wants a visual exploration sprint. Refine in Figma if available. Implement in native Flutter. Do **not** add a paid tool, runtime dependency, or generated code without owner approval. The app’s advantage is not the design tool; it is the product logic and cultural specificity.

I can also work without an external design tool. The first redesign slice is already specified below and can be built directly in Flutter.

---

## 6. The redesign thesis

### 6.1 The new core loop

> **Notice → Practise → Reflect → Carry.**

- **Notice:** a 30–60 second check-in that feels like being met, not assessed.
- **Practise:** one guided practice, 1–5 minutes, chosen from the path and shaped by the check-in.
- **Reflect:** one tap and one optional line. “A little lighter / about the same / still heavy.”
- **Carry:** a completion moment and a small record that this happened. No streak.

### 6.2 The role of safety

The safety check and crisis routing stay exactly as they are. But the normal experience should be:

> “Here is something you can do now. And if today is not safe, a real person is one tap away.”

Not:

> “Here are some recommendations. If you are in crisis, call this number.”

### 6.3 The one primary action on Home

For an onboarded user, the first screen should answer: **“What is my one thing today?”**

- If not checked in: “How is today, really?” with the check-in.
- If checked in and practice pending: “Today’s practice is ready” with **Start practice**.
- If practice done: “Today is held. That counts.” with an optional reflection.

Everything else — sunrise, path, trend, map, support — is secondary.

---

## 7. Screen-by-screen direction

### Home

- Put the daily loop above the sunrise and the reminder card.
- Replace the large onboarded “A little reminder” card with a compact strip so the practice is the hero.
- Make “Start practice” the primary action on the mission card; keep “Mark done” as a quiet secondary option for people who already did it.
- Keep the sunrise as a slim visual banner, not a 104px block that pushes the action below the fold.
- Keep support at the bottom and in context, but do not make it the visual destination.

### Check-in

- Keep the 60-second structure and the validated safety path.
- Add one line of expectation: “Next: one small practice — not a list of advice.”
- After saving, return to Home with a warm confirmation and the practice ready.

### Practice sheet (new)

A three-step guided experience:

1. **Arrive** — one slow breath, no performance.
2. **Practise** — the mission’s actual action, with a one-minute timer or a script, depending on the kind.
3. **Notice** — one tap plus an optional line, saved to the private journal.
4. **Completion** — a bloom, “You made a little room today,” and “Carry on.”

This is the first slice to build because it turns the product’s promise into something the user can feel.

### Path

- Rename the language from “missions” to “practices” in the UI.
- Show “practices kept,” not “5 of 5 steps.”
- Keep the four-week arc but frame it as a rhythm, not a course.
- Make the current week’s practice reachable from the path.

### Companion

- Keep the boundaries.
- After a reflective reply, offer **one practice**, not a list.
- Make the bridge explicit: “Would a two-minute grounding practice help, or would you rather sit with this?”
- Never let the companion claim to heal or diagnose.

### Support

- Keep the crisis directory and emergency contact.
- Rewrite the normal support card as a warm human option, not a dead end.
- The red-band map and safety check keep their direct routing.

---

## 8. First slice implemented

This is visual/UX-only and does not alter the validated intake, scoring, age gate, item 9 routing, or safety checks.

1. Added a guided **practice sheet** with Arrive → Practise → Notice → Completion.
2. Made **Start practice** the primary action on today’s practice card.
3. Preserved **Mark done** as a secondary action for people who already did it.
4. Save an optional reflection line to the private journal.
5. Reordered Home so the daily loop is above the sunrise and the large reminder card.
6. Added a compact onboarded reminder strip so “View my map” and the reminder copy remain available without competing with the practice.
7. Added a warm confirmation after check-in: the practice is ready.
8. Added **Start practice** to companion suggestions and today’s Path row, so conversation and path lead to the same action.
9. Replaced “steps/missions” with “practices” in the main path and daily-loop copy.
10. Added a gated **Care options** surface with guided-circles and video-therapy previews. They explicitly say the pilot is not live; there is no fake group chat or session.
11. Added widget and 200%-text accessibility coverage; the suite is now **57 tests**.

**Not in this slice:** 90-second intake, backend, AI model calls, human staffing, clinical content review, community circles, paid assets, new dependencies, live video therapy.

---

## 9. Roadmap after the first slice

### P0 — Make the core loop real (visual/UX, now)

- Practice sheet and completion state.
- Home hierarchy and copy.
- Check-in → practice bridge.
- Path language and progress framing.
- Companion → one practice bridge.

### P1 — Make it personal and testable

- Prototype the 90-second start with 5–8 users.
- Add a small practice library with clinician review.
- Add weekly review that asks “What practice helped?” not “How many did you complete?”
- Test comprehension: “What is this app for?” and “What do I do today?”

### P2 — Make it human

- Staffed safety operations (08:00–22:00 WAT plus on-call).
- Real warm handoff, callback, or partner referral.
- **Guided circles:** small, scheduled, clinician-facilitated, **topic-locked** group chats for 8–12 adults. No DMs, no always-on room, no public transcript. The restriction model is in [`HUMAN_CARE_SPEC.md`](HUMAN_CARE_SPEC.md) and blocked by D-24–D-26.
- **Therapist guidance:** anonymous group Q&A or short guidance from a licensed clinician. Not diagnosis, medication advice, 1:1 therapy or emergency care.
- **Video therapy:** a scheduled session with a verified, licensed therapist through a compliant partner and video vendor. This is a clinical service, not a screen. It is specified separately in [`VIDEO_THERAPY_SPEC.md`](VIDEO_THERAPY_SPEC.md) and blocked by D-19–D-23.
- Clinical governance, DPIA/NDPA, vendor DPAs, penetration testing.
- Only then consider production launch.

---

## 10. How we will know it is better

Do not measure “engagement” as time in app. Measure:

- **Comprehension:** a new user can say what the app is for and what to do today.
- **First practice completion:** the user completes one guided practice in the first session.
- **Check-in → practice conversion:** the daily loop actually connects.
- **7-day return:** the user comes back to practise, not to clear a streak.
- **Reflection rate:** the user notices a shift, even “about the same.”
- **Safety routing:** red-band users reach a human option quickly and reliably.
- **Trust:** users can explain where their data lives and what the app is not.

Success is not “the user spent 20 minutes in the app.” Success is “the user did one small thing that helped, and knows where to go when it does not.”

---

## 11. Guardrails

- No diagnosis, treatment claim, or “we heal you” language.
- No removal or weakening of the age gate, safety check, item 9 routing, or validated scoring.
- No crisis link used as a substitute for product experience.
- No streak, guilt, or engagement dark patterns.
- No new runtime dependency, paid asset, or AI vendor without owner approval.
- No production launch before clinical, legal, safeguarding, staffing, and data-protection sign-off.

---

## 12. Sources consulted

- Headspace vs Calm, 2026 UX comparison: <https://mindaporter.com/blog/headspace-vs-calm-mental-health-apps-2026>
- Healthcare app UI/UX best practices for 2026: <https://fuselabcreative.com/healthcare-app-ui-ux-design-best-practices/>
- AI UI design tools compared, 2026: <https://www.floow.design/blog/best-ai-ui-design-tools>
- AI tools for UI/UX designers, 2026: <https://designfest.framer.media/blogs/aitools-uiux-designer>

These are directional references, not clinical evidence. Clinical content and claims still require review by the appointed clinical advisor.

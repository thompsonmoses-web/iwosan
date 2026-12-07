# Ìwòsàn

**Your way back to whole.**

Ìwòsàn is a private, culturally-rooted **stepped-care wellness companion** for
Nigerian adults (18+): a self-guided path, non-diagnostic measurement, safety
escalation, and later peer/guide/clinical support. This repository is the Flutter
demo build, following the MVP loop in `Iwosan_PRD_v1.0.docx`: anonymous-by-default
onboarding, a short intake, a plain-language Wellness Map, a four-week starting
path, and a bounded companion with a private journal. The PRD’s HeartSpace
circles and verified guide marketplace are post-MVP Phase 2 scope, not part of
this build.

> **Demo build.** Ìwòsàn is not a therapist, a diagnosis engine, or an emergency
> service. The scores behind the map are never shown as clinical results. Crisis
> numbers are configured in `lib/core/crisis_resources.dart` and must be
> re-verified before any public release.

Requirement-by-requirement status is tracked in
[`PRD_COVERAGE.md`](PRD_COVERAGE.md). A dated audit snapshot is available in
[`AUDIT_REPORT.md`](AUDIT_REPORT.md).

Phase 2 planning and the decisions required before implementation are in
[`ARCHITECTURE_DECISION.md`](ARCHITECTURE_DECISION.md),
[`PHASE_2_ENGINEERING_PLAN.md`](PHASE_2_ENGINEERING_PLAN.md),
[`P0_IMPLEMENTATION_ROADMAP.md`](P0_IMPLEMENTATION_ROADMAP.md),
[`PRD_TRACEABILITY.md`](PRD_TRACEABILITY.md),
[`RESOLVED_BASELINE.md`](RESOLVED_BASELINE.md), and
[`OWNER_DECISIONS.md`](OWNER_DECISIONS.md). Implementation is blocked pending
owner approval; the baseline resolves the planning conflicts but is not a
signature.

The product/UX appraisal and the human-care direction are in
[`UX_APPRAISAL.md`](UX_APPRAISAL.md) and
[`VIDEO_THERAPY_SPEC.md`](VIDEO_THERAPY_SPEC.md). Video therapy is **not
implemented**: it is a clinical human service and remains blocked by
D-19–D-23.

## Current build: approved design pass + native artwork + local safety controls

Implemented:

- Anonymous onboarding with an 18+ gate, pseudonym, and four-layer consent.
- A nine-step, five-minute intake (current demo; D-18 proposes a 90-second start + optional calibration):
  - life season, concern and duration;
  - impact and up to three aims;
  - language, faith lens, available time and support preference;
  - standard PHQ-9 and GAD-7 wellbeing questions, framed as non-diagnostic;
  - a direct safety check with immediate crisis routing;
  - a review screen before anything is saved.
- A resumable intake: every step and selection is saved as a draft, Home and
  Path offer “Resume my intake”, and leaving the flow no longer loses answers.
- A post-map track choice. The recommendation comes from intake, but the person
  can choose Student, Professional or Parent; switching is logged.
- A Wellness Map with a plain-language support band, what is heavy, what is
  holding the person up, editable aims, starting track, and first-week missions.
- Immediate `CrisisScreen` escalation for urgent safety answers or a positive
  response to the self-harm item. A red support band is surfaced prominently.
- A daily loop on Home and Path:
  - a 60-second check-in for mood, sleep, energy, one trigger and an optional
    small win;
  - one check-in per calendar day, with edit and delete;
  - a saved check-in hands off to one recommended next practice in the
    check-in card, so the reflection leads somewhere concrete;
  - one small practice per day from a 28-practice, four-week library;
  - a guided **Today’s practice** sheet: Arrive → Practise → Notice →
    completion, with an optional one-minute timer, a small human script, or a
    reflection field depending on the practice. An optional reflection line is
    saved to the private journal; the practice is recorded only when it is
    finished;
  - **Start practice** from Home, Path, or a companion suggestion, so the
    conversation and the path lead to the same guided action;
  - sequential progress instead of calendar pressure: skip, swap or undo a
    practice without losing a streak;
  - a 7-day mood picture and a 7/30-day trend sheet written in plain language;
  - a gentle support nudge after three consecutive low-mood check-ins.
- A weekly review in Weeks 1, 2 and 4. It repeats the standard wellbeing
  questions plus a safety check, routes urgent answers to crisis immediately,
  and saves a private, plain-language snapshot without showing a score.
- Path progression: Week 2 opens after 5 completed Week 1 practices and a Week
  1 review; Week 3 after 5 completed Week 2 practices and a Week 2 review; Week
  4 after 5 completed Week 3 practices.
- A bounded, rule-based companion:
  - short, pre-written replies grounded in the intake and today’s check-in;
  - practice suggestions are validated against the real in-app library and can
    be started without leaving the conversation;
  - hard boundaries against diagnosis, medication advice, romantic or sexual
    roleplay, legal/financial advice, and pretending to be a human or
    clinician;
  - local risk screening on every message. Explicit self-harm or suicide
    language pauses the conversation and opens the static crisis screen;
  - conversation memory lasts for the session only and is never saved.
- A private journal tied to the daily loop:
  - a prompt shaped by today’s check-in, with five optional alternatives;
  - write without checking in if that is what the day allows;
  - edit and delete each note individually;
  - journal text stays on the device and is never sent to the companion or
    scanned.
- A gated **Care options** surface in You: Talk now, a topic-locked
  guided-circles preview, a **Therapist space** preview with illustrative
  profiles and focus filters, and a video-therapy preview. They are clearly
  labelled **not live**. There is no group chat, participant DM, real therapist
  listing, booking, matching, video room or session record in this build.
- A public **For therapists** entry on Welcome opens a separate therapist-pilot
  page without creating an individual profile. It explains the closed,
  verification-first route and includes a separate therapist sign-in. In this
  public review build, `AUTH_ENABLED` is not set, so the account screen says
  accounts are not configured and does not collect an email or password. The
  app never pretends an application was received. The verification checklist,
  pilot shape and go-live gates are in
  [`THERAPIST_PILOT_PLAYBOOK.md`](THERAPIST_PILOT_PLAYBOOK.md). Group
  restrictions, the therapist-space verification route and the
  therapist-guidance scope are in [`HUMAN_CARE_SPEC.md`](HUMAN_CARE_SPEC.md);
  video gates are in [`VIDEO_THERAPY_SPEC.md`](VIDEO_THERAPY_SPEC.md).
- A gated real-account foundation: separate client and therapist email/password
  entry, a server-side therapist application and status screen, a
  client/therapist root gate, a generic reset-email request, a signed-in
  password-change screen, and a listener that clears the local signed-in view
  when the server signs the session out. It is built but **not enabled** in the
  public build.
  There is no fake therapist account, client list, availability or live session.
  Reset email delivery and the recovery redirect have not been verified against
  a live project. The Supabase schema, RLS policies and activation checklist are
  in [`supabase/README.md`](supabase/README.md); live activation still requires
  the signed backend, identity, encryption and retention decisions (D-02, D-03,
  D-04 and D-10), a DPIA, independent RLS evidence, deletion controls and backend
  credentials. The video/clinical service has separate gates (D-19–D-23). The
  app binds the first client account to the existing local space to avoid
  accidental cross-account exposure.
- Home now offers a `Private note` shortcut once today’s check-in is saved.
- Local persistence in `shared_preferences` for the profile, intake, check-ins,
  mission log, weekly reviews and journal notes. Everything is included in data
  export and removed by delete.
- Home and Path screens reflect the real intake. The You tab links to the map,
  trend and data controls.
- A private wellbeing snapshot in You: a 0–100 trend combining PHQ-9, GAD-7 and
  recent mood, with a plain-language baseline and reliable-improvement note. It
  is never shown as a diagnosis.
- Privacy & safety controls:
  - optional four-digit PIN, 1–30 minute auto-lock, a full-screen lock above
    pushed routes, and “Lock now”;
  - opt-in check-in, mission and weekly-review reminders, quiet hours and
    pause-all;
  - emergency contact add/edit/remove with consent, a test mode, and call/SMS
    actions on the crisis screen;
  - configurable quick exit (weather, blank screen or close app);
  - analytics, research and guide-sharing controls, all off by default.
- In-app reminders on Home, only while the app is open and only outside quiet
  hours. Scheduled OS notifications are deferred until the production mobile
  build and permissions exist.
- One motion language across the shell: one-shot tab and page entrances on
  every tab, card hover and press feedback, an animated companion typing cue,
  and reduced-motion support across onboarding, intake, check-in and the daily
  loop. Motion-sensitive surfaces — including the breathing guide — hold still
  when system animations are off.
- A reviewed earth-tone palette with text-safe sage on deep forest, stronger
  small-text contrast, ambient background glows that shift gently by tab, and
  a soft mood wash on the check-in screen that follows the chosen tone without
  turning the page into a score.
- Native botanical artwork across onboarding, the app background, the empty
  journal, the no-intake Path hero and the locked companion. The doorway, book,
  stepping-stone path and conversation scenes are vector `CustomPainter`
  drawings. The visual collection now also includes a progress-linked growing
  plant on Path, a mood face in the check-in picker, a soft companion glow, a
  one-shot camellia bloom on mission completion and a faint eucalyptus corner
  on Journal. The owner-supplied sunrise file is integrated on Home, and the
  owner-supplied brain/orbit artwork is the full-screen Welcome backdrop. The
  brain gets one slow breath-like settle and then rests; the earlier seedling
  artwork remains available as a fallback. The breathing guide uses a native
  sage-and-gold ring tuned from the owner's glowing-ring reference, so it stays
  crisp and on-palette; the ring source files live in `assets/source/` and are
  not bundled. Reveals, the Welcome breath and the seedling fallback are
  reduced-motion aware; the ambient corner fronds are static, so no new
  infinite animations were added. The supplied image files remain demo assets:
  production licensing and attribution must be confirmed before release.
- Responsive polish across onboarding, home, path, wellness map, check-in,
  companion, journal and You at desktop, mobile and 320px.
- A 200% text pass across the shell, Home, Path, You, check-in, companion,
  journal, onboarding and the Wellness Map at 1440px and 320px:
  - an adaptive, scrollable desktop sidebar and an icon-only bottom bar at
    extreme text sizes, with screen-reader labels intact and covered by a
    semantics test;
  - wrapping page headers, tags, section headers, note metadata and card
    actions instead of clipped rows;
  - flexible check-in triggers, brand lockups and buttons that grow rather
    than overflow.
- WCAG AA text contrast for muted, amber and success tones, including sage
  labels on deep forest.
- Pattern insights now wait for seven check-ins, per PRD FR-34. The interim
  copy names the days remaining without implying a trend.

Earlier foundation work remains in place: breathing exercise, privacy
controls, quick exit, and offline crisis resources.

## Run it

**Primary deliverable: web app.** The same Flutter codebase can still build for
Android and iOS, but the current review deliverable is the browser app. It is
local-first by default: there is no enabled production backend, live therapist,
booking, call, or session service. Real client and therapist account screens are
built behind `AUTH_ENABLED`; the public build keeps them off and says so. See
[`DEPLOYMENT.md`](DEPLOYMENT.md) and [`supabase/README.md`](supabase/README.md)
before configuring a project.

```powershell
flutter pub get
flutter run -d chrome   # primary web app
# optional native runs:
flutter run
flutter run -d windows
```

The deployable web app is produced with:

```powershell
flutter build web --release --pwa-strategy=none `
  --base-href "/iwosan/"
```

The GitHub Pages deployment is at
`https://thompsonmoses-web.github.io/iwosan/`. The built app lives in
`build/web`; `/review.html` remains an optional local demo launcher. The browser
app is a private review surface, not a clinical service.

## Verify it

```powershell
flutter analyze
flutter test
```

The `Analyze and test` workflow runs the same analyzer and test suite on pushes
to `main` and pull requests; deployment does not depend on it yet.

The suite contains 84 tests covering onboarding, consent, local restoration,
the full intake, intake draft save/resume, draft-aware Path, post-map track
choice, risk-band logic, immediate crisis routing, daily check-in and practice
persistence, the check-in-to-next-practice handoff, weekly review and progression
rules, companion boundaries and risk pause, starting a practice from Home, Path
and the companion, the gated Care options surface, the public therapist entry
and configured application route, separate client/therapist account entry,
therapist application form/status routing, password reset/change, local
account/draft binding, journal
create/edit/delete and export/reset, PIN setup and full-app lock, emergency
contact on crisis, reminder gating, quick-exit destination, the wellbeing score,
and 320px layouts for the main daily-loop, journal, companion and
privacy/safety surfaces. The accessibility coverage holds the same surfaces at
200% text on 1440px and 320px, including a guided practice, a companion exchange,
Care options, the therapist entry, the account entry and form, the therapist
application form, the check-in handoff, a saved journal note, privacy/safety
settings and the primary screen-reader labels. Three daily-loop tests pin the
seven-check-in gate before any pattern insight.

The web build was also exercised end to end at 1440, 412 and 320px: the empty
check-in, saved state, edit state, and the Home quick check-in card. The
approved design pass was smoke-checked at 320px and 1440px; 200% text behaviour
is covered by the widget suite. The native art pass was rendered in Edge at
492px and 320px across welcome, home, journal, Path (with and without an intake)
and the locked companion.

## Project map

```text
lib/
  core/          brand theme, app info, dates, crisis directory
  models/        profile, intake, daily loop, 28-mission library, journal,
                 companion engine, Wellness Map
  screens/
    onboarding/  anonymous entry and consent
    auth/         client/therapist account entry, application and status
    intake/      multi-step flow, shared controls, Wellness Map
    daily/       check-in, weekly review, trend sheet
    home/        today view, check-in, mission and path entry points
    path/        personalised path, week overview and review entry
    companion/   bounded rule-based chat and safety pause
    journal/     private prompts, editor and note history
    crisis/      static, offline-capable support surface
    you/         privacy, export, deletion and support
  state/         local-first AppState and AppScope
  data/          auth service, optional Supabase bootstrap
  widgets/       shared cards, buttons, notes, progress, botanical art,
                 ambient background
supabase/        gated account schema, RLS and activation checklist
test/
  widget_test.dart
  accessibility_test.dart
  daily_loop_test.dart
```

## Local data

This build is local-first. The profile is stored under `iwosan.profile.v1`, the
intake under `iwosan.intake.v1`, an in-progress intake under
`iwosan.intakeDraft.v1`, check-ins under `iwosan.checkins.v1`, mission records
under `iwosan.missions.v1`, weekly reviews under `iwosan.reviews.v1`, journal
notes under `iwosan.journal.v1`, privacy/reminder settings under
`iwosan.settings.v1`, and opt-in local events under `iwosan.events.v1` in
`shared_preferences`. When a client account signs in, an opaque owner id is kept
under `iwosan.account.owner.v1` to prevent another client account from reusing
the same local space. The public review build makes no backend or third-party
analytics calls. If `AUTH_ENABLED` is configured after approval, account and
therapist-application requests go only to the configured Supabase project; there
is still no analytics vendor. Export copies a JSON summary to the clipboard;
delete removes all local keys immediately, but it does not delete a server
account.

Companion messages are held only in the current screen session. They are not
written to storage, included in export, or sent to a model.

This demo uses `shared_preferences`, which is not encrypted at rest. A
production build would need encrypted local storage, a reviewed key-management
design, and platform-specific secure-storage checks before storing journal text.

PHQ-9 and GAD-7 answers are treated as sensitive. They are stored only to
support the demo, included in the private export, and deliberately excluded
from the Wellness Map and check-in UI.

## Next step

`PRD_COVERAGE.md` tracks the MVP requirements; `PRD_TRACEABILITY.md` maps every
functional and non-functional requirement, the PRD’s Phase 2–4 boundary, and the
remaining conflicts. The next pass is blocked on the owner decisions and needs
Supabase credentials, Cloudflare deployment credentials, a clinically reviewed
content library, the AI orchestration/safety queue, and physical Android/iOS QA
(TalkBack, 200% text, notifications and panic exit). It also needs the D-18
low-burden intake decision: the current nine-step/16-item intake should become a
90-second start, a provisional map, and optional calibration. Any model-driven
companion replies must keep the current local safety pause and consent
boundaries in front of the model call.

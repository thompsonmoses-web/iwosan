# Ìwòsàn

**Your way back to whole.**

Ìwòsàn is a private, culturally-rooted wellness companion for Nigerian adults
(18+). This repository is the Flutter demo build, following the MVP loop in
`Iwosan_PRD_v1.0.docx`: anonymous onboarding, a short intake, a plain-language
Wellness Map, a four-week starting path, and a bounded companion with a private
journal.

> **Demo build.** Ìwòsàn is not a therapist, a diagnosis engine, or an emergency
> service. The scores behind the map are never shown as clinical results. Crisis
> numbers are configured in `lib/core/crisis_resources.dart` and must be
> re-verified before any public release.

## Current build: Step 6 — Accessible by default

Implemented:

- Anonymous onboarding with an 18+ gate, pseudonym, and four-layer consent.
- A nine-step, five-minute intake:
  - life season, concern and duration;
  - impact and up to three aims;
  - language, faith lens, available time and support preference;
  - standard PHQ-9 and GAD-7 wellbeing questions, framed as non-diagnostic;
  - a direct safety check with immediate crisis routing;
  - a review screen before anything is saved.
- A Wellness Map with a plain-language support band, what is heavy, what is
  holding the person up, their aims, starting track, and first-week missions.
- Immediate `CrisisScreen` escalation for urgent safety answers or a positive
  response to the self-harm item. A red support band is surfaced prominently.
- A daily loop on Home and Path:
  - a 60-second check-in for mood, sleep, energy, one trigger and an optional
    small win;
  - one check-in per calendar day, with edit and delete;
  - one small mission per day from a 28-mission, four-week library;
  - sequential progress instead of calendar pressure: skip, swap or undo a
    mission without losing a streak;
  - a 7-day mood picture and a 7/30-day trend sheet written in plain language;
  - a gentle support nudge after three consecutive low-mood check-ins.
- A weekly review in Weeks 1, 2 and 4. It repeats the standard wellbeing
  questions plus a safety check, routes urgent answers to crisis immediately,
  and saves a private, plain-language snapshot without showing a score.
- Path progression: Week 2 opens after 5 completed Week 1 steps and a Week 1
  review; Week 3 after 5 completed Week 2 steps and a Week 2 review; Week 4
  after 5 completed Week 3 steps.
- A bounded, rule-based companion:
  - short, pre-written replies grounded in the intake and today’s check-in;
  - mission suggestions are validated against the real in-app library;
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
- Home now offers a `Private note` shortcut once today’s check-in is saved.
- Local persistence in `shared_preferences` for the profile, intake, check-ins,
  mission log, weekly reviews and journal notes. Everything is included in data
  export and removed by delete.
- Home and Path screens reflect the real intake. The You tab links to the map,
  trend and data controls.
- One motion language across the shell: one-shot tab and page entrances on
  every tab, card hover and press feedback, an animated companion typing cue,
  and reduced-motion support across onboarding, intake, check-in and the daily
  loop. Motion-sensitive surfaces — including the breathing guide — hold still
  when system animations are off.
- A reviewed earth-tone palette with text-safe sage on deep forest, stronger
  small-text contrast, ambient background glows that shift gently by tab, and
  a soft mood wash on the check-in screen that follows the chosen tone without
  turning the page into a score.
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

```powershell
flutter pub get
flutter run -d chrome
# or
flutter run -d windows
```

The web build can be produced with:

```powershell
flutter build web --no-wasm-dry-run
```

The built site lives in `build/web`.

## Verify it

```powershell
dart format lib test
flutter analyze
flutter test
```

The suite contains 38 tests covering onboarding, consent, local restoration,
the full intake, risk-band logic, immediate crisis routing, daily check-in and
mission persistence, weekly review and progression rules, companion boundaries
and risk pause, journal create/edit/delete and export/reset, and 320px layouts
for the main daily-loop, journal and companion surfaces. Seven accessibility
tests hold the same surfaces at 200% text on 1440px and 320px, including a
saved journal note, a companion exchange and the primary screen-reader labels.
Three daily-loop tests pin the seven-check-in gate before any pattern insight.

The web build was also exercised end to end at 1440, 412 and 320px: the empty
check-in, saved state, edit state, and the Home quick check-in card. The Step 6
release was smoke-checked at 320px and 1440px with no console errors; 200% text
behaviour is covered by the widget suite.

## Project map

```text
lib/
  core/          brand theme, app info, dates, crisis directory
  models/        profile, intake, daily loop, 28-mission library, journal,
                 companion engine, Wellness Map
  screens/
    onboarding/  anonymous entry and consent
    intake/      multi-step flow, shared controls, Wellness Map
    daily/       check-in, weekly review, trend sheet
    home/        today view, check-in, mission and path entry points
    path/        personalised path, week overview and review entry
    companion/   bounded rule-based chat and safety pause
    journal/     private prompts, editor and note history
    crisis/      static, offline-capable support surface
    you/         privacy, export, deletion and support
  state/         local-first AppState and AppScope
  widgets/       shared cards, buttons, notes and progress
test/
  widget_test.dart
  accessibility_test.dart
  daily_loop_test.dart
```

## Local data

This build is local-first. The profile is stored under `iwosan.profile.v1`, the
intake under `iwosan.intake.v1`, check-ins under `iwosan.checkins.v1`, mission
records under `iwosan.missions.v1`, weekly reviews under `iwosan.reviews.v1`,
and journal notes under `iwosan.journal.v1` in `shared_preferences`. No backend
or analytics calls are made. Export copies a JSON summary to the clipboard;
delete removes all six keys immediately.

Companion messages are held only in the current screen session. They are not
written to storage, included in export, or sent to a model.

This demo uses `shared_preferences`, which is not encrypted at rest. A
production build would need encrypted local storage, a reviewed key-management
design, and platform-specific secure-storage checks before storing journal text.

PHQ-9 and GAD-7 answers are treated as sensitive. They are stored only to
support the demo, included in the private export, and deliberately excluded
from the Wellness Map and check-in UI.

## Next step

The next pass should focus on MVP polish and safety validation: adversarial
companion scripts, a content library, notifications and Android device QA,
including TalkBack, 200% font-size checks on a physical device, and audio
guidance for low-literacy support. Any model-driven companion replies must keep
the current local safety pause and consent boundaries in front of the model
call.

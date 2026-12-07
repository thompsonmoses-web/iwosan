# Ìwòsàn — progress and PRD coverage audit

**Date:** 3 December 2026  
**Audit target:** current Flutter working tree at `C:\Users\pc\Desktop\iwosan`  
**PRD:** `Iwosan_PRD_v1.0.docx`, version 1.0, 13 November 2026  
**Build audited:** local-first Flutter web demo, release build in `build/web`  
**Toolchain:** Flutter 3.47.6 · Dart 3.13.5

> **Verdict:** the visual redesign and local demo pass the review gate. The
> product is **not production-ready** and does not yet pass PRD G1. All known
> PRD gaps are tracked below; none are being presented as complete.

## 1. Executive summary

- The zero-cost visual pass is complete: four native botanical scenes, an
  ambient app background and one-click review launcher.
- No Runway credits, paid generation, image downloads or new infinite background
  animations were used.
- `flutter test` passes **51/51 tests**; `flutter analyze` reports **no errors**;
  `flutter build web --release` succeeds.
- Edge rendering was checked at **320px, 492px and 1440px**.
- Current PRD tracker after the traceability correction: **71 functional
  requirements** — 27 done locally, 26 partial, 16 blocked, 2 not in this build.
  **12 non-functional areas** — 0 done, 10 partial, 2 blocked.
- Correction: FR-63 was overclaimed as done. The app has a short national/Lagos
  hotline list, not a state-by-state hospital directory. FR-23’s five-of-seven
  unlock is ~71%, not the PRD’s 60%; FR-22 does not include both a social and a
  human option every week. FR-10’s nine-step/16-item intake is a question-burden
  risk against the PRD’s 90-second flow. Accessibility is partial because full
  WCAG 2.1 AA evidence and audio for low literacy are missing. See
  `PRD_TRACEABILITY.md` and D-18.
- The largest remaining risks are operational and production-related: clinical
  content sign-off, the AI/safety queue, human callback staffing, encryption and
  DPIA, admin/CMS tooling and payments.

## 2. Audit scope and method

Reviewed:

- The current working tree, including uncommitted work.
- `PRD_COVERAGE.md` against the extracted PRD v1.0 text.
- The Flutter screens, state models and local persistence paths touched by the
  visual pass.
- Test, analyzer and release-build output.
- Live Edge screenshots of the release build.

Not covered by this audit:

- Clinical review or clinical claims.
- Legal/privacy review, DPIA or penetration testing.
- Real-device QA on 2GB Android hardware, 3G or iOS.
- Supabase schema/RLS activation — the Supabase work remains inactive.
- Load, security, availability or payment-provider testing.

## 3. What changed in this pass

| Area | Change | Evidence |
| --- | --- | --- |
| Visual system | Added `lib/widgets/botanical_art.dart` with welcome, journal, path and companion scenes. | Pure Flutter `CustomPainter`; no image assets. |
| Ambient layer | Extended `lib/widgets/warm_background.dart` with static corner fronds and paper grain. | Applied across the shell and onboarding. |
| Onboarding | Welcome artwork and ambient onboarding backdrop. | `welcome_step.dart`, `onboarding_scaffold.dart`. |
| Empty states | Journal empty card, Path no-intake hero and locked Companion artwork. | `journal_screen.dart`, `path_screen.dart`, `companion_screen.dart`. |
| Review flow | Added `web/review.html` with filled, welcome and no-intake launch paths. | Copied into the release build; HTTP 200 at audit time. |
| Documentation | Updated `README.md` and `PRD_COVERAGE.md`. | Native visual system, stage gates and post-MVP boundary recorded. |

Zero-cost design choice: the previously planned Runway asset generation was
replaced with local vector artwork. The build therefore needs **no paid credits**
and adds **no illustration payload** to the app.

## 4. Verification evidence

| Check | Result | Notes |
| --- | --- | --- |
| `flutter test` | ✅ Pass | 51 tests passed. |
| `flutter analyze` | ✅ No errors | 3 warnings and 7 info items remain, all pre-existing in Supabase/tooling files. No new artwork issues. |
| `flutter build web --release` | ✅ Pass | Release build produced in `build/web`; `main.dart.js` is 3.1 MB. |
| Edge rendering | ✅ Pass | Welcome, Home, Journal empty state, Path with/without intake, locked Companion and the 320px compact journal state. |
| Preview server | ✅ HTTP 200 | `http://127.0.0.1:8787/review.html` |
| 320px layout | ✅ Pass | Art scales without overflow; compact journal art stacks above the copy. |
| 1440px layout | ✅ Pass | Ambient fronds sit quietly behind the desktop shell. |
| Reduced motion | ✅ Pass | One-shot art reveal is skipped when reduced motion is enabled. |
| Accessibility | ✅ No new regression | Decorative art is excluded from semantics; existing 200% text tests pass. |

### Review in Edge

Open:

**http://127.0.0.1:8787/review.html**

Choose **Open the filled demo**, **Open the welcome screen**, or **Open the empty
Path and locked Companion**. The launcher only seeds browser-local demo data.

## 5. PRD coverage snapshot

Status definitions are the same as `PRD_COVERAGE.md`:

- ✅ Done locally and covered by the current app/tests.
- ◐ Partial — user-facing behaviour exists, but a production dependency,
  content set or acceptance criterion is missing.
- ⛔ Blocked — needs a service, credential, clinical/legal approval or ops team.
- ○ Not in this build — post-MVP or deliberately excluded.

| PRD section | Total | ✅ | ◐ | ⛔ | ○ |
| --- | ---: | ---: | ---: | ---: | ---: |
| 8.1 Account, identity and consent | 6 | 3 | 2 | 1 | 0 |
| 8.2 Intake and Personal Wellness Map | 7 | 5 | 1 | 0 | 1 |
| 8.3 Personalised path engine | 7 | 2 | 4 | 0 | 1 |
| 8.4 Daily check-in and mood tracking | 6 | 4 | 2 | 0 | 0 |
| 8.5 AI companion | 8 | 4 | 4 | 0 | 0 |
| 8.6 Content library | 5 | 1 | 4 | 0 | 0 |
| 8.7 Safety and crisis | 8 | 3 | 3 | 2 | 0 |
| 8.8 Privacy and data controls | 7 | 4 | 1 | 2 | 0 |
| 8.9 Notifications and engagement | 4 | 2 | 1 | 1 | 0 |
| 8.10 Payments and subscription | 4 | 0 | 0 | 4 | 0 |
| 8.11 Admin, content and operations | 5 | 0 | 0 | 5 | 0 |
| 8.12 Analytics and measurement | 4 | 1 | 2 | 1 | 0 |
| **Functional total** | **71** | **29** | **24** | **16** | **2** |

Non-functional areas: **12 total** — 1 ✅, 9 ◐, 2 ⛔, 0 ○.

> “Done” means implemented and covered by the local demo. It does not mean the
> production acceptance criteria, clinical sign-off or legal review are complete.

## 6. Findings

| ID | Finding | Severity | Status |
| --- | --- | --- | --- |
| A-01 | The visual gap is closed with a zero-cost native vector system. | Info | Resolved |
| A-02 | The PRD tracker omitted stage gates and the explicit post-MVP/out-of-scope boundary. | Medium | Resolved in `PRD_COVERAGE.md` |
| A-03 | Assisted human callback is not operational; “Talk to a human” opens static support/emergency-contact surfaces only. | High | Open |
| A-04 | P0 safety operations are missing: risk queue, assignment/SLA, feature flags and weekly incident review. | High | Open |
| A-05 | The content library is not clinically reviewed, versioned, 40–60 items, audio-enabled or fully faith/Pidgin-filtered. | High | Open |
| A-06 | No field-level journal encryption, secure key management or completed DPIA/NDPA review. | High | Open |
| A-07 | Admin console, CMS approval workflow and cohort analytics are absent. | High | Open |
| A-08 | Payments, trials, student verification and receipts are absent (P1 scope). | Medium | Open |
| A-09 | PDF export and intake retake/version history are absent. | Medium | Open |
| A-10 | OS notifications and WhatsApp/SMS fallback are absent; reminders are in-app only. | Medium | Open |
| A-11 | No measured cold-start, 3G, 2GB Android or real-device notification/quick-exit QA. | Medium | Open |
| A-12 | Production analytics taxonomy and independent A/B testing are absent. | Low | Open |

## 7. What is genuinely complete in the local demo

- Anonymous onboarding, age gate, pseudonym and layered consent.
- Nine-step intake with draft save/resume, safety routing and Wellness Map.
- Four-week personalised path, daily check-in, weekly reviews and progression.
- Bounded local companion with hard boundaries, session-only memory and crisis
  pause.
- Private local journal, export/reset, PIN lock, emergency contact, quick exit,
  reminders and privacy controls.
- Native botanical artwork and ambient design across the shell and key empty
  states.
- 51 automated tests, accessibility checks at 200% text and 320px, and a working
  release web build.

## 8. Recommended next sequence

### Now

1. Review the visual pass in Edge and approve or redirect the art direction.
2. Provide Supabase URL + anon key and Cloudflare deployment credentials.
3. Commission clinical advisor review of intake wording, screeners, risk scripts,
   the mission library and the adversarial suite.

### Before any public beta

4. Build the AI orchestration service, safety queue and assisted human-callback
   workflow with a 15-minute acknowledgement target.
5. Add field-level journal encryption, secure key management and complete the
   DPIA/NDPA review.
6. Expand the content library to 40–60 clinically reviewed items, add audio and
   complete Pidgin/faith filtering.
7. Add admin/CMS, feature flags, cohort analytics and the production event
   taxonomy.
8. Add PDF export, intake retake/version history, OS notifications and SMS/
   WhatsApp fallback.
9. Run real-device QA on 2GB Android hardware and 3G, including quick exit,
   notifications and TalkBack.

### Commercial scope

10. Add Paystack/Flutterwave payments, student verification, trial and receipts
    when the commercial launch is approved.

## 9. Audit conclusion

- **Design/visual review gate: PASS.**
- **Local demo regression gate: PASS.**
- **PRD G1 / production readiness: BLOCKED.**
- **PRD requirements omitted from tracking: none known.** The remaining work is
  explicitly recorded as partial, blocked or out of scope in `PRD_COVERAGE.md`.

The build is safe to review as a private local demo, not to release as a
clinical, crisis-response or production service.

## Appendix A — evidence locations

- Coverage tracker: `PRD_COVERAGE.md`
- Build documentation: `README.md`
- Native art: `lib/widgets/botanical_art.dart`
- Ambient background: `lib/widgets/warm_background.dart`
- Review launcher: `web/review.html` and `build/web/review.html`
- Release bundle: `build/web/main.dart.js`
- Edge screenshots (temporary):
  - `C:\Users\pc\AppData\Local\Temp\opencode\iwosan-art-welcome.png`
  - `C:\Users\pc\AppData\Local\Temp\opencode\iwosan-art-journal-empty.png`
  - `C:\Users\pc\AppData\Local\Temp\opencode\iwosan-art-path-no-intake.png`
  - `C:\Users\pc\AppData\Local\Temp\opencode\iwosan-art-companion-locked.png`
  - `C:\Users\pc\AppData\Local\Temp\opencode\iwosan-art-320-journal-empty.png`
  - `C:\Users\pc\AppData\Local\Temp\opencode\iwosan-art-final-desktop-home.png`

## Appendix B — working-tree note

This audit covers uncommitted work. The visual pass, documentation and review
launcher are not committed yet. Existing Supabase-related work was left untouched.
No commit, deployment or production configuration change was made as part of
this audit.

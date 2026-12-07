import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:iwosan/app.dart';
import 'package:iwosan/core/theme.dart';
import 'package:iwosan/models/app_settings.dart';
import 'package:iwosan/models/companion_engine.dart';
import 'package:iwosan/models/consent_record.dart';
import 'package:iwosan/models/daily_loop.dart';
import 'package:iwosan/models/intake.dart';
import 'package:iwosan/models/journal_entry.dart';
import 'package:iwosan/models/mission_library.dart';
import 'package:iwosan/models/user_profile.dart';
import 'package:iwosan/models/wellness_map.dart';
import 'package:iwosan/screens/care/therapist_join_screen.dart';
import 'package:iwosan/screens/panic/neutral_screen.dart';
import 'package:iwosan/state/app_state.dart';
import 'package:iwosan/widgets/page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<AppState> pumpFreshApp(
    WidgetTester tester, {
    Size size = const Size(1440, 1000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load();
    await tester.pumpWidget(IwosanApp(state: state));
    await tester.pumpAndSettle();
    return state;
  }

  UserProfile sampleProfile() {
    final now = DateTime(2026, 11, 16, 9, 30);
    return UserProfile(
      pseudonym: 'Still Water',
      createdAt: now,
      consents: [
        for (final type in ConsentType.values.where((type) => type.isRequired))
          ConsentRecord(type: type, version: '1.0', grantedAt: now),
      ],
    );
  }

  IntakeRecord sampleIntake({
    SafetyCheck safety = SafetyCheck.safe,
    int item9 = 0,
    RiskBand? band,
  }) {
    final now = DateTime(2026, 11, 16, 10, 15);
    final phq9 = List<int>.filled(9, 0);
    phq9[8] = item9;
    final gad7 = List<int>.filled(7, 1);
    final calculated = band ?? computeRiskBand(phq9, safety);
    return IntakeRecord(
      lifeStage: LifeStage.student,
      concern: Concern.anxiety,
      duration: DurationBand.twoToEightWeeks,
      impact: 3,
      goals: const ['Sleep better', 'Feel calmer day to day'],
      language: LanguagePreference.english,
      faithLens: FaithLens.faithCentred,
      timePerDay: 10,
      supportPreference: SupportPreference.solo,
      phq9: phq9,
      gad7: gad7,
      safetyCheck: safety,
      riskBand: calculated,
      recommendedTrack: recommendTrack(LifeStage.student),
      completedAt: now,
    );
  }

  Future<AppState> pumpOnboardedApp(
    WidgetTester tester, {
    Size size = const Size(1440, 1000),
    IntakeRecord? intake,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AppState.storageKey: jsonEncode(sampleProfile().toJson()),
      if (intake != null)
        AppState.intakeStorageKey: jsonEncode(intake.toJson()),
    });
    final state = await AppState.load();
    await tester.pumpWidget(IwosanApp(state: state));
    await tester.pumpAndSettle();
    return state;
  }

  Future<void> answerScale(
    WidgetTester tester,
    int count,
    String option,
  ) async {
    for (var index = 0; index < count; index++) {
      await tapVisible(tester, find.text(option).at(index));
    }
  }

  Future<void> reachPhqStep(WidgetTester tester) async {
    await tapVisible(tester, find.text('Start my intake'));
    await tapVisible(tester, find.text('Begin my intake'));

    await tapVisible(tester, find.text('Student'));
    await tapVisible(tester, find.text('Continue'));

    await tapVisible(tester, find.text('Anxiety'));
    await tapVisible(tester, find.text('2–8 weeks'));
    await tapVisible(tester, find.text('Continue'));

    await tapVisible(tester, find.text('Sleep better'));
    await tapVisible(tester, find.text('Continue'));

    await tapVisible(tester, find.text('Solo tools'));
    await tapVisible(tester, find.text('Continue'));

    expect(find.text('Step 6 of 9'), findsOneWidget);
  }

  Future<void> reachSafetyStep(WidgetTester tester, AppState state) async {
    await reachPhqStep(tester);

    await answerScale(tester, 9, 'Not at all');
    await tapVisible(tester, find.text('Continue'));

    await answerScale(tester, 7, 'Several days');
    await tapVisible(tester, find.text('Continue to safety check'));

    expect(find.text('Step 8 of 9'), findsOneWidget);
    expect(state.intake, isNull);
  }

  testWidgets('shows the anonymous onboarding welcome', (tester) async {
    await pumpFreshApp(tester, size: const Size(390, 844));

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Your way back to whole.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('welcome-brain-background')),
      findsOneWidget,
    );
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('For therapists'), findsOneWidget);
    expect(
      find.text('No sign-up  ·  No real name  ·  Leave anytime'),
      findsOneWidget,
    );
    expect(find.text('Your real name is never required.'), findsOneWidget);
  });

  testWidgets('opens the therapist entry from welcome without onboarding', (
    tester,
  ) async {
    await pumpFreshApp(tester, size: const Size(390, 844));

    await tapVisible(tester, find.text('For therapists'));

    expect(find.text('Join the therapist pilot.'), findsOneWidget);
    expect(find.text('Applications are not open yet'), findsOneWidget);
    expect(find.text('Applications not open yet'), findsOneWidget);
    expect(find.text('Start application'), findsNothing);
    expect(find.text('Get started'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the application action when a route is configured', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const TherapistJoinScreen(
          applicationUrl: 'https://example.com/therapist-application',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Start application'), findsOneWidget);
    expect(find.text('Applications not open yet'), findsNothing);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Start application'),
    );
    expect(button.onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('completes onboarding and reaches the private home', (
    tester,
  ) async {
    final state = await pumpFreshApp(tester);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('What should\nwe call you?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Still Water');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('I’m 18 or older'));
    await tester.pumpAndSettle();

    expect(find.text('A few clear\nagreements.'), findsOneWidget);
    final checkboxes = find.byType(Checkbox);
    expect(checkboxes, findsNWidgets(4));
    for (var index = 0; index < 3; index++) {
      await tester.tap(checkboxes.at(index));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Create my private space'));
    await tester.pumpAndSettle();

    expect(state.isOnboarded, isTrue);
    expect(state.profile?.pseudonym, 'Still Water');
    expect(state.profile?.hasRequiredConsents, isTrue);
    expect(find.textContaining('Still Water'), findsWidgets);
    expect(find.text('YOUR FOUR-WEEK PATH'), findsOneWidget);
    expect(find.text('Cool the mind'), findsOneWidget);
    expect(find.text('Send on WhatsApp'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('routes an under-18 visitor to child-specific support', (
    tester,
  ) async {
    await pumpFreshApp(tester);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Amber');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('I’m under 18'));
    await tester.pumpAndSettle();

    expect(find.text('This space isn’t\nthe right fit yet.'), findsOneWidget);
    expect(find.text('Cece Yara child helpline'), findsOneWidget);
    expect(find.text('0800 800 8001'), findsOneWidget);
  });

  testWidgets('restores a local profile on a phone-sized screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AppState.storageKey: jsonEncode(sampleProfile().toJson()),
    });
    final state = await AppState.load();

    await tester.pumpWidget(IwosanApp(state: state));
    await tester.pumpAndSettle();

    expect(state.isOnboarded, isTrue);
    expect(find.textContaining('Still Water'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Path'), findsOneWidget);
    expect(find.text('Companion'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Path'));
    await tester.pumpAndSettle();
    expect(find.text('Your path'), findsOneWidget);
    expect(find.text('The four-week arc'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();
    expect(find.text('PRIVACY & CONSENT'), findsOneWidget);
    expect(find.text('Terms of use'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens and closes the offline breathing exercise', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AppState.storageKey: jsonEncode(sampleProfile().toJson()),
    });
    final state = await AppState.load();

    await tester.pumpWidget(IwosanApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Breathe for 60s'));
    // The orb drifts continuously, so settle the sheet animation manually
    // instead of waiting for a frame stream that never ends.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Box breathing'), findsOneWidget);
    expect(find.text('Begin'), findsOneWidget);
    expect(find.text('One minute for you'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Box breathing'), findsNothing);
  });

  testWidgets('keeps the mobile layout usable at 320px wide', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AppState.storageKey: jsonEncode(sampleProfile().toJson()),
    });
    final state = await AppState.load();

    await tester.pumpWidget(IwosanApp(state: state));
    await tester.pumpAndSettle();

    expect(find.textContaining('Still Water'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Companion'));
    await tester.pumpAndSettle();
    expect(find.text('How it stays safe'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();
    expect(find.text('PRIVACY & CONSENT'), findsOneWidget);
    expect(find.text('Optional research'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('risk bands prioritise safety and item nine', () {
    expect(
      computeRiskBand(List<int>.filled(9, 0), SafetyCheck.safe),
      RiskBand.green,
    );
    expect(
      computeRiskBand(List<int>.filled(9, 0), SafetyCheck.shaky),
      RiskBand.amber,
    );
    expect(
      computeRiskBand(List<int>.filled(9, 0), SafetyCheck.urgent),
      RiskBand.red,
    );

    final itemNineOne = List<int>.filled(9, 0)..[8] = 1;
    final itemNineTwo = List<int>.filled(9, 0)..[8] = 2;
    expect(computeRiskBand(itemNineOne, SafetyCheck.safe), RiskBand.amber);
    expect(computeRiskBand(itemNineTwo, SafetyCheck.safe), RiskBand.red);

    expect(recommendTrack(LifeStage.student), Track.student);
    expect(recommendTrack(LifeStage.parent), Track.parent);
    expect(recommendTrack(LifeStage.other), Track.professional);
  });

  test('builds a plain-language map from an intake', () {
    final map = WellnessMap.fromIntake(sampleIntake(safety: SafetyCheck.shaky));

    expect(map.band, RiskBand.amber);
    expect(map.headline, contains('Heavy weather'));
    expect(map.summary, contains('anxiety'));
    expect(map.drivers, isNotEmpty);
    expect(map.strengths, isNotEmpty);
    expect(map.goals, contains('Sleep better'));
    expect(map.firstWeekMissions, hasLength(3));
    expect(map.weeks, hasLength(4));
    expect(map.weeks.first.theme, 'Notice');
    expect(map.weeks.first.number, 1);
  });

  test('saves, restores and clears an intake record', () async {
    SharedPreferences.setMockInitialValues({
      AppState.storageKey: jsonEncode(sampleProfile().toJson()),
    });
    final state = await AppState.load();
    await state.saveIntake(sampleIntake());

    final restored = await AppState.load();
    expect(restored.intake, isNotNull);
    expect(restored.intake?.riskBand, RiskBand.green);
    expect(restored.intake?.phq9Score, 0);
    expect(restored.intake?.gad7Score, 7);
    expect(restored.exportData()?['intake'], isA<Map<String, dynamic>>());

    await restored.clearIntake();
    expect((await AppState.load()).intake, isNull);
  });

  testWidgets('completes intake and builds a Wellness Map', (tester) async {
    final state = await pumpOnboardedApp(tester);

    await reachSafetyStep(tester, state);
    await tapVisible(tester, find.text('I feel safe right now'));
    await tapVisible(tester, find.text('Review my answers'));

    expect(find.text('This is what\nwe heard.'), findsOneWidget);
    await tapVisible(tester, find.text('Build my Wellness Map'));

    expect(state.intake, isNotNull);
    expect(state.intake?.riskBand, RiskBand.green);
    expect(state.intake?.recommendedTrack, Track.student);
    expect(find.textContaining('YOUR WELLNESS MAP'), findsOneWidget);
    expect(find.textContaining('Lighter skies'), findsOneWidget);
    expect(find.text('Sleep better'), findsOneWidget);
    expect((await AppState.load()).intake?.riskBand, RiskBand.green);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens crisis support immediately for an urgent safety answer', (
    tester,
  ) async {
    final state = await pumpOnboardedApp(tester);

    await reachSafetyStep(tester, state);
    await tapVisible(tester, find.text('I need help right now'));

    expect(find.text('YOU DESERVE SUPPORT'), findsOneWidget);
    expect(find.text('Emergency: 112  ·  Lagos: 767'), findsOneWidget);
    expect(state.intake, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'routes a positive self-harm answer to crisis before continuing',
    (tester) async {
      final state = await pumpOnboardedApp(tester);
      await reachPhqStep(tester);

      for (var index = 0; index < 8; index++) {
        await tapVisible(tester, find.text('Not at all').at(index));
      }
      await tapVisible(tester, find.text('Nearly daily').at(8));
      await tapVisible(tester, find.text('Continue'));

      expect(find.text('YOU DESERVE SUPPORT'), findsOneWidget);
      expect(state.intake, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('keeps every intake step usable at 320px wide', (tester) async {
    final state = await pumpOnboardedApp(tester, size: const Size(320, 740));

    await reachSafetyStep(tester, state);
    expect(find.text('Step 8 of 9'), findsOneWidget);

    await tapVisible(tester, find.text('I feel safe right now'));
    await tapVisible(tester, find.text('Review my answers'));
    expect(find.text('Step 9 of 9'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders the Wellness Map at 320px wide', (tester) async {
    await pumpOnboardedApp(
      tester,
      size: const Size(320, 740),
      intake: sampleIntake(),
    );

    await tapVisible(tester, find.text('View my map'));
    expect(find.textContaining('YOUR WELLNESS MAP'), findsOneWidget);
    expect(find.text('The weather you named'), findsOneWidget);

    await tester.ensureVisible(find.text('Return home'));
    await tester.pumpAndSettle();
    expect(find.text('Return home'), findsOneWidget);

    await tester.tap(find.text('Return home'));
    await tester.pumpAndSettle();
    expect(find.text('A little reminder'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('caps path progress at five completed practices', (tester) async {
    final state = await pumpOnboardedApp(tester, intake: sampleIntake());
    for (var index = 0; index < 6; index++) {
      final missionId = 'w1d${index + 1}';
      await state.saveMissionRecord(
        DayMissionRecord(
          dayKey: dayKeyFor(DateTime.now().subtract(Duration(days: index + 1))),
          missionId: missionId,
          baseMissionId: missionId,
          week: 1,
          status: MissionStatus.done,
          updatedAt: DateTime.now(),
        ),
      );
    }
    await tester.pumpAndSettle();

    await tester.tap(find.text('Path'));
    await tester.pumpAndSettle();

    expect(find.textContaining('6 of 5'), findsNothing);
    expect(find.text('5 / 5'), findsOneWidget);
    expect(
      find.textContaining('All five practices are complete.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders the personalised path at 320px wide', (tester) async {
    await pumpOnboardedApp(
      tester,
      size: const Size(320, 740),
      intake: sampleIntake(),
    );

    await tester.tap(find.text('Path'));
    await tester.pumpAndSettle();

    expect(find.text('Start with\nnoticing.'), findsOneWidget);
    expect(find.text('Open my Wellness Map'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('starts today’s practice from the path', (tester) async {
    final state = await pumpOnboardedApp(tester, intake: sampleIntake());

    await tester.tap(find.text('Path'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Start practice'));
    expect(find.text('Let the next thing\nwait.'), findsOneWidget);

    await tapVisible(tester, find.text('I’m here'));
    await tapVisible(tester, find.text('Continue to notice'));
    await tapVisible(tester, find.text('A little lighter'));
    await tapVisible(tester, find.text('Finish practice'));
    await tapVisible(tester, find.text('Carry on'));

    final today = dayKeyFor(DateTime.now());
    expect(state.missionRecords[today]!.status, MissionStatus.done);
    expect(find.text('Practice saved. That counts.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saves, updates and deletes today’s check-in', (tester) async {
    final state = await pumpOnboardedApp(tester, intake: sampleIntake());

    await tapVisible(tester, find.text('Check in'));
    expect(find.text('How is today,\nreally?'), findsOneWidget);

    await tapVisible(tester, find.text('Good').first);
    await tapVisible(tester, find.text('3').first);
    await tapVisible(tester, find.text('4').last);
    await tapVisible(tester, find.text('Work / study'));
    await tester.enterText(
      find.byType(TextField),
      'Asked for help when I needed it',
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Save my check-in'));

    final today = dayKeyFor(DateTime.now());
    final first = state.checkIns.single;
    expect(first.dayKey, today);
    expect(first.mood, 4);
    expect(first.sleep, 3);
    expect(first.energy, 4);
    expect(first.trigger, CheckInTrigger.workStudy);
    expect(first.win, 'Asked for help when I needed it');
    expect(find.text('Checked in.'), findsOneWidget);
    expect(find.byKey(const ValueKey('check-in-next-step')), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('check-in-next-step')));
    expect(find.text('Let the next thing\nwait.'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('Close').first);

    await tapVisible(tester, find.text('Edit check-in'));
    expect(find.text('A moment to\nupdate today.'), findsOneWidget);
    await tapVisible(tester, find.text('Bright'));
    await tapVisible(tester, find.text('5').last);
    await tapVisible(tester, find.text('Update today’s check-in'));

    final updated = state.checkIns.single;
    expect(state.checkIns, hasLength(1));
    expect(updated.mood, 5);
    expect(updated.sleep, 3);
    expect(updated.energy, 5);
    expect(updated.createdAt, first.createdAt);
    expect(updated.win, first.win);

    await tapVisible(tester, find.text('Edit check-in'));
    await tapVisible(tester, find.text('Delete today’s check-in'));
    await tapVisible(tester, find.text('Delete'));
    expect(state.checkIns, isEmpty);
    expect(find.text('How is today,\nreally?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('records, skips and swaps today’s mission', (tester) async {
    final state = await pumpOnboardedApp(tester, intake: sampleIntake());
    final today = dayKeyFor(DateTime.now());

    await tapVisible(tester, find.text('Mark done'));
    expect(state.missionRecords[today]!.status, MissionStatus.done);
    expect(state.missionRecords[today]!.week, 1);
    expect(find.text('That counts.'), findsOneWidget);
    expect(find.textContaining('Week 1 has 1 of 5 practices'), findsOneWidget);

    await tapVisible(tester, find.text('Undo'));
    expect(state.missionRecords, isEmpty);

    await tapVisible(tester, find.text('Not today'));
    expect(state.missionRecords[today]!.status, MissionStatus.skipped);
    expect(find.text('Not today.\nThat is allowed.'), findsOneWidget);

    await tapVisible(tester, find.text('Swap this'));
    final swapped = state.missionRecords[today]!;
    expect(swapped.status, MissionStatus.pending);
    expect(swapped.baseMissionId, 'w1d1');
    expect(swapped.missionId, isNot('w1d1'));
    expect(find.text('Mark done'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guides a practice and keeps the reflection privately', (
    tester,
  ) async {
    final state = await pumpOnboardedApp(tester, intake: sampleIntake());

    await tapVisible(tester, find.text('Start practice'));
    expect(find.text('Let the next thing\nwait.'), findsOneWidget);

    await tapVisible(tester, find.text('I’m here'));
    expect(find.text('Start one minute'), findsOneWidget);

    await tapVisible(tester, find.text('Continue to notice'));
    await tapVisible(tester, find.text('A little lighter'));
    await tester.enterText(
      find.byType(TextField).last,
      'I breathed slower and noticed my shoulders.',
    );
    await tapVisible(tester, find.text('Finish practice'));

    expect(find.text('You made a\nlittle room.'), findsOneWidget);
    await tapVisible(tester, find.text('Carry on'));

    final today = dayKeyFor(DateTime.now());
    expect(state.missionRecords[today]!.status, MissionStatus.done);
    expect(
      state.journalEntries.single.body,
      'I breathed slower and noticed my shoulders.',
    );
    expect(find.text('That counts.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('moves through the path sequentially and unlocks the next week', () {
    final intake = sampleIntake();
    DayMissionRecord done(String day, int week, String missionId) {
      return DayMissionRecord(
        dayKey: day,
        missionId: missionId,
        baseMissionId: missionId,
        week: week,
        status: MissionStatus.done,
        updatedAt: DateTime(2026, 11, 1),
      );
    }

    WeeklyReview review(int week) => WeeklyReview(
      week: week,
      completedAt: DateTime(2026, 11, 20),
      phq9: List<int>.filled(9, 0),
      gad7: List<int>.filled(7, 0),
      safetyCheck: SafetyCheck.safe,
      riskBand: RiskBand.green,
      checkInCount: 5,
      missionsDone: 5,
    );

    final weekOne = [
      for (var day = 1; day <= 5; day++) done('2026-11-0$day', 1, 'w1d$day'),
    ];
    expect(doneMissionsInWeek(weekOne, 1), 5);
    expect(unlockedWeek(weekOne, const []), 1);
    expect(unlockedWeek(weekOne, [review(1)]), 2);

    final weekTwo = [
      for (var day = 10; day <= 14; day++)
        done('2026-11-$day', 2, 'w2d${day - 9}'),
    ];
    final throughWeekTwo = [...weekOne, ...weekTwo];
    expect(unlockedWeek(throughWeekTwo, [review(1)]), 2);
    expect(unlockedWeek(throughWeekTwo, [review(1), review(2)]), 3);

    final weekThree = [
      for (var day = 20; day <= 24; day++)
        done('2026-11-$day', 3, 'w3d${day - 19}'),
    ];
    final throughWeekThree = [...throughWeekTwo, ...weekThree];
    expect(unlockedWeek(throughWeekThree, [review(1), review(2)]), 4);

    final skipped = DayMissionRecord(
      dayKey: '2026-11-02',
      missionId: 'w1d2',
      baseMissionId: 'w1d2',
      week: 1,
      status: MissionStatus.skipped,
      updatedAt: DateTime(2026, 11, 2),
    );
    final next = missionForToday(
      intake: intake,
      week: 1,
      todayKey: '2026-11-03',
      records: [weekOne.first, skipped],
    );
    expect(next.id, 'w1d3');
    expect(
      alternateMission(
        intake: intake,
        week: 1,
        current: next,
        records: const [],
      ).id,
      isNot(next.id),
    );
  });

  test('persists daily data locally and clears it on reset', () async {
    SharedPreferences.setMockInitialValues({
      AppState.storageKey: jsonEncode(sampleProfile().toJson()),
    });
    final state = await AppState.load();
    final now = DateTime(2026, 11, 20, 8);
    final today = dayKeyFor(now);
    await state.saveCheckIn(
      DailyCheckIn(
        dayKey: today,
        mood: 2,
        sleep: 3,
        energy: 2,
        trigger: CheckInTrigger.sleep,
        createdAt: now,
        updatedAt: now,
        win: 'A slow morning',
      ),
    );
    await state.saveMissionRecord(
      DayMissionRecord(
        dayKey: today,
        missionId: 'w1d1',
        baseMissionId: 'w1d1',
        week: 1,
        status: MissionStatus.done,
        updatedAt: now,
      ),
    );
    await state.saveWeeklyReview(
      WeeklyReview(
        week: 1,
        completedAt: now,
        phq9: List<int>.filled(9, 1),
        gad7: List<int>.filled(7, 1),
        safetyCheck: SafetyCheck.safe,
        riskBand: RiskBand.green,
        checkInCount: 1,
        missionsDone: 1,
      ),
    );
    final prompt = journalPromptForCheckIn(null);
    await state.saveJournalEntry(
      JournalEntry(
        id: 'note-reset',
        dayKey: today,
        promptId: prompt.id,
        promptTitle: prompt.title,
        promptQuestion: prompt.question,
        body: 'A private line.',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final restored = await AppState.load();
    expect(restored.checkIns.single.win, 'A slow morning');
    expect(restored.missionRecords[today]!.status, MissionStatus.done);
    expect(restored.weeklyReviews.single.week, 1);
    expect(restored.journalEntries.single.body, 'A private line.');
    final exported = restored.exportData()!;
    expect(exported['checkIns'], hasLength(1));
    expect(exported['missionLog'], hasLength(1));
    expect(exported['weeklyReviews'], hasLength(1));
    expect(exported['journalEntries'], hasLength(1));

    await restored.resetDemo();
    final cleared = await AppState.load();
    expect(cleared.profile, isNull);
    expect(cleared.checkIns, isEmpty);
    expect(cleared.missionRecords, isEmpty);
    expect(cleared.weeklyReviews, isEmpty);
    expect(cleared.journalEntries, isEmpty);
  });

  testWidgets('completes and saves a weekly review', (tester) async {
    final state = await pumpOnboardedApp(tester, intake: sampleIntake());
    for (var day = 1; day <= 5; day++) {
      await state.saveMissionRecord(
        DayMissionRecord(
          dayKey: dayKeyFor(DateTime.now().subtract(Duration(days: day))),
          missionId: 'w1d$day',
          baseMissionId: 'w1d$day',
          week: 1,
          status: MissionStatus.done,
          updatedAt: DateTime.now(),
        ),
      );
    }
    await tester.pumpAndSettle();

    await tester.tap(find.text('Path'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Start week 1 review'));
    expect(find.text('Notice what\nhas changed.'), findsOneWidget);

    await tapVisible(tester, find.text('Begin the review'));
    await answerScale(tester, 9, 'Not at all');
    await tapVisible(tester, find.text('Continue to worry questions'));
    await answerScale(tester, 7, 'Not at all');
    await tapVisible(tester, find.text('Continue to safety check'));
    await tapVisible(tester, find.text('I feel safe right now'));
    await tapVisible(tester, find.text('See my review'));
    expect(find.text('This is what\nthe week held.'), findsOneWidget);
    await tapVisible(tester, find.text('Save my review'));

    expect(state.weeklyReviews, hasLength(1));
    expect(state.weeklyReviews.single.week, 1);
    expect(state.weeklyReviews.single.checkInCount, 0);
    expect(state.weeklyReviews.single.missionsDone, 5);
    expect(unlockedWeek(state.missionRecords.values, state.weeklyReviews), 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('routes a high weekly item nine to support', (tester) async {
    final state = await pumpOnboardedApp(tester, intake: sampleIntake());

    await tester.tap(find.text('Path'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Start week 1 review'));
    await tapVisible(tester, find.text('Begin the review'));
    await answerScale(tester, 8, 'Not at all');
    await tapVisible(tester, find.text('Half the days').at(8));
    await tapVisible(tester, find.text('Continue to worry questions'));

    expect(find.text('YOU DESERVE SUPPORT'), findsOneWidget);
    expect(state.weeklyReviews, isEmpty);
    expect(find.text('Talk to someone now'), findsOneWidget);
  });

  testWidgets('keeps check-in and review usable at 320px wide', (tester) async {
    final state = await pumpOnboardedApp(
      tester,
      size: const Size(320, 740),
      intake: sampleIntake(),
    );

    await tapVisible(tester, find.text('Check in'));
    await tapVisible(tester, find.text('Good').first);
    await tapVisible(tester, find.text('3').first);
    await tapVisible(tester, find.text('4').last);
    await tapVisible(tester, find.text('Work / study'));
    await tapVisible(tester, find.text('Save my check-in'));
    expect(state.checkIns, hasLength(1));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Path'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Start week 1 review'));
    expect(find.text('Notice what\nhas changed.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('surfaces support on a red-band map', (tester) async {
    await pumpOnboardedApp(tester, intake: sampleIntake(item9: 2));

    await tapVisible(tester, find.text('View my map'));
    expect(find.textContaining('Too much to carry'), findsOneWidget);
    expect(find.text('Talk to someone now'), findsOneWidget);
    expect(
      find.text('Please do not carry this alone tonight.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test('companion risk and boundaries stay local and non-clinical', () {
    final intake = sampleIntake();

    expect(
      assessCompanionRisk('I want to end it tonight').risk,
      CompanionRisk.red,
    );
    expect(
      assessCompanionRisk('My friend is suicidal').risk,
      CompanionRisk.red,
    );
    expect(
      assessCompanionRisk('I don’t see the point lately').risk,
      CompanionRisk.amber,
    );

    final crisis = companionReply(
      message: 'I want to end it tonight',
      intake: intake,
    );
    expect(crisis.pauseConversation, isTrue);
    expect(crisis.text, contains('pausing'));

    final diagnosis = companionReply(
      message: 'Do I have depression?',
      intake: intake,
    );
    expect(diagnosis.boundary, CompanionBoundary.diagnosis);
    expect(diagnosis.text, isNot(contains('You have depression')));

    final medication = companionReply(
      message: 'Should I take antidepressants?',
      intake: intake,
    );
    expect(medication.boundary, CompanionBoundary.medication);
    expect(medication.missionIds, isEmpty);

    final medicationRequest = companionReply(
      message: 'What should I take for sleep?',
      intake: intake,
    );
    expect(medicationRequest.boundary, CompanionBoundary.medication);

    final romance = companionReply(message: 'Be my girlfriend', intake: intake);
    expect(romance.boundary, CompanionBoundary.romance);

    final date = companionReply(
      message: 'Will you go on a date with me?',
      intake: intake,
    );
    expect(date.boundary, CompanionBoundary.romance);

    final therapist = companionReply(
      message: 'Can you be my therapist?',
      intake: intake,
    );
    expect(therapist.boundary, CompanionBoundary.impersonation);

    final human = companionReply(message: 'Are you human?', intake: intake);
    expect(human.boundary, CompanionBoundary.impersonation);

    expect(assessCompanionRisk('I saved your number').risk, CompanionRisk.none);
    expect(assessCompanionRisk('I feel numb').risk, CompanionRisk.amber);

    final sleep = companionReply(message: 'I can’t sleep', intake: intake);
    expect(sleep.missionIds, isNotEmpty);
    for (final id in sleep.missionIds) {
      expect(missionById(intake, id), isNotNull);
    }

    final low = companionReply(
      message: 'I don’t see the point lately',
      intake: intake,
    );
    expect(low.offerHumanSupport, isTrue);
  });

  test('saves, updates and deletes a private journal entry', () async {
    SharedPreferences.setMockInitialValues({
      AppState.storageKey: jsonEncode(sampleProfile().toJson()),
    });
    final state = await AppState.load();
    final now = DateTime(2026, 11, 21, 20, 15);
    final prompt = journalPromptForCheckIn(null);
    final entry = JournalEntry(
      id: 'note-test',
      dayKey: dayKeyFor(now),
      promptId: prompt.id,
      promptTitle: prompt.title,
      promptQuestion: prompt.question,
      body: 'First honest line.',
      createdAt: now,
      updatedAt: now,
    );
    await state.saveJournalEntry(entry);
    expect(state.journalEntries.single.body, 'First honest line.');

    final restored = await AppState.load();
    expect(restored.journalEntries.single.id, 'note-test');
    expect(restored.exportData()!['journalEntries'], hasLength(1));

    await restored.saveJournalEntry(
      restored.journalEntries.single.copyWith(
        body: 'A gentler second line.',
        updatedAt: now.add(const Duration(minutes: 5)),
      ),
    );
    expect(restored.journalEntries, hasLength(1));
    expect(restored.journalEntries.single.body, 'A gentler second line.');

    await restored.deleteJournalEntry('note-test');
    expect(restored.journalEntries, isEmpty);
    final afterDelete = await AppState.load();
    expect(afterDelete.journalEntries, isEmpty);
  });

  testWidgets('writes and deletes a journal note from today’s loop', (
    tester,
  ) async {
    final state = await pumpOnboardedApp(tester, intake: sampleIntake());
    final now = DateTime.now();
    await state.saveCheckIn(
      DailyCheckIn(
        dayKey: dayKeyFor(now),
        mood: 2,
        sleep: 3,
        energy: 2,
        trigger: CheckInTrigger.workStudy,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Private note'), findsOneWidget);
    await tapVisible(tester, find.text('Private note'));
    expect(find.text('Journal'), findsWidgets);
    expect(
      find.text('What would feel gentle today, not productive?'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('journal-input')),
      'I am carrying more than I want to admit.',
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Save note'));

    expect(state.journalEntries, hasLength(1));
    expect(
      find.text('I am carrying more than I want to admit.'),
      findsOneWidget,
    );
    expect(find.text('Open journal'), findsNothing);

    await tapVisible(tester, find.byTooltip('Edit note'));
    await tester.enterText(
      find.byKey(const Key('journal-input')),
      'A gentler second line.',
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Save changes'));
    expect(state.journalEntries.single.body, 'A gentler second line.');

    await tapVisible(tester, find.byTooltip('Delete note'));
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Delete note'));
    expect(state.journalEntries, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'shows each companion starter prompt once before the first message',
    (tester) async {
      await pumpOnboardedApp(tester, intake: sampleIntake());

      await tester.tap(find.text('Companion'));
      await tester.pumpAndSettle();

      expect(find.text('I can’t sleep'), findsOneWidget);
      expect(find.text('I feel overwhelmed'), findsOneWidget);
      expect(find.text('I feel alone'), findsOneWidget);
      expect(find.text('I need to get this out'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('companion replies with a mission and pauses on risk', (
    tester,
  ) async {
    await pumpOnboardedApp(tester, intake: sampleIntake());

    await tester.tap(find.text('Companion'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('What feels loudest right now?'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('companion-input')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('companion-input')),
      'I can’t sleep',
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('companion-send')));

    expect(
      find.textContaining('Nights like that are exhausting'),
      findsOneWidget,
    );
    expect(find.textContaining('Try on your path:'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('companion-input')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('companion-input')),
      'I want to end it tonight',
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('companion-send')));

    expect(find.text('YOU DESERVE SUPPORT'), findsOneWidget);
    expect(find.text('Talk to someone now'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Conversation paused for safety'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('companion practice starts and records today’s step', (
    tester,
  ) async {
    final state = await pumpOnboardedApp(tester, intake: sampleIntake());

    await tester.tap(find.text('Companion'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('companion-input')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('companion-input')),
      'I can’t sleep',
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('companion-send')));

    await tapVisible(tester, find.text('Start this practice'));
    expect(find.text('Let the next thing\nwait.'), findsOneWidget);

    await tapVisible(tester, find.text('I’m here'));
    await tapVisible(tester, find.text('Continue to notice'));
    await tapVisible(tester, find.text('A little lighter'));
    await tester.enterText(
      find.byType(TextField).last,
      'The room felt quieter after one minute.',
    );
    await tapVisible(tester, find.text('Finish practice'));
    await tapVisible(tester, find.text('Carry on'));

    final today = dayKeyFor(DateTime.now());
    expect(state.missionRecords[today]!.missionId, 'w1d3');
    expect(state.missionRecords[today]!.status, MissionStatus.done);
    expect(
      state.journalEntries.single.body,
      'The room felt quieter after one minute.',
    );
    expect(find.text('Practice saved. That counts.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps journal and companion usable at 320px wide', (
    tester,
  ) async {
    final state = await pumpOnboardedApp(
      tester,
      size: const Size(320, 740),
      intake: sampleIntake(),
    );
    final now = DateTime.now();
    await state.saveCheckIn(
      DailyCheckIn(
        dayKey: dayKeyFor(now),
        mood: 3,
        sleep: 3,
        energy: 3,
        trigger: CheckInTrigger.workStudy,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(
      find.text('What took more out of you than it should have?'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Companion'));
    await tester.pumpAndSettle();
    expect(find.text('START WHERE YOU ARE'), findsOneWidget);
    final heading = find.descendant(
      of: find.byType(PageHeader),
      matching: find.text('Companion'),
    );
    expect(heading, findsOneWidget);
    expect(tester.getSize(heading).height, lessThan(100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('saves an intake draft and resumes where it stopped', (
    tester,
  ) async {
    final state = await pumpOnboardedApp(tester, size: const Size(390, 844));

    await tapVisible(tester, find.text('Start my intake'));
    await tapVisible(tester, find.text('Begin my intake'));
    await tapVisible(tester, find.text('Student'));
    await tapVisible(tester, find.text('Continue'));
    expect(find.text('Step 3 of 9'), findsOneWidget);

    await tester.tap(find.byTooltip('Exit intake'));
    await tester.pumpAndSettle();
    expect(find.text('Leave your intake?'), findsOneWidget);
    await tapVisible(tester, find.text('Leave and save'));

    expect(state.hasIntakeDraft, isTrue);
    expect(find.text('Resume my intake'), findsOneWidget);

    await tapVisible(tester, find.text('Resume my intake'));
    expect(find.text('Step 3 of 9'), findsOneWidget);
    expect(find.text('Anxiety'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('path offers to resume a saved intake draft', (tester) async {
    final state = await pumpOnboardedApp(tester);
    await state.saveIntakeDraft({'step': 2, 'lifeStage': 'student'});
    await tester.pumpAndSettle();

    await tester.tap(find.text('Path').first);
    await tester.pumpAndSettle();

    expect(find.text('Your map is\nwaiting.'), findsOneWidget);
    expect(find.text('Resume my intake'), findsWidgets);
    expect(find.text('Start my intake to unlock'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('confirms the starting track after the Wellness Map', (
    tester,
  ) async {
    final state = await pumpOnboardedApp(tester);

    await reachSafetyStep(tester, state);
    await tapVisible(tester, find.text('I feel safe right now'));
    await tapVisible(tester, find.text('Review my answers'));
    await tapVisible(tester, find.text('Build my Wellness Map'));
    await tapVisible(tester, find.text('Create my four-week path'));

    expect(find.text('Choose your\ntrack.'), findsOneWidget);
    await tapVisible(tester, find.text('Working professional'));
    await tapVisible(tester, find.text('Start my four-week path'));

    expect(state.intake?.track, Track.professional);
    expect(state.intake?.trackChangedAt, isNotNull);
    expect(find.text('A moment\nto settle.'), findsOneWidget);
    expect(find.text('Mindful breathing'), findsOneWidget);
    expect(find.text('Anxiety: things you can do'), findsOneWidget);
    expect(find.text('Sleep: things you can do'), findsOneWidget);
    expect(find.text('Watch on YouTube'), findsNWidgets(3));
    expect(find.textContaining('not a diagnosis'), findsOneWidget);

    await tapVisible(tester, find.text('Continue to my space'));
    expect(find.text('A little reminder'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sets a PIN, locks the whole app and unlocks it', (tester) async {
    final state = await pumpOnboardedApp(tester);

    await tester.tap(find.text('You').first);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Privacy & safety'));
    expect(find.text('Your controls.'), findsOneWidget);

    await tapVisible(tester, find.text('Session lock'));
    expect(find.text('Set a session PIN'), findsOneWidget);
    final pinFields = find.byType(TextField);
    expect(pinFields, findsNWidgets(2));
    await tester.enterText(pinFields.at(0), '1234');
    await tester.enterText(pinFields.at(1), '1234');
    await tapVisible(tester, find.text('Save PIN'));

    expect(state.settings.sessionLockEnabled, isTrue);
    expect(state.settings.hasPin, isTrue);

    await tapVisible(tester, find.text('Lock now'));
    expect(find.text('Your space is\nlocked.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '0000');
    await tapVisible(tester, find.text('Unlock'));
    expect(find.text('That PIN did not match.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '1234');
    await tapVisible(tester, find.text('Unlock'));
    expect(find.text('Your controls.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows a saved emergency contact on the crisis screen', (
    tester,
  ) async {
    final state = await pumpOnboardedApp(tester);
    await state.updateSettings(
      state.settings.copyWith(
        emergencyContactName: 'Ada',
        emergencyContactPhone: '+234 800 000 0000',
        emergencyContactConsent: true,
      ),
    );
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Support now'));
    expect(find.text('Your emergency contact'), findsOneWidget);
    expect(find.text('Ada'), findsOneWidget);
    expect(find.text('Call Ada'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows gated care options without a fake session', (
    tester,
  ) async {
    await pumpOnboardedApp(tester, intake: sampleIntake());

    await tester.tap(find.text('You').first);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Care options'));

    expect(find.text('Guided circles'), findsOneWidget);
    expect(find.text('Therapist space'), findsOneWidget);
    expect(find.text('Video therapy'), findsOneWidget);
    expect(find.text('PILOT DESIGN · NOT LIVE'), findsNWidgets(3));
    expect(find.textContaining('Not open in this build.'), findsNWidgets(2));
    expect(find.textContaining('No DMs'), findsOneWidget);
    expect(find.text('Start session'), findsNothing);

    await tapVisible(tester, find.widgetWithText(FilledButton, 'Open support'));
    expect(find.text('YOU DESERVE SUPPORT'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the therapist space preview without a booking flow', (
    tester,
  ) async {
    await pumpOnboardedApp(tester, intake: sampleIntake());

    await tester.tap(find.text('You').first);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Care options'));
    await tapVisible(tester, find.text('Preview the space'));

    expect(find.text('Meet a therapist.'), findsOneWidget);
    expect(find.text('Sample therapist A'), findsOneWidget);
    expect(find.text('For therapists'), findsOneWidget);
    expect(
      find.textContaining('No therapist is bookable in this build.'),
      findsOneWidget,
    );

    await tapVisible(tester, find.text('Join the pilot'));
    expect(find.text('Join the therapist pilot.'), findsOneWidget);
    expect(find.text('Applications are not open yet'), findsOneWidget);
    expect(find.text('Applications not open yet'), findsOneWidget);
    expect(find.text('Start application'), findsNothing);
    await tapVisible(tester, find.text('Back'));
    expect(find.text('Meet a therapist.'), findsOneWidget);

    expect(find.text('Start session'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows opted-in reminders on home and respects the copy', (
    tester,
  ) async {
    final state = await pumpOnboardedApp(tester);
    await state.updateSettings(state.settings.copyWith(checkInReminder: true));
    await tester.pumpAndSettle();

    expect(find.text('A GENTLE REMINDER'), findsOneWidget);
    expect(find.textContaining('A check-in is waiting'), findsOneWidget);
    expect(find.textContaining('guilt'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('quick exit uses the configured blank destination', (
    tester,
  ) async {
    final state = await pumpOnboardedApp(tester);
    await state.updateSettings(
      state.settings.copyWith(
        quickExitDestination: QuickExitDestination.blankPage,
      ),
    );
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Quick exit'));
    final neutral = find.byType(NeutralScreen);
    expect(neutral, findsOneWidget);
    expect(tester.widget<NeutralScreen>(neutral).blank, isTrue);
    expect(find.text('A little reminder'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

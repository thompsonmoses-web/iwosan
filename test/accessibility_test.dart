import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:iwosan/app.dart';
import 'package:iwosan/core/theme.dart';
import 'package:iwosan/models/consent_record.dart';
import 'package:iwosan/models/daily_loop.dart';
import 'package:iwosan/models/intake.dart';
import 'package:iwosan/models/journal_entry.dart';
import 'package:iwosan/models/user_profile.dart';
import 'package:iwosan/screens/daily/check_in_screen.dart';
import 'package:iwosan/screens/intake/post_intake_video_screen.dart';
import 'package:iwosan/screens/onboarding/welcome_step.dart';
import 'package:iwosan/state/app_state.dart';
import 'package:iwosan/widgets/warm_background.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  UserProfile profile() {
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

  IntakeRecord intake() {
    final now = DateTime(2026, 11, 16, 10, 15);
    final phq9 = List<int>.filled(9, 0);
    final gad7 = List<int>.filled(7, 1);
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
      safetyCheck: SafetyCheck.safe,
      riskBand: RiskBand.green,
      recommendedTrack: recommendTrack(LifeStage.student),
      completedAt: now,
    );
  }

  Future<AppState> pumpApp(
    WidgetTester tester, {
    required Size size,
    required double textScale,
    bool onboarded = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    SharedPreferences.setMockInitialValues({
      if (onboarded) AppState.storageKey: jsonEncode(profile().toJson()),
      if (onboarded) AppState.intakeStorageKey: jsonEncode(intake().toJson()),
    });
    final state = await AppState.load();
    await tester.pumpWidget(IwosanApp(state: state));
    await tester.pumpAndSettle();
    return state;
  }

  testWidgets('home and primary tabs survive 200% text at 1440px', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(1440, 1000), textScale: 2);
    expect(tester.takeException(), isNull);

    for (final tab in ['Path', 'Companion', 'Journal', 'You', 'Home']) {
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'tab: $tab');
    }
  });

  testWidgets('privacy and safety settings survive 200% text at 320px', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(320, 740), textScale: 2);

    await tester.tap(find.byIcon(Icons.person_outline_rounded).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Privacy & safety'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy & safety'));
    await tester.pumpAndSettle();

    expect(find.text('Your controls.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guided practice survives 200% text at 320px', (tester) async {
    await pumpApp(tester, size: const Size(320, 740), textScale: 2);

    await tester.ensureVisible(find.text('Start practice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start practice'));
    await tester.pumpAndSettle();

    expect(find.text('Let the next thing\nwait.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('I’m here'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I’m here'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Continue to notice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to notice'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('care options survive 200% text at 320px', (tester) async {
    await pumpApp(tester, size: const Size(320, 740), textScale: 2);

    await tester.tap(find.byIcon(Icons.person_outline_rounded).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Care options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care options'));
    await tester.pumpAndSettle();

    expect(find.text('Guided circles'), findsOneWidget);
    expect(find.text('Therapist space'), findsOneWidget);
    expect(find.text('Video therapy'), findsOneWidget);
    expect(find.text('PILOT DESIGN · NOT LIVE'), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('therapist entry survives 200% text at 320px', (tester) async {
    await pumpApp(
      tester,
      size: const Size(320, 740),
      textScale: 2,
      onboarded: false,
    );

    await tester.ensureVisible(find.text('For therapists'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('For therapists'));
    await tester.pumpAndSettle();

    expect(find.text('Join the therapist pilot.'), findsOneWidget);
    expect(find.text('Applications are not open yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('account entry survives 200% text at 320px', (tester) async {
    await pumpApp(
      tester,
      size: const Size(320, 740),
      textScale: 2,
      onboarded: false,
    );

    await tester.ensureVisible(find.text('Client sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Client sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Accounts are not\nconfigured yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('therapist space survives 200% text at 320px', (tester) async {
    await pumpApp(tester, size: const Size(320, 740), textScale: 2);

    await tester.tap(find.byIcon(Icons.person_outline_rounded).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Care options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Care options'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Preview the space'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preview the space'));
    await tester.pumpAndSettle();

    expect(find.text('Meet a therapist.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('post-intake video screen survives 200% text at 320px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const PostIntakeVideoScreen()),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue to my space'));
    await tester.pumpAndSettle();

    expect(find.text('Mindful breathing'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('companion uses the desktop support panel at 1440px', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(1440, 1000), textScale: 1);

    await tester.tap(find.text('Companion').first);
    await tester.pumpAndSettle();

    expect(find.text('Private by design'), findsOneWidget);
    expect(find.text('Talk to a human'), findsOneWidget);
    expect(find.text('How it stays safe'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home and primary tabs survive 200% text at 320px', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(320, 740), textScale: 2);
    expect(tester.takeException(), isNull);

    // At 200% on a narrow screen the bottom bar is icon-only but keeps its
    // full semantics label for screen readers.
    final tabs = [
      Icons.alt_route_outlined,
      Icons.chat_bubble_outline_rounded,
      Icons.menu_book_outlined,
      Icons.person_outline_rounded,
      Icons.home_outlined,
    ];
    for (final icon in tabs) {
      await tester.tap(find.byIcon(icon));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'icon: $icon');
    }
  });

  testWidgets('check-in survives 200% text at 320px', (tester) async {
    await pumpApp(tester, size: const Size(320, 740), textScale: 2);

    await tester.ensureVisible(find.text('Check in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'empty check-in');

    await tester.ensureVisible(find.text('Good').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Good').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'mood selected');
  });

  testWidgets('check-in handoff survives 200% text at 320px', (tester) async {
    final state = await pumpApp(
      tester,
      size: const Size(320, 740),
      textScale: 2,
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

    expect(find.byKey(const ValueKey('check-in-next-step')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding survives 200% text at 320px', (tester) async {
    await pumpApp(
      tester,
      size: const Size(320, 740),
      textScale: 2,
      onboarded: false,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('journal with a saved note survives 200% text at 320px', (
    tester,
  ) async {
    final state = await pumpApp(
      tester,
      size: const Size(320, 740),
      textScale: 2,
    );
    final now = DateTime(2026, 11, 23, 16, 30);
    await state.saveJournalEntry(
      JournalEntry(
        id: 'note-accessibility',
        dayKey: dayKeyFor(now),
        promptId: 'carrying',
        promptTitle: 'What you’re carrying',
        promptQuestion: 'What’s one thing you’re carrying today?',
        body:
            'A long enough note to wrap across several lines at a large '
            'text size without pushing anything off the screen.',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('companion conversation survives 200% text at 320px', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(320, 740), textScale: 2);

    await tester.tap(find.byIcon(Icons.chat_bubble_outline_rounded));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('companion-input')),
      'I feel anxious about work today.',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('companion-send')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('companion-send')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('primary navigation keeps screen-reader labels at 200% text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await pumpApp(tester, size: const Size(320, 740), textScale: 2);
      for (final label in ['Home', 'Path', 'Companion', 'Journal', 'You']) {
        expect(find.bySemanticsLabel(label), findsWidgets, reason: label);
      }
    } finally {
      semantics.dispose();
    }
  });

  testWidgets(
    'reduced motion collapses entrances and tints the check-in wash',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await pumpApp(tester, size: const Size(1440, 1000), textScale: 1);

      await tester.ensureVisible(find.text('Check in'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check in'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Good').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Good').first);
      await tester.pumpAndSettle();

      final background = tester.widget<WarmBackground>(
        find.descendant(
          of: find.byType(CheckInScreen),
          matching: find.byType(WarmBackground),
        ),
      );
      expect(background.topColor, AppColors.moodGlow(4));

      final switches = tester.widgetList<AnimatedSwitcher>(
        find.descendant(
          of: find.byType(CheckInScreen),
          matching: find.byType(AnimatedSwitcher),
        ),
      );
      expect(switches, isNotEmpty);
      for (final switcher in switches) {
        expect(switcher.duration, Duration.zero);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('welcome dawn portal is still with reduced motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load();
    await tester.pumpWidget(IwosanApp(state: state));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('welcome-dawn-portal')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(WelcomeBackdrop),
        matching: find.byType(TweenAnimationBuilder<double>),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}

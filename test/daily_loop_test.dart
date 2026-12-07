import 'package:flutter_test/flutter_test.dart';

import 'package:iwosan/models/daily_loop.dart';
import 'package:iwosan/models/intake.dart';

void main() {
  DailyCheckIn checkIn(int day, int mood) {
    final created = DateTime(2026, 11, day, 8);
    return DailyCheckIn(
      dayKey: dayKeyFor(created),
      mood: mood,
      sleep: 3,
      energy: 3,
      trigger: CheckInTrigger.nothing,
      createdAt: created,
      updatedAt: created,
    );
  }

  List<DailyCheckIn> days(List<int> moods) => [
    for (var index = 0; index < moods.length; index++)
      checkIn(index + 1, moods[index]),
  ];

  test('trend insight waits for seven check-ins', () {
    expect(trendInsight(const []), contains('first check-in'));

    for (var length = 1; length < 7; length++) {
      final insight = trendInsight(days(List<int>.filled(length, 2)));
      expect(
        insight,
        contains('needs seven check-ins'),
        reason: '$length days',
      );
      expect(insight, isNot(contains('steadier')));
      expect(insight, isNot(contains('heavier')));
      expect(insight, isNot(contains('up and down')));
    }
  });

  test('trend insight reads a steadier stretch after seven check-ins', () {
    final insight = trendInsight(days([2, 2, 2, 4, 4, 4, 4]));
    expect(insight, contains('steadier'));
  });

  test('trend insight reads a heavier stretch after seven check-ins', () {
    final insight = trendInsight(days([4, 4, 4, 2, 2, 2, 2]));
    expect(insight, contains('heavier'));
  });

  IntakeRecord intakeWith({required int phq9Value, required int gad7Value}) {
    final completed = DateTime(2026, 11, 16, 10);
    return IntakeRecord(
      lifeStage: LifeStage.student,
      concern: Concern.anxiety,
      duration: DurationBand.twoToEightWeeks,
      impact: 3,
      goals: const ['Sleep better'],
      language: LanguagePreference.english,
      faithLens: FaithLens.preferNotToSay,
      timePerDay: 10,
      supportPreference: SupportPreference.solo,
      phq9: List<int>.filled(9, phq9Value),
      gad7: List<int>.filled(7, gad7Value),
      safetyCheck: SafetyCheck.safe,
      riskBand: RiskBand.green,
      recommendedTrack: recommendTrack(LifeStage.student),
      completedAt: completed,
    );
  }

  test('wellbeing score starts at baseline and tracks a reliable review', () {
    final intake = intakeWith(phq9Value: 2, gad7Value: 2);
    final baseline = wellbeingSnapshot(
      intake: intake,
      reviews: const [],
      checkIns: const [],
    );
    expect(baseline.hasReview, isFalse);
    expect(baseline.current, baseline.baseline);
    expect(baseline.reliableImprovement, isFalse);

    final now = DateTime.now();
    final review = WeeklyReview(
      week: 1,
      completedAt: now,
      phq9: List<int>.filled(9, 0),
      gad7: List<int>.filled(7, 1),
      safetyCheck: SafetyCheck.safe,
      riskBand: RiskBand.green,
      checkInCount: 5,
      missionsDone: 5,
    );
    final current = wellbeingSnapshot(
      intake: intake,
      reviews: [review],
      checkIns: [
        DailyCheckIn(
          dayKey: dayKeyFor(now),
          mood: 4,
          sleep: 4,
          energy: 3,
          trigger: CheckInTrigger.nothing,
          createdAt: now,
          updatedAt: now,
        ),
      ],
    );
    expect(current.hasReview, isTrue);
    expect(current.current, greaterThan(current.baseline));
    expect(current.reliableImprovement, isTrue);
    expect(current.reliableChange, isTrue);
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:iwosan/models/daily_loop.dart';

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
}

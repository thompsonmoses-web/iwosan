/// Local models for the daily loop: check-ins, mission progress and weekly
/// reviews.
///
/// Nothing here produces a diagnosis. Check-in values are kept simple so the
/// app can describe patterns in plain language without turning them into a
/// clinical score.
library;

import 'intake.dart';

/// A stable local key for one calendar day.
String dayKeyFor(DateTime date) {
  final local = date.toLocal();
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

DateTime dateFromDayKey(String key) => DateTime.tryParse(key) ?? DateTime.now();

const _shortWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String shortWeekday(DateTime date) => _shortWeekdays[date.weekday - 1];

/// What was most present today. Deliberately broad and non-clinical.
enum CheckInTrigger {
  workStudy,
  money,
  family,
  relationship,
  health,
  sleep,
  world,
  selfTalk,
  nothing,
  other,
}

extension CheckInTriggerDetails on CheckInTrigger {
  String get storageKey => name;

  String get label => switch (this) {
    CheckInTrigger.workStudy => 'Work or study',
    CheckInTrigger.money => 'Money',
    CheckInTrigger.family => 'Family',
    CheckInTrigger.relationship => 'Relationship',
    CheckInTrigger.health => 'Health or body',
    CheckInTrigger.sleep => 'Sleep',
    CheckInTrigger.world => 'News or the world',
    CheckInTrigger.selfTalk => 'My own thoughts',
    CheckInTrigger.nothing => 'Nothing specific',
    CheckInTrigger.other => 'Something else',
  };

  String get shortLabel => switch (this) {
    CheckInTrigger.workStudy => 'Work / study',
    CheckInTrigger.relationship => 'Relationship',
    CheckInTrigger.health => 'Health',
    CheckInTrigger.world => 'The world',
    CheckInTrigger.selfTalk => 'My thoughts',
    CheckInTrigger.nothing => 'Nothing specific',
    CheckInTrigger.other => 'Something else',
    _ => label,
  };
}

String moodLabel(int value) => switch (value) {
  1 => 'Very low',
  2 => 'Low',
  3 => 'Okay',
  4 => 'Good',
  5 => 'Bright',
  _ => 'Okay',
};

String shortMoodLabel(int value) => switch (value) {
  1 => 'Low',
  2 => 'Soft',
  3 => 'Okay',
  4 => 'Good',
  5 => 'Bright',
  _ => 'Okay',
};

String sleepLabel(int value) => switch (value) {
  1 => 'Barely slept',
  2 => 'Broken sleep',
  3 => 'Enough',
  4 => 'Rested',
  5 => 'Deeply rested',
  _ => 'Enough',
};

String energyLabel(int value) => switch (value) {
  1 => 'Running on empty',
  2 => 'Low',
  3 => 'Some energy',
  4 => 'Steady',
  5 => 'Full',
  _ => 'Some energy',
};

/// One private check-in. There is at most one per calendar day.
class DailyCheckIn {
  const DailyCheckIn({
    required this.dayKey,
    required this.mood,
    required this.sleep,
    required this.energy,
    required this.trigger,
    required this.createdAt,
    required this.updatedAt,
    this.win = '',
  });

  final String dayKey;
  final int mood;
  final int sleep;
  final int energy;
  final CheckInTrigger trigger;
  final String win;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isLow => mood <= 2;

  String get winText => win.trim();

  DailyCheckIn copyWith({
    int? mood,
    int? sleep,
    int? energy,
    CheckInTrigger? trigger,
    String? win,
    DateTime? updatedAt,
  }) {
    return DailyCheckIn(
      dayKey: dayKey,
      mood: mood ?? this.mood,
      sleep: sleep ?? this.sleep,
      energy: energy ?? this.energy,
      trigger: trigger ?? this.trigger,
      win: win ?? this.win,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'dayKey': dayKey,
    'mood': mood,
    'sleep': sleep,
    'energy': energy,
    'trigger': trigger.storageKey,
    'win': win,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory DailyCheckIn.fromJson(Map<String, dynamic> json) {
    final created =
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now();
    return DailyCheckIn(
      dayKey: json['dayKey'] as String? ?? dayKeyFor(created),
      mood: (json['mood'] as num?)?.toInt().clamp(1, 5) ?? 3,
      sleep: (json['sleep'] as num?)?.toInt().clamp(1, 5) ?? 3,
      energy: (json['energy'] as num?)?.toInt().clamp(1, 5) ?? 3,
      trigger: _byKey(
        CheckInTrigger.values,
        json['trigger'],
        (value) => value.storageKey,
        CheckInTrigger.nothing,
      ),
      win: json['win'] as String? ?? '',
      createdAt: created,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? created,
    );
  }
}

enum MissionKind { micro, reflection, social, human }

extension MissionKindDetails on MissionKind {
  String get label => switch (this) {
    MissionKind.micro => 'Micro practice',
    MissionKind.reflection => 'Reflection',
    MissionKind.social => 'Connection',
    MissionKind.human => 'Human support',
  };

  String get shortLabel => switch (this) {
    MissionKind.micro => 'Practice',
    MissionKind.reflection => 'Reflect',
    MissionKind.social => 'Connect',
    MissionKind.human => 'Support',
  };
}

/// A single small step in the four-week path.
class PathMission {
  const PathMission({
    required this.id,
    required this.week,
    required this.day,
    required this.title,
    required this.detail,
    required this.minutes,
    required this.kind,
    required this.why,
  });

  final String id;
  final int week;
  final int day;
  final String title;
  final String detail;
  final int minutes;
  final MissionKind kind;
  final String why;

  String get minutesLabel => minutes == 1 ? '1 min' : '$minutes min';
}

enum MissionStatus { pending, done, skipped }

extension MissionStatusDetails on MissionStatus {
  String get storageKey => name;

  String get label => switch (this) {
    MissionStatus.pending => 'Still open',
    MissionStatus.done => 'Done',
    MissionStatus.skipped => 'Not today',
  };
}

/// What happened to one day's mission. One record per calendar day.
class DayMissionRecord {
  const DayMissionRecord({
    required this.dayKey,
    required this.missionId,
    required this.baseMissionId,
    required this.week,
    required this.status,
    required this.updatedAt,
  });

  final String dayKey;
  final String missionId;
  final String baseMissionId;
  final int week;
  final MissionStatus status;
  final DateTime updatedAt;

  DayMissionRecord copyWith({
    String? missionId,
    String? baseMissionId,
    MissionStatus? status,
    DateTime? updatedAt,
  }) {
    return DayMissionRecord(
      dayKey: dayKey,
      missionId: missionId ?? this.missionId,
      baseMissionId: baseMissionId ?? this.baseMissionId,
      week: week,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'dayKey': dayKey,
    'missionId': missionId,
    'baseMissionId': baseMissionId,
    'week': week,
    'status': status.storageKey,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory DayMissionRecord.fromJson(Map<String, dynamic> json) {
    final missionId = json['missionId'] as String? ?? '';
    return DayMissionRecord(
      dayKey: json['dayKey'] as String? ?? '',
      missionId: missionId,
      baseMissionId: json['baseMissionId'] as String? ?? missionId,
      week: (json['week'] as num?)?.toInt().clamp(1, 4) ?? 1,
      status: _byKey(
        MissionStatus.values,
        json['status'],
        (value) => value.storageKey,
        MissionStatus.pending,
      ),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// A weekly re-check of the same wellbeing questions.
///
/// The values stay local and support the private trend. The UI only describes a
/// shift in ordinary language.
class WeeklyReview {
  const WeeklyReview({
    required this.week,
    required this.completedAt,
    required this.phq9,
    required this.gad7,
    required this.safetyCheck,
    required this.riskBand,
    required this.checkInCount,
    required this.missionsDone,
  }) : assert(phq9.length == 9),
       assert(gad7.length == 7);

  final int week;
  final DateTime completedAt;
  final List<int> phq9;
  final List<int> gad7;
  final SafetyCheck safetyCheck;
  final RiskBand riskBand;
  final int checkInCount;
  final int missionsDone;

  int get phq9Score => phq9.fold(0, (total, value) => total + value);
  int get gad7Score => gad7.fold(0, (total, value) => total + value);
  int get totalScore => phq9Score + gad7Score;
  int get item9 => phq9.length >= 9 ? phq9[8] : 0;

  Map<String, dynamic> toJson() => {
    'week': week,
    'completedAt': completedAt.toIso8601String(),
    'phq9': phq9,
    'gad7': gad7,
    'safetyCheck': safetyCheck.storageKey,
    'riskBand': riskBand.storageKey,
    'checkInCount': checkInCount,
    'missionsDone': missionsDone,
  };

  factory WeeklyReview.fromJson(Map<String, dynamic> json) {
    final completed =
        DateTime.tryParse(json['completedAt'] as String? ?? '') ??
        DateTime.now();
    final phq9 = _scoreList(json['phq9'], 9);
    final gad7 = _scoreList(json['gad7'], 7);
    final safety = _byKey(
      SafetyCheck.values,
      json['safetyCheck'],
      (value) => value.storageKey,
      SafetyCheck.safe,
    );
    return WeeklyReview(
      week: (json['week'] as num?)?.toInt().clamp(1, 4) ?? 1,
      completedAt: completed,
      phq9: phq9,
      gad7: gad7,
      safetyCheck: safety,
      riskBand: _byKey(
        RiskBand.values,
        json['riskBand'],
        (value) => value.storageKey,
        computeRiskBand(phq9, safety),
      ),
      checkInCount: (json['checkInCount'] as num?)?.toInt() ?? 0,
      missionsDone: (json['missionsDone'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Check-ins in the last [days] calendar days, oldest first.
List<DailyCheckIn> checkInsInLastDays(
  Iterable<DailyCheckIn> checkIns,
  int days, {
  DateTime? now,
}) {
  final end = DateTime.now();
  final today = DateTime(
    (now ?? end).year,
    (now ?? end).month,
    (now ?? end).day,
  );
  final cutoff = today.subtract(Duration(days: days - 1));
  final result = checkIns.where((entry) {
    final date = DateTime.tryParse(entry.dayKey);
    if (date == null) return false;
    return !date.isBefore(cutoff) && !date.isAfter(today);
  }).toList()..sort((a, b) => a.dayKey.compareTo(b.dayKey));
  return result;
}

double? averageMood(Iterable<DailyCheckIn> checkIns) {
  final values = checkIns.map((entry) => entry.mood).toList();
  if (values.isEmpty) return null;
  return values.fold(0, (total, value) => total + value) / values.length;
}

/// A plain-language reading of the last few check-ins. No diagnosis, no score.
///
/// PRD FR-34: a pattern insight is only shown after seven entries.
String trendInsight(Iterable<DailyCheckIn> checkIns) {
  final entries = checkIns.toList()
    ..sort((a, b) => a.dayKey.compareTo(b.dayKey));
  if (entries.isEmpty) {
    return 'Your first check-in starts the picture. One day is enough to begin.';
  }
  if (entries.length < 7) {
    final remaining = 7 - entries.length;
    return 'A pattern needs seven check-ins. '
        '${remaining == 1 ? 'One more day' : '$remaining more days'} '
        'and the picture will start to speak. For now, notice today without '
        'judging it.';
  }
  final split = entries.length <= 4 ? 1 : entries.length ~/ 2;
  final early = entries.take(split).toList();
  final recent = entries.skip(entries.length - split).toList();
  final earlyAverage =
      early.fold<int>(0, (total, entry) => total + entry.mood) / early.length;
  final recentAverage =
      recent.fold<int>(0, (total, entry) => total + entry.mood) / recent.length;
  final shift = recentAverage - earlyAverage;
  if (shift >= 0.6) {
    return 'The last few days look a little steadier than the start of this stretch.';
  }
  if (shift <= -0.6) {
    return 'The last few days have looked heavier. That is worth noticing, not judging.';
  }
  return 'Your days are moving up and down without a clear direction yet. That is allowed.';
}

/// How many recent check-ins in a row have been low.
int lowMoodStreak(Iterable<DailyCheckIn> checkIns) {
  final entries = checkIns.toList()
    ..sort((a, b) => a.dayKey.compareTo(b.dayKey));
  var count = 0;
  for (final entry in entries.reversed) {
    if (!entry.isLow) break;
    count++;
  }
  return count;
}

/// A gentle comparison for a weekly review summary.
String scoreShiftLabel(WeeklyReview review, IntakeRecord intake) {
  final difference = review.totalScore - (intake.phq9Score + intake.gad7Score);
  if (difference <= -3) {
    return 'Your answers look a little lighter than they did at intake.';
  }
  if (difference >= 3) {
    return 'Your answers look a little heavier than they did at intake. That deserves care, not judgement.';
  }
  return 'Your answers look about the same as they did at intake.';
}

/// A private, non-diagnostic 0–100 summary for the PRD's wellbeing metric.
///
/// It combines the two screening totals with recent mood. It is deliberately
/// shown as a trend, never as a clinical result, and the raw questionnaire
/// answers remain the source of truth.
class WellbeingSnapshot {
  const WellbeingSnapshot({
    required this.baseline,
    required this.current,
    required this.hasReview,
    required this.reliableImprovement,
    required this.reliableChange,
  });

  final int baseline;
  final int current;
  final bool hasReview;
  final bool reliableImprovement;

  /// The PHQ-9 or GAD-7 change that meets the PRD's reliable-change rule.
  final bool reliableChange;

  int get delta => current - baseline;
}

WellbeingSnapshot wellbeingSnapshot({
  required IntakeRecord intake,
  required Iterable<WeeklyReview> reviews,
  required Iterable<DailyCheckIn> checkIns,
}) {
  final sortedReviews = reviews.toList()
    ..sort((a, b) => a.week.compareTo(b.week));
  final latest = sortedReviews.isEmpty ? null : sortedReviews.last;
  final recent = checkInsInLastDays(checkIns, 7);
  final mood = averageMood(recent);
  final baseline = _wellbeingScore(
    phq9: intake.phq9Score,
    gad7: intake.gad7Score,
    mood: null,
  );
  final current = latest == null
      ? _wellbeingScore(
          phq9: intake.phq9Score,
          gad7: intake.gad7Score,
          mood: mood,
        )
      : _wellbeingScore(
          phq9: latest.phq9Score,
          gad7: latest.gad7Score,
          mood: mood,
        );
  final reliableImprovement = latest != null &&
      (intake.phq9Score - latest.phq9Score >= 5 ||
          intake.gad7Score - latest.gad7Score >= 4);
  final reliableChange = latest != null &&
      ((intake.phq9Score - latest.phq9Score).abs() >= 5 ||
          (intake.gad7Score - latest.gad7Score).abs() >= 4);
  return WellbeingSnapshot(
    baseline: baseline,
    current: current,
    hasReview: latest != null,
    reliableImprovement: reliableImprovement,
    reliableChange: reliableChange,
  );
}

int _wellbeingScore({
  required int phq9,
  required int gad7,
  required double? mood,
}) {
  final moodValue = mood == null ? 3.0 : mood.clamp(1, 5);
  final moodLift = ((moodValue - 1) / 4).clamp(0.0, 1.0);
  final burden = (phq9 / 27) * 55 + (gad7 / 21) * 30;
  final score = 100 - burden - (1 - moodLift) * 15;
  return score.round().clamp(0, 100);
}

T _byKey<T>(
  List<T> values,
  Object? raw,
  String Function(T value) keyOf,
  T fallback,
) {
  for (final value in values) {
    if (keyOf(value) == raw) return value;
  }
  return fallback;
}

List<int> _scoreList(Object? raw, int length) {
  final values = raw is List
      ? raw.whereType<num>().map((v) => v.toInt().clamp(0, 3)).toList()
      : <int>[];
  return [
    for (var index = 0; index < length; index++)
      index < values.length ? values[index] : 0,
  ];
}

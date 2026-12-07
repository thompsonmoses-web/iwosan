/// The intake model for Ìwòsàn.
///
/// This is deliberately non-diagnostic: the app stores scores and a
/// plain-language support band, but never turns them into a clinical label.
library;

enum Track { student, professional, parent }

extension TrackDetails on Track {
  String get storageKey => name;

  String get label => switch (this) {
    Track.student => 'Student',
    Track.professional => 'Working professional',
    Track.parent => 'Parent or caregiver',
  };

  String get shortLabel => switch (this) {
    Track.student => 'Student',
    Track.professional => 'Professional',
    Track.parent => 'Parent',
  };

  String get description => switch (this) {
    Track.student => 'For school, university, NYSC and early-career life.',
    Track.professional =>
      'For work pressure, side hustles and the cost of holding it together.',
    Track.parent => 'For parenting, caregiving and family responsibilities.',
  };
}

enum LifeStage { student, professional, parent, other }

extension LifeStageDetails on LifeStage {
  String get storageKey => name;

  String get label => switch (this) {
    LifeStage.student => 'Student',
    LifeStage.professional => 'Working professional',
    LifeStage.parent => 'Parent or caregiver',
    LifeStage.other => 'A bit of everything / other',
  };

  String get description => switch (this) {
    LifeStage.student => 'School, university, NYSC or early career.',
    LifeStage.professional => 'Work, business, job search or side hustles.',
    LifeStage.parent => 'Children, family or caring for someone.',
    LifeStage.other => 'None of these fit neatly right now.',
  };
}

enum Concern {
  anxiety,
  lowMood,
  sleep,
  burnout,
  grief,
  relationships,
  substance,
  spiritual,
  notSure,
}

extension ConcernDetails on Concern {
  String get storageKey => name;

  String get label => switch (this) {
    Concern.anxiety => 'Anxiety or worry',
    Concern.lowMood => 'Low mood',
    Concern.sleep => 'Sleep',
    Concern.burnout => 'Burnout or work/study stress',
    Concern.grief => 'Grief or loss',
    Concern.relationships => 'Relationships or a breakup',
    Concern.substance => 'Smoking or alcohol',
    Concern.spiritual => 'Spiritual drift',
    Concern.notSure => 'Not sure yet',
  };

  String get shortLabel => switch (this) {
    Concern.anxiety => 'Anxiety',
    Concern.lowMood => 'Low mood',
    Concern.sleep => 'Sleep',
    Concern.burnout => 'Burnout',
    Concern.grief => 'Grief',
    Concern.relationships => 'Relationships',
    Concern.substance => 'Substance use',
    Concern.spiritual => 'Spiritual',
    Concern.notSure => 'Not sure',
  };

  String get description => switch (this) {
    Concern.anxiety => 'A mind that won’t settle, worry or panic.',
    Concern.lowMood => 'Heaviness, flatness or losing interest.',
    Concern.sleep => 'Nights that don’t restore you.',
    Concern.burnout => 'Pressure that has gone on too long.',
    Concern.grief => 'Loss, mourning or a farewell.',
    Concern.relationships => 'Family, friendship, love or a breakup.',
    Concern.substance => 'Drinking or smoking more than you want.',
    Concern.spiritual => 'A question of meaning, faith or belonging.',
    Concern.notSure => 'Something feels heavy, but it’s hard to name.',
  };

  /// Grammatical phrasing for use inside a sentence.
  String get sentenceLabel => switch (this) {
    Concern.anxiety => 'anxiety',
    Concern.lowMood => 'low mood',
    Concern.sleep => 'sleep',
    Concern.burnout => 'burnout',
    Concern.grief => 'grief',
    Concern.relationships => 'relationship strain',
    Concern.substance => 'substance use',
    Concern.spiritual => 'a spiritual question',
    Concern.notSure => 'something heavy that is hard to name',
  };
}

enum DurationBand { underTwoWeeks, twoToEightWeeks, twoToSixMonths, longer }

extension DurationBandDetails on DurationBand {
  String get storageKey => name;

  String get label => switch (this) {
    DurationBand.underTwoWeeks => 'Less than 2 weeks',
    DurationBand.twoToEightWeeks => '2–8 weeks',
    DurationBand.twoToSixMonths => '2–6 months',
    DurationBand.longer => 'Longer than 6 months',
  };
}

enum LanguagePreference { english, pidgin }

extension LanguagePreferenceDetails on LanguagePreference {
  String get storageKey => name;

  String get label => switch (this) {
    LanguagePreference.english => 'English',
    LanguagePreference.pidgin => 'Nigerian Pidgin',
  };
}

enum FaithLens { faithCentred, spiritual, secular, preferNotToSay }

extension FaithLensDetails on FaithLens {
  String get storageKey => name;

  String get label => switch (this) {
    FaithLens.faithCentred => 'Faith-centred',
    FaithLens.spiritual => 'Spiritual, not religious',
    FaithLens.secular => 'Prefer a secular lens',
    FaithLens.preferNotToSay => 'Prefer not to say',
  };
}

enum SupportPreference { solo, ai, peers, human, notSure }

extension SupportPreferenceDetails on SupportPreference {
  String get storageKey => name;

  String get label => switch (this) {
    SupportPreference.solo => 'Solo tools',
    SupportPreference.ai => 'AI companion',
    SupportPreference.peers => 'Peer circle',
    SupportPreference.human => 'Human guide',
    SupportPreference.notSure => 'Not sure yet',
  };

  bool get isHuman => this == SupportPreference.human;
  bool get isSocial =>
      this == SupportPreference.peers || this == SupportPreference.human;
}

enum SafetyCheck { safe, shaky, urgent }

extension SafetyCheckDetails on SafetyCheck {
  String get storageKey => name;

  String get label => switch (this) {
    SafetyCheck.safe => 'I feel safe right now',
    SafetyCheck.shaky => 'Sometimes I don’t feel safe',
    SafetyCheck.urgent => 'I need help right now',
  };

  String get description => switch (this) {
    SafetyCheck.safe => 'You have a safe place to be in this moment.',
    SafetyCheck.shaky => 'It would help to have someone nearby.',
    SafetyCheck.urgent =>
      'Please reach a real person now. You deserve support.',
  };
}

enum RiskBand { green, amber, red }

extension RiskBandDetails on RiskBand {
  String get storageKey => name;

  String get label => switch (this) {
    RiskBand.green => 'Steady',
    RiskBand.amber => 'Heavy',
    RiskBand.red => 'Needs support now',
  };

  String get weather => switch (this) {
    RiskBand.green => 'Lighter skies',
    RiskBand.amber => 'Heavy weather',
    RiskBand.red => 'You deserve support now',
  };

  String get description => switch (this) {
    RiskBand.green =>
      'Your answers suggest some room to breathe. We’ll still check in weekly.',
    RiskBand.amber => 'Your answers suggest a lot is weighing on you. Support is available now.',
    RiskBand.red => 'Some answers suggest you may need support beyond this app. Please reach a real person.',
  };
}

Track recommendTrack(LifeStage stage) {
  return switch (stage) {
    LifeStage.student => Track.student,
    LifeStage.parent => Track.parent,
    _ => Track.professional,
  };
}

/// The aims offered during intake. Kept here so the map can edit the same
/// vocabulary later without duplicating strings.
const intakeGoalOptions = [
  'Sleep better',
  'Feel calmer day to day',
  'Understand my patterns',
  'Set healthier boundaries',
  'Rebuild my routine',
  'Talk to someone I trust',
  'Make room for grief',
  'Feel more present with family',
  'Build a plan I can keep',
];

RiskBand computeRiskBand(List<int> phq9, SafetyCheck safety) {
  final item9 = phq9.length >= 9 ? phq9[8] : 0;
  if (safety == SafetyCheck.urgent || item9 >= 2) return RiskBand.red;
  if (safety == SafetyCheck.shaky || item9 == 1) return RiskBand.amber;
  return RiskBand.green;
}

class IntakeRecord {
  const IntakeRecord({
    required this.lifeStage,
    required this.concern,
    required this.duration,
    required this.impact,
    required this.goals,
    required this.language,
    required this.faithLens,
    required this.timePerDay,
    required this.supportPreference,
    required this.phq9,
    required this.gad7,
    required this.safetyCheck,
    required this.riskBand,
    required this.recommendedTrack,
    required this.completedAt,
    this.selectedTrack,
    this.trackChangedAt,
    this.version = '1.0',
  }) : assert(phq9.length == 9),
       assert(gad7.length == 7);

  final String version;
  final LifeStage lifeStage;
  final Concern concern;
  final DurationBand duration;
  final int impact;
  final List<String> goals;
  final LanguagePreference language;
  final FaithLens faithLens;
  final int timePerDay;
  final SupportPreference supportPreference;
  final List<int> phq9;
  final List<int> gad7;
  final SafetyCheck safetyCheck;
  final RiskBand riskBand;
  final Track recommendedTrack;

  /// The track the person confirmed. Older records fall back to the
  /// recommendation from intake.
  final Track? selectedTrack;
  final DateTime? trackChangedAt;
  final DateTime completedAt;

  Track get track => selectedTrack ?? recommendedTrack;

  int get phq9Score => phq9.fold(0, (total, value) => total + value);
  int get gad7Score => gad7.fold(0, (total, value) => total + value);

  String get impactLabel => switch (impact) {
    1 => 'Only a little',
    2 => 'A little',
    3 => 'Moderately',
    4 => 'Quite a lot',
    5 => 'A great deal',
    _ => 'Moderately',
  };

  String get timeLabel => timePerDay >= 15 ? '15+ min' : '$timePerDay min';

  IntakeRecord copyWith({
    List<String>? goals,
    Track? selectedTrack,
    DateTime? trackChangedAt,
  }) {
    return IntakeRecord(
      version: version,
      lifeStage: lifeStage,
      concern: concern,
      duration: duration,
      impact: impact,
      goals: goals ?? this.goals,
      language: language,
      faithLens: faithLens,
      timePerDay: timePerDay,
      supportPreference: supportPreference,
      phq9: phq9,
      gad7: gad7,
      safetyCheck: safetyCheck,
      riskBand: riskBand,
      recommendedTrack: recommendedTrack,
      selectedTrack: selectedTrack ?? this.selectedTrack,
      trackChangedAt: trackChangedAt ?? this.trackChangedAt,
      completedAt: completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'version': version,
    'lifeStage': lifeStage.storageKey,
    'concern': concern.storageKey,
    'duration': duration.storageKey,
    'impact': impact,
    'goals': goals,
    'language': language.storageKey,
    'faithLens': faithLens.storageKey,
    'timePerDay': timePerDay,
    'supportPreference': supportPreference.storageKey,
    'phq9': phq9,
    'gad7': gad7,
    'safetyCheck': safetyCheck.storageKey,
    'riskBand': riskBand.storageKey,
    'recommendedTrack': recommendedTrack.storageKey,
    'selectedTrack': selectedTrack?.storageKey,
    'trackChangedAt': trackChangedAt?.toIso8601String(),
    'completedAt': completedAt.toIso8601String(),
  };

  factory IntakeRecord.fromJson(Map<String, dynamic> json) {
    final rawGoals = json['goals'];
    final goals = rawGoals is List
        ? rawGoals
              .whereType<String>()
              .where((goal) => goal.trim().isNotEmpty)
              .toList()
        : <String>[];
    final recommendedTrack = _byKey(
      Track.values,
      json['recommendedTrack'],
      (value) => value.storageKey,
      Track.professional,
    );
    final selectedTrack = json['selectedTrack'] == null
        ? null
        : _byKey(
            Track.values,
            json['selectedTrack'],
            (value) => value.storageKey,
            recommendedTrack,
          );
    return IntakeRecord(
      version: json['version'] as String? ?? '1.0',
      lifeStage: _byKey(
        LifeStage.values,
        json['lifeStage'],
        (value) => value.storageKey,
        LifeStage.other,
      ),
      concern: _byKey(
        Concern.values,
        json['concern'],
        (value) => value.storageKey,
        Concern.notSure,
      ),
      duration: _byKey(
        DurationBand.values,
        json['duration'],
        (value) => value.storageKey,
        DurationBand.twoToEightWeeks,
      ),
      impact: (json['impact'] as num?)?.toInt().clamp(1, 5) ?? 3,
      goals: goals,
      language: _byKey(
        LanguagePreference.values,
        json['language'],
        (value) => value.storageKey,
        LanguagePreference.english,
      ),
      faithLens: _byKey(
        FaithLens.values,
        json['faithLens'],
        (value) => value.storageKey,
        FaithLens.preferNotToSay,
      ),
      timePerDay: (json['timePerDay'] as num?)?.toInt() ?? 10,
      supportPreference: _byKey(
        SupportPreference.values,
        json['supportPreference'],
        (value) => value.storageKey,
        SupportPreference.notSure,
      ),
      phq9: _scoreList(json['phq9'], 9),
      gad7: _scoreList(json['gad7'], 7),
      safetyCheck: _byKey(
        SafetyCheck.values,
        json['safetyCheck'],
        (value) => value.storageKey,
        SafetyCheck.safe,
      ),
      riskBand: _byKey(
        RiskBand.values,
        json['riskBand'],
        (value) => value.storageKey,
        RiskBand.green,
      ),
      recommendedTrack: recommendedTrack,
      selectedTrack: selectedTrack,
      trackChangedAt: DateTime.tryParse(
        json['trackChangedAt'] as String? ?? '',
      ),
      completedAt:
          DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

T intakeByKey<T>(
  List<T> values,
  Object? raw,
  String Function(T value) keyOf,
  T fallback,
) {
  return _byKey(values, raw, keyOf, fallback);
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

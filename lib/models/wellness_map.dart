import 'intake.dart';

/// One week in the four-week path, translated from an intake.
class WeekPlan {
  const WeekPlan({
    required this.number,
    required this.theme,
    required this.subtitle,
    required this.examples,
  });

  final int number;
  final String theme;
  final String subtitle;
  final String examples;
}

/// A plain-language reading of an intake.
///
/// The map deliberately avoids clinical labels and scores. It describes what
/// the person is carrying, what is already holding them up, and one small
/// place to begin.
class WellnessMap {
  const WellnessMap({
    required this.intake,
    required this.headline,
    required this.summary,
    required this.drivers,
    required this.strengths,
    required this.goals,
    required this.weeks,
    required this.firstWeekMissions,
    required this.supportLine,
    required this.rhythmLine,
  });

  final IntakeRecord intake;
  final String headline;
  final String summary;
  final List<String> drivers;
  final List<String> strengths;
  final List<String> goals;
  final List<WeekPlan> weeks;
  final List<String> firstWeekMissions;
  final String supportLine;
  final String rhythmLine;

  RiskBand get band => intake.riskBand;

  factory WellnessMap.fromIntake(IntakeRecord intake) {
    final band = intake.riskBand;
    final concern = intake.concern;
    final track = intake.recommendedTrack;

    final drivers = <String>[
      _concernDriver(concern),
      _durationDriver(intake.duration),
      if (intake.impact >= 4)
        'It is taking up a large part of your day right now'
      else if (intake.impact <= 2)
        'It is showing up gently, but often enough to notice',
      if (intake.safetyCheck == SafetyCheck.shaky)
        'Some moments do not feel safe to be alone with',
    ];

    final strengths = <String>[
      'You answered honestly — that is already a form of care',
      intake.goals.isEmpty
          ? 'You are open to finding a steadier ground'
          : 'You named what you want: ${_listPhrase(intake.goals)}',
      'You can give this ${intake.timeLabel} a day',
      if (intake.faithLens == FaithLens.faithCentred)
        'Your faith is part of how you make meaning'
      else if (intake.faithLens == FaithLens.spiritual)
        'You are open to a spiritual lens'
      else if (intake.faithLens == FaithLens.secular)
        'You prefer a grounded, secular lens',
      _supportStrength(intake.supportPreference),
    ];

    final weeks = buildPathWeeks(intake);
    final missions = [
      _concernMission(concern),
      _trackMission(track, 0),
      _trackMission(track, 1),
    ];

    return WellnessMap(
      intake: intake,
      headline: _headline(band),
      summary: _summary(intake),
      drivers: drivers,
      strengths: strengths,
      goals: intake.goals.isEmpty
          ? const ['Find a steadier ground']
          : intake.goals,
      weeks: weeks,
      firstWeekMissions: missions,
      supportLine: _supportLine(band),
      rhythmLine:
          '${intake.timeLabel} a day · ${intake.language.label} · ${track.shortLabel} track',
    );
  }
}

List<WeekPlan> buildPathWeeks(IntakeRecord intake) {
  final track = intake.recommendedTrack;
  return [
    WeekPlan(
      number: 1,
      theme: 'Notice',
      subtitle: 'Name what you’re carrying',
      examples:
          '${_concernMission(intake.concern)} ${_trackMission(track, 0)} '
          'A one-line note at the end of the day.',
    ),
    WeekPlan(
      number: 2,
      theme: 'Regulate',
      subtitle: 'Settle your body and thoughts',
      examples:
          'Breathing that fits your day, a wind-down for sleep, and one '
          'thought you can set down.',
    ),
    WeekPlan(
      number: 3,
      theme: 'Connect',
      subtitle: 'Let one safe person in',
      examples:
          'One honest message, one boundary, and — if you want it — a '
          'peer circle or guide conversation in a later build.',
    ),
    WeekPlan(
      number: 4,
      theme: 'Sustain',
      subtitle: 'Build a plan you can keep',
      examples:
          'A weekly review, a plan for hard days, and a choice about what '
          'comes after the first cycle.',
    ),
  ];
}

String _headline(RiskBand band) => switch (band) {
  RiskBand.green => 'Lighter skies.\nRoom to breathe.',
  RiskBand.amber => 'Heavy weather.\nYou’re not alone.',
  RiskBand.red => 'Too much to carry.\nReach for support.',
};

String _summary(IntakeRecord intake) {
  final concern = intake.concern.sentenceLabel;
  final duration = intake.duration.label.toLowerCase();
  final start = intake.safetyCheck == SafetyCheck.urgent
      ? 'You told us this moment does not feel safe. Support comes first.'
      : 'Your answers point to $concern. It has been present for $duration.';
  return '$start We are not naming a diagnosis. We are choosing a gentle '
      'place to begin, shaped by your time, language and faith lens.';
}

String _concernDriver(Concern concern) => switch (concern) {
  Concern.anxiety => 'A mind that finds it hard to switch off',
  Concern.lowMood => 'Days that feel flat or heavy',
  Concern.sleep => 'Nights that do not restore you',
  Concern.burnout => 'Pressure that has gone on for too long',
  Concern.grief => 'A loss that still needs room',
  Concern.relationships => 'A relationship taking a lot of your energy',
  Concern.substance => 'A habit you would like to hold more lightly',
  Concern.spiritual => 'Questions of meaning, faith or belonging',
  Concern.notSure => 'Something heavy that is hard to name yet',
};

String _durationDriver(DurationBand duration) => switch (duration) {
  DurationBand.underTwoWeeks => 'It started recently, and you noticed early',
  DurationBand.twoToEightWeeks => 'It has been with you for a few weeks',
  DurationBand.twoToSixMonths => 'You have been carrying this for months',
  DurationBand.longer => 'You have carried this for a long time',
};

String _supportStrength(SupportPreference preference) => switch (preference) {
  SupportPreference.solo =>
    'You know you need a little space of your own first',
  SupportPreference.ai => 'You are open to a guided companion',
  SupportPreference.peers => 'You want to feel less alone in this',
  SupportPreference.human => 'You are ready to let a real person in',
  SupportPreference.notSure => 'You are keeping an open mind about support',
};

String _concernMission(Concern concern) => switch (concern) {
  Concern.anxiety =>
    'Before the next worry spiral, take one slow minute of grounding.',
  Concern.lowMood =>
    'Choose one tiny action that used to feel like you, and make it small.',
  Concern.sleep => 'Set a 20-minute wind-down with your phone out of reach.',
  Concern.burnout => 'Name one thing you can take off your plate this week.',
  Concern.grief => 'Make a little room for the loss, in words or in silence.',
  Concern.relationships => 'Write the conversation you wish you could have.',
  Concern.substance =>
    'Notice the moment before you reach for it, without judging it.',
  Concern.spiritual => 'Spend five quiet minutes with the question of meaning.',
  Concern.notSure =>
    'Name one thing that feels heavy without trying to solve it.',
};

String _trackMission(Track track, int index) {
  final missions = switch (track) {
    Track.student => const [
      'Take a 60-second breathing break between lectures.',
      'Send one honest message to a classmate or friend.',
      'Protect one evening from screens and study.',
    ],
    Track.professional => const [
      'Take one walk without your phone.',
      'Tell one safe person what is really going on.',
      'Set one boundary and keep it small enough to hold.',
    ],
    Track.parent => const [
      'Take one quiet minute before the house wakes.',
      'Ask one trusted person for an hour that is yours.',
      'Write down the hardest part of the evening.',
    ],
  };
  return missions[index % missions.length];
}

String _supportLine(RiskBand band) => switch (band) {
  RiskBand.green =>
    'Keep the rhythm small. We will check in again at the end of the week.',
  RiskBand.amber =>
    'You do not have to wait for a crisis to talk to someone. Support is '
        'available now.',
  RiskBand.red =>
    'Please reach a real person now. This app can stay open beside you, but '
        'it cannot keep you safe alone.',
};

String _listPhrase(List<String> values) {
  if (values.length == 1) return values.first.toLowerCase();
  if (values.length == 2) {
    return '${values[0].toLowerCase()} and ${values[1].toLowerCase()}';
  }
  return '${values.take(2).map((value) => value.toLowerCase()).join(', ')} '
      'and more';
}

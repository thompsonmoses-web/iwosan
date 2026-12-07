import 'daily_loop.dart';
import 'intake.dart';

const int missionsPerWeek = 7;
const int missionsToUnlock = 5;

const _weekThemes = ['Notice', 'Regulate', 'Connect', 'Sustain'];

String weekTheme(int week) => _weekThemes[(week - 1).clamp(0, 3)];

/// Weeks that include a weekly wellbeing review.
bool weekHasReview(int week) => week == 1 || week == 2 || week == 4;

/// All missions for one week, in daily order.
///
/// The first, third and fourth weeks carry the concern and track choices from
/// intake. The middle weeks widen the practice into regulation and connection.
List<PathMission> buildWeekMissions(IntakeRecord intake, int week) {
  final track = intake.track;
  final concern = intake.concern;
  final safeWeek = week.clamp(1, 4);

  List<PathMission> missions;
  switch (safeWeek) {
    case 1:
      missions = [
        PathMission(
          id: 'w1d1',
          week: 1,
          day: 1,
          title: _concernMission(concern),
          detail:
              'A small first practice shaped by what feels heaviest right now.',
          minutes: 3,
          kind: MissionKind.micro,
          why:
              'Because ${concern.sentenceLabel} is what you named as the '
              'heaviest part of this season.',
        ),
        PathMission(
          id: 'w1d2',
          week: 1,
          day: 2,
          title: _trackMission(track, 0),
          detail: 'Small enough to fit around an ordinary day.',
          minutes: 5,
          kind: MissionKind.micro,
          why:
              'Because it fits the shape of ${track.label.toLowerCase()} life.',
        ),
        const PathMission(
          id: 'w1d3',
          week: 1,
          day: 3,
          title: 'Take one slow minute before the next scroll.',
          detail: 'Three slow breaths. No app, no noise, no fixing.',
          minutes: 2,
          kind: MissionKind.micro,
          why: 'Because week one is about noticing, not doing more.',
        ),
        const PathMission(
          id: 'w1d4',
          week: 1,
          day: 4,
          title: 'Name the worry in one sentence.',
          detail:
              'Write it down or say it quietly. You do not have to solve it.',
          minutes: 5,
          kind: MissionKind.micro,
          why: 'Because a named worry takes up a little less room.',
        ),
        const PathMission(
          id: 'w1d5',
          week: 1,
          day: 5,
          title: 'Put one thing down for tomorrow.',
          detail: 'Choose one task that can wait. Let it wait.',
          minutes: 3,
          kind: MissionKind.micro,
          why: 'Because rest is part of the plan, not a reward for finishing it.',
        ),
        const PathMission(
          id: 'w1d6',
          week: 1,
          day: 6,
          title: 'One-line note: what was today actually like?',
          detail: 'A word, a sentence, or a single feeling. Nothing polished.',
          minutes: 3,
          kind: MissionKind.reflection,
          why: 'Because noticing without judgement is the work of this week.',
        ),
        const PathMission(
          id: 'w1d7',
          week: 1,
          day: 7,
          title: 'Send one honest message.',
          detail:
              'Tell someone safe one true thing about your week. A voice note '
              'counts.',
          minutes: 5,
          kind: MissionKind.social,
          why: 'Because you do not have to hold everything on your own.',
        ),
      ];
      break;
    case 2:
      missions = [
        const PathMission(
          id: 'w2d1',
          week: 2,
          day: 1,
          title: 'Try box breathing for one minute.',
          detail: 'In for four, hold for four, out for four, hold for four.',
          minutes: 2,
          kind: MissionKind.micro,
          why: 'Because week two is about helping your body settle.',
        ),
        const PathMission(
          id: 'w2d2',
          week: 2,
          day: 2,
          title: 'Take a walk without your phone.',
          detail: 'Even ten minutes around the block is enough.',
          minutes: 10,
          kind: MissionKind.micro,
          why: 'Because movement can make a little room in a crowded mind.',
        ),
        const PathMission(
          id: 'w2d3',
          week: 2,
          day: 3,
          title: 'Set a 20-minute wind-down.',
          detail:
              'Dim the screen, leave the phone out of reach, and slow down.',
          minutes: 10,
          kind: MissionKind.micro,
          why: 'Because sleep is one of the places this week can begin.',
        ),
        const PathMission(
          id: 'w2d4',
          week: 2,
          day: 4,
          title: 'Put one worry on paper.',
          detail: 'Draw two columns: what is in my control, and what is not.',
          minutes: 5,
          kind: MissionKind.micro,
          why:
              'Because separating what is yours to carry can lighten the load.',
        ),
        const PathMission(
          id: 'w2d5',
          week: 2,
          day: 5,
          title: 'Give your body one minute of stillness.',
          detail: 'Feet on the floor. Shoulders down. Nothing to perform.',
          minutes: 2,
          kind: MissionKind.micro,
          why: 'Because stillness is a practice, not a personality trait.',
        ),
        const PathMission(
          id: 'w2d6',
          week: 2,
          day: 6,
          title: 'What helped your body settle this week?',
          detail: 'Name one thing, even if it only helped for a moment.',
          minutes: 3,
          kind: MissionKind.reflection,
          why: 'Because the things that help are worth remembering.',
        ),
        const PathMission(
          id: 'w2d7',
          week: 2,
          day: 7,
          title: 'Ask one safe person for something small.',
          detail: 'A call, a walk, a listening ear. Be specific.',
          minutes: 5,
          kind: MissionKind.human,
          why: 'Because connection is a skill we practise, not a test.',
        ),
      ];
      break;
    case 3:
      missions = [
        PathMission(
          id: 'w3d1',
          week: 3,
          day: 1,
          title: _trackMission(track, 1),
          detail: 'One small move toward letting someone else in.',
          minutes: 5,
          kind: MissionKind.social,
          why: 'Because week three is about connection, in a way that feels safe.',
        ),
        const PathMission(
          id: 'w3d2',
          week: 3,
          day: 2,
          title: 'Send a voice note to someone you trust.',
          detail: 'You do not need a perfect update. “Hey, I was thinking of you” is enough.',
          minutes: 5,
          kind: MissionKind.social,
          why: 'Because a voice can carry more warmth than a text.',
        ),
        const PathMission(
          id: 'w3d3',
          week: 3,
          day: 3,
          title: 'Set one kind boundary.',
          detail: 'Say no to one thing, or ask for a little more space.',
          minutes: 5,
          kind: MissionKind.micro,
          why: 'Because a boundary can be a form of care, not rejection.',
        ),
        const PathMission(
          id: 'w3d4',
          week: 3,
          day: 4,
          title: 'Ask for one specific, tiny favour.',
          detail: '“Can you call me for ten minutes?” is a whole request.',
          minutes: 5,
          kind: MissionKind.social,
          why: 'Because being specific makes it easier for someone to show up.',
        ),
        const PathMission(
          id: 'w3d5',
          week: 3,
          day: 5,
          title: 'Spend ten minutes with someone, undistracted.',
          detail:
              'Put the phone away. Give one conversation your full attention.',
          minutes: 10,
          kind: MissionKind.social,
          why: 'Because presence is a quiet kind of support.',
        ),
        const PathMission(
          id: 'w3d6',
          week: 3,
          day: 6,
          title: 'Who made you feel less alone this week?',
          detail: 'Name the person or the moment. You can tell them later.',
          minutes: 3,
          kind: MissionKind.reflection,
          why: 'Because the people who help us are part of our plan.',
        ),
        const PathMission(
          id: 'w3d7',
          week: 3,
          day: 7,
          title: 'Save one support number you could call.',
          detail:
              'Open the support page and keep a number where you can find it.',
          minutes: 3,
          kind: MissionKind.human,
          why: 'Because a human option should be ready before the hard day.',
        ),
      ];
      break;
    default:
      missions = [
        PathMission(
          id: 'w4d1',
          week: 4,
          day: 1,
          title: _trackMission(track, 2),
          detail: 'One action that makes the path feel like yours.',
          minutes: 5,
          kind: MissionKind.micro,
          why: 'Because this week is about keeping what actually helps.',
        ),
        const PathMission(
          id: 'w4d2',
          week: 4,
          day: 2,
          title: 'Write your hard-day plan.',
          detail:
              'Three things that help, one person to call, one place to go.',
          minutes: 10,
          kind: MissionKind.human,
          why:
              'Because a plan made on a steady day can hold you on a hard one.',
        ),
        const PathMission(
          id: 'w4d3',
          week: 4,
          day: 3,
          title: 'Choose one habit to keep.',
          detail: 'Only one. The smallest useful thing counts.',
          minutes: 5,
          kind: MissionKind.micro,
          why: 'Because one kept habit is worth more than seven perfect ones.',
        ),
        const PathMission(
          id: 'w4d4',
          week: 4,
          day: 4,
          title: 'Name one value to carry forward.',
          detail: 'What kind of person do you want to be on an ordinary day?',
          minutes: 5,
          kind: MissionKind.reflection,
          why: 'Because values can guide a life when motivation is low.',
        ),
        const PathMission(
          id: 'w4d5',
          week: 4,
          day: 5,
          title: 'Do one thing that makes the week feel like yours.',
          detail: 'Small, private, and not for anyone else.',
          minutes: 10,
          kind: MissionKind.micro,
          why: 'Because your life is bigger than what is heavy right now.',
        ),
        const PathMission(
          id: 'w4d6',
          week: 4,
          day: 6,
          title: 'What would you tell yourself at the start of this month?',
          detail: 'Write it as a note to the person who began.',
          minutes: 5,
          kind: MissionKind.reflection,
          why: 'Because a cycle deserves a moment of looking back.',
        ),
        const PathMission(
          id: 'w4d7',
          week: 4,
          day: 7,
          title: 'Share one part of your plan with someone safe.',
          detail: 'It can be one sentence: “This is what I want to keep.”',
          minutes: 5,
          kind: MissionKind.social,
          why: 'Because a plan held with someone else is easier to keep.',
        ),
      ];
  }
  return missions;
}

/// The next mission to show for today.
///
/// The path is sequential rather than calendar-locked: a missed day does not
/// erase progress or produce a streak to lose. If today already has a record,
/// that record's mission stays in place.
PathMission missionForToday({
  required IntakeRecord intake,
  required int week,
  required String todayKey,
  required Iterable<DayMissionRecord> records,
}) {
  final weekList = buildWeekMissions(intake, week);
  final todayRecord = _firstOrNull(
    records.where((record) => record.dayKey == todayKey && record.week == week),
  );
  if (todayRecord != null) {
    final direct = _firstOrNull(
      weekList.where((m) => m.id == todayRecord.missionId),
    );
    if (direct != null) return direct;
    final alt = _firstOrNull(
      buildWeekMissions(
        intake,
        todayRecord.week,
      ).where((m) => m.id == todayRecord.missionId),
    );
    if (alt != null) return alt;
  }

  final addressed = records
      .where((record) => record.week == week)
      .map((record) => record.baseMissionId)
      .toSet();
  final open = weekList.where((mission) => !addressed.contains(mission.id));
  if (open.isNotEmpty) return open.first;
  return weekList.last;
}

/// Another small step from the same week, avoiding work already addressed.
PathMission alternateMission({
  required IntakeRecord intake,
  required int week,
  required PathMission current,
  required Iterable<DayMissionRecord> records,
}) {
  final weekList = buildWeekMissions(intake, week);
  final addressed = records
      .where((record) => record.week == week)
      .map((record) => record.baseMissionId)
      .toSet();
  final candidates = weekList
      .where(
        (mission) =>
            mission.id != current.id && !addressed.contains(mission.id),
      )
      .toList();
  if (candidates.isNotEmpty) {
    return candidates[current.day % candidates.length];
  }
  final fallback = weekList
      .where((mission) => mission.id != current.id)
      .toList();
  if (fallback.isEmpty) return current;
  return fallback[current.day % fallback.length];
}

PathMission? missionById(IntakeRecord intake, String id) {
  for (final week in const [1, 2, 3, 4]) {
    for (final mission in buildWeekMissions(intake, week)) {
      if (mission.id == id) return mission;
    }
  }
  return null;
}

int doneMissionsInWeek(Iterable<DayMissionRecord> records, int week) {
  return records
      .where(
        (record) => record.week == week && record.status == MissionStatus.done,
      )
      .length;
}

int addressedMissionsInWeek(Iterable<DayMissionRecord> records, int week) {
  return records
      .where(
        (record) =>
            record.week == week && record.status != MissionStatus.pending,
      )
      .length;
}

WeeklyReview? reviewForWeek(Iterable<WeeklyReview> reviews, int week) {
  return _firstOrNull(reviews.where((review) => review.week == week));
}

/// The furthest week the person has opened.
///
/// Week 2 needs five completed steps and a Week 1 review. Week 3 needs five
/// completed steps and a Week 2 review. Week 4 opens after five Week 3 steps.
int unlockedWeek(
  Iterable<DayMissionRecord> records,
  Iterable<WeeklyReview> reviews,
) {
  var week = 1;
  if (doneMissionsInWeek(records, 1) >= missionsToUnlock &&
      reviewForWeek(reviews, 1) != null) {
    week = 2;
  }
  if (week == 2 &&
      doneMissionsInWeek(records, 2) >= missionsToUnlock &&
      reviewForWeek(reviews, 2) != null) {
    week = 3;
  }
  if (week == 3 && doneMissionsInWeek(records, 3) >= missionsToUnlock) {
    week = 4;
  }
  return week;
}

/// What still stands between the person and the next week.
String nextWeekRequirement({
  required IntakeRecord intake,
  required int week,
  required Iterable<DayMissionRecord> records,
  required Iterable<WeeklyReview> reviews,
}) {
  if (week >= 4) return 'You are in the final week of this cycle.';
  final done = doneMissionsInWeek(records, week);
  final needsReview =
      weekHasReview(week) && reviewForWeek(reviews, week) == null;
  if (done < missionsToUnlock && needsReview) {
    return '${missionsToUnlock - done} more practices and a Week $week '
        'review open Week ${week + 1}.';
  }
  if (done < missionsToUnlock) {
    return '${missionsToUnlock - done} more practices open Week ${week + 1}.';
  }
  if (needsReview) {
    return 'A short Week $week review opens Week ${week + 1}.';
  }
  return 'Week ${week + 1} is ready when you are.';
}

/// Whether the user has already acted on a mission today.
DayMissionRecord? missionRecordForToday(
  Iterable<DayMissionRecord> records,
  String todayKey,
) {
  return _firstOrNull(records.where((record) => record.dayKey == todayKey));
}

/// True when today's record belongs to a week that is no longer active.
///
/// This happens when a review unlocks the next week on the same day. The next
/// mission should wait for tomorrow instead of replacing today's record.
bool hasFinishedToday(
  Iterable<DayMissionRecord> records,
  String todayKey,
  int activeWeek,
) {
  final today = missionRecordForToday(records, todayKey);
  return today != null && today.week != activeWeek;
}

T? _firstOrNull<T>(Iterable<T> values) {
  for (final value in values) {
    return value;
  }
  return null;
}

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

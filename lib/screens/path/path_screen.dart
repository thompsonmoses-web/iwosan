import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/daily_loop.dart';
import '../../models/intake.dart';
import '../../models/mission_library.dart';
import '../../models/wellness_map.dart';
import '../../state/app_scope.dart';
import '../../widgets/daily_loop_cards.dart';
import '../../widgets/motion.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/tag.dart';
import '../crisis/crisis_screen.dart';
import '../daily/check_in_screen.dart';
import '../daily/trend_sheet.dart';
import '../daily/weekly_review_flow.dart';
import '../intake/intake_flow.dart';
import '../intake/wellness_map_screen.dart';

class PathScreen extends StatelessWidget {
  const PathScreen({super.key, this.onOpenJournal});

  final VoidCallback? onOpenJournal;

  static const _defaultWeeks = [
    WeekPlan(
      number: 1,
      theme: 'Notice',
      subtitle: 'Name what you’re carrying',
      examples: 'Breathing, naming the worry, a sleep wind-down, one boundary.',
    ),
    WeekPlan(
      number: 2,
      theme: 'Regulate',
      subtitle: 'Settle your body and thoughts',
      examples: 'Box breathing, a thought record, a walk without your phone.',
    ),
    WeekPlan(
      number: 3,
      theme: 'Connect',
      subtitle: 'Let one safe person in',
      examples:
          'Message someone safe, meet a peer circle, optional guide call.',
    ),
    WeekPlan(
      number: 4,
      theme: 'Sustain',
      subtitle: 'Build a plan you can keep',
      examples:
          'Values exercise, a relapse plan, weekly review, next-cycle choice.',
    ),
  ];

  void _openIntake(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const IntakeFlow()));
  }

  void _openMap(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const WellnessMapScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final intake = AppScope.of(context).intake;
    if (intake != null) {
      return _PersonalPath(intake: intake, onOpenJournal: onOpenJournal);
    }
    final hasIntake = intake != null;
    final weeks = intake == null ? _defaultWeeks : buildPathWeeks(intake);

    return AppPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Your path',
            subtitle: hasIntake
                ? 'A four-week rhythm of small, private steps — shaped by your '
                      '${intake.recommendedTrack.shortLabel.toLowerCase()} intake.'
                : 'A four-week rhythm of small, private steps — shaped by your '
                      'intake.',
            trailing: Tag(
              text: hasIntake
                  ? '${intake.recommendedTrack.shortLabel} track'
                  : 'Preview',
              color: hasIntake ? AppColors.forest : AppColors.clay,
              background: hasIntake ? AppColors.sageSoft : AppColors.claySoft,
            ),
          ),
          const SizedBox(height: 26),
          SoftCard(
            gradient: AppGradients.forest,
            borderColor: Colors.transparent,
            padding: const EdgeInsets.all(26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hasIntake
                            ? 'YOUR FIRST CYCLE · ${intake.recommendedTrack.shortLabel.toUpperCase()}'
                            : 'YOUR FIRST CYCLE',
                        style: AppTheme.sans(
                          9.5,
                          weight: FontWeight.w800,
                          color: AppColors.sageLight,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ),
                    Icon(
                      hasIntake
                          ? Icons.alt_route_rounded
                          : Icons.lock_outline_rounded,
                      size: 16,
                      color: AppColors.gold,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  hasIntake
                      ? 'Start with\nnoticing.'
                      : 'A path is built\nfrom your map.',
                  style: AppTheme.display(
                    34,
                    color: AppColors.paper,
                    height: 1.02,
                    letterSpacing: -0.9,
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Text(
                    hasIntake
                        ? 'Week one is open. We begin with '
                              '${intake.concern.sentenceLabel} and '
                              'keep missions to ${intake.timeLabel} a day. '
                              'Nothing here is a streak you can lose.'
                        : 'After the five-minute intake, we choose a track and '
                              'arrange small missions around your time, '
                              'language and faith lens. Nothing here is a '
                              'streak you can lose.',
                    style: AppTheme.sans(
                      13.5,
                      color: AppColors.paper.withValues(alpha: 0.72),
                      height: 1.55,
                    ),
                  ),
                ),
                if (hasIntake) ...[
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => _openMap(context),
                    icon: const Icon(Icons.map_outlined, size: 17),
                    label: const Text('Open my Wellness Map'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.paper,
                      foregroundColor: AppColors.forest,
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      textStyle: AppTheme.sans(13, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'The four-week arc',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          for (var index = 0; index < weeks.length; index++) ...[
            _WeekCard(
              week: weeks[index],
              isOpen: hasIntake && index == 0,
              isLast: index == weeks.length - 1,
            ),
            if (index != weeks.length - 1) const SizedBox(height: 10),
          ],
          const SizedBox(height: 20),
          SafetyNote(
            text: hasIntake
                ? 'Week one opens immediately. The next week unlocks at 60% '
                      'completion. Two skipped missions simplify the plan '
                      'instead of punishing you.'
                : 'Your path unlocks after intake. The first week opens '
                      'immediately; the next week unlocks at 60% completion. '
                      'Two skipped missions simplify the plan instead of '
                      'punishing you.',
            icon: Icons.alt_route_rounded,
          ),
          const SizedBox(height: 20),
          if (hasIntake)
            FilledButton.icon(
              onPressed: () => _openMap(context),
              icon: const Icon(Icons.map_outlined, size: 17),
              label: const Text('See where this path starts'),
            )
          else
            FilledButton.icon(
              onPressed: () => _openIntake(context),
              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
              label: const Text('Start my intake to unlock'),
            ),
        ],
      ),
    );
  }
}

class _PersonalPath extends StatelessWidget {
  const _PersonalPath({required this.intake, this.onOpenJournal});

  final IntakeRecord intake;
  final VoidCallback? onOpenJournal;

  Future<void> _openCheckIn(BuildContext context) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<bool>(builder: (_) => const CheckInScreen()));
  }

  Future<void> _openReview(BuildContext context, int week) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => WeeklyReviewFlow(week: week)),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Week $week review saved.')));
    }
  }

  void _openMap(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const WellnessMapScreen()));
  }

  void _openSupport(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
  }

  void _openTrend(BuildContext context) {
    showMoodTrendSheet(context, AppScope.of(context).checkIns);
  }

  Future<void> _recordMission(
    BuildContext context, {
    required int week,
    required PathMission mission,
    required DayMissionRecord? record,
    required MissionStatus status,
  }) async {
    final now = DateTime.now();
    await AppScope.of(context).saveMissionRecord(
      DayMissionRecord(
        dayKey: dayKeyFor(now),
        missionId: mission.id,
        baseMissionId: record?.baseMissionId ?? mission.id,
        week: week,
        status: status,
        updatedAt: now,
      ),
    );
  }

  Future<void> _swapMission(
    BuildContext context, {
    required int week,
    required PathMission mission,
    required DayMissionRecord? record,
    required Iterable<DayMissionRecord> records,
  }) async {
    final alternate = alternateMission(
      intake: intake,
      week: week,
      current: mission,
      records: records,
    );
    if (identical(alternate, mission)) return;
    final now = DateTime.now();
    await AppScope.of(context).saveMissionRecord(
      DayMissionRecord(
        dayKey: dayKeyFor(now),
        missionId: alternate.id,
        baseMissionId: record?.baseMissionId ?? mission.id,
        week: week,
        status: MissionStatus.pending,
        updatedAt: now,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final records = state.missionRecords.values;
    final week = unlockedWeek(records, state.weeklyReviews);
    final now = DateTime.now();
    final todayKey = dayKeyFor(now);
    final todayCheckIn = state.checkInForDay(todayKey);
    final hasJournalToday = state.journalEntriesForDay(todayKey).isNotEmpty;
    final rawTodayRecord = state.missionRecordForDay(todayKey);
    final todayRecord = rawTodayRecord?.week == week ? rawTodayRecord : null;
    final finishedToday = hasFinishedToday(records, todayKey, week);
    final currentMission = finishedToday
        ? null
        : missionForToday(
            intake: intake,
            week: week,
            todayKey: todayKey,
            records: records,
          );
    final weekDone = doneMissionsInWeek(records, week);
    final weekMissions = buildWeekMissions(intake, week);
    final byBase = <String, DayMissionRecord>{
      for (final record in records.where((record) => record.week == week))
        record.baseMissionId: record,
    };
    final todayBaseId = finishedToday
        ? null
        : todayRecord?.baseMissionId ?? currentMission?.id;
    final review = state.weeklyReviewForWeek(week);
    final recentCheckIns = checkInsInLastDays(state.checkIns, 7);
    final lowDays = lowMoodStreak(state.checkIns);
    final requirement = nextWeekRequirement(
      intake: intake,
      week: week,
      records: records,
      reviews: state.weeklyReviews,
    );

    return AppPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeSlideIn(
            delay: AppMotion.stagger(0),
            child: PageHeader(
              title: 'Your path',
              subtitle:
                  'A four-week rhythm of small, private steps — shaped by your '
                  '${intake.recommendedTrack.shortLabel.toLowerCase()} intake.',
              trailing: Tag(
                text: '${intake.recommendedTrack.shortLabel} track',
                color: AppColors.forest,
                background: AppColors.sageSoft,
              ),
            ),
          ),
          const SizedBox(height: 26),
          FadeSlideIn(
            delay: AppMotion.stagger(1),
            child: _PathHero(
              intake: intake,
              week: week,
              weekDone: weekDone,
              requirement: requirement,
              checkIn: todayCheckIn,
              onCheckIn: () => _openCheckIn(context),
              onOpenMap: () => _openMap(context),
            ),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: AppMotion.stagger(2),
            child: DailyLoopSection(
              intake: intake,
              week: week,
              checkIn: todayCheckIn,
              mission: currentMission,
              missionRecord: todayRecord,
              weekDone: weekDone,
              nextWeekStartsTomorrow: finishedToday,
              trendCheckIns: recentCheckIns,
              trendInsight: trendInsight(recentCheckIns),
              onCheckIn: () => _openCheckIn(context),
              onOpenJournal: onOpenJournal,
              hasJournalToday: hasJournalToday,
              onDoneMission: currentMission == null
                  ? () {}
                  : () => _recordMission(
                      context,
                      week: week,
                      mission: currentMission,
                      record: todayRecord,
                      status: MissionStatus.done,
                    ),
              onSkipMission: currentMission == null
                  ? () {}
                  : () => _recordMission(
                      context,
                      week: week,
                      mission: currentMission,
                      record: todayRecord,
                      status: MissionStatus.skipped,
                    ),
              onSwapMission: currentMission == null
                  ? () {}
                  : () => _swapMission(
                      context,
                      week: week,
                      mission: currentMission,
                      record: todayRecord,
                      records: records,
                    ),
              onUndoMission: () =>
                  AppScope.of(context).removeMissionRecord(todayKey),
              onOpenTrend: () => _openTrend(context),
              onOpenPath: null,
              onSupport: () => _openSupport(context),
            ),
          ),
          if (lowDays >= 3) ...[
            const SizedBox(height: 14),
            FadeSlideIn(
              delay: AppMotion.stagger(3),
              child: SupportNudgeCard(
                lowDays: lowDays,
                onSupport: () => _openSupport(context),
              ),
            ),
          ],
          if (weekHasReview(week)) ...[
            const SizedBox(height: 22),
            FadeSlideIn(
              delay: AppMotion.stagger(4),
              child: _WeeklyReviewCard(
                week: week,
                review: review,
                intake: intake,
                onReview: () => _openReview(context, week),
                onSupport: () => _openSupport(context),
              ),
            ),
          ],
          const SizedBox(height: 22),
          FadeSlideIn(
            delay: AppMotion.stagger(5),
            child: _ThisWeekCard(
              intake: intake,
              week: week,
              missions: weekMissions,
              recordsByBase: byBase,
              todayBaseId: todayBaseId,
            ),
          ),
          const SizedBox(height: 24),
          FadeSlideIn(
            delay: AppMotion.stagger(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The four-week arc',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                for (var index = 0; index < 4; index++) ...[
                  _WeekCard(
                    week: buildPathWeeks(intake)[index],
                    isOpen: week == index + 1,
                    isPast: index + 1 < week,
                    progressNote: _weekLockNote(index + 1, week),
                    isLast: index == 3,
                  ),
                  if (index != 3) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: AppMotion.stagger(7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SafetyNote(
                  text:
                      'Week one opens immediately. Week 2 and Week 3 open after '
                      'five completed steps and the weekly review. Two skipped '
                      'missions simplify the plan instead of punishing you.',
                  icon: Icons.alt_route_rounded,
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _openMap(context),
                      icon: const Icon(Icons.map_outlined, size: 17),
                      label: const Text('Open my Wellness Map'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openSupport(context),
                      icon: const Icon(Icons.favorite_border_rounded, size: 16),
                      label: const Text('Support now'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.clay,
                        side: const BorderSide(color: AppColors.line),
                        minimumSize: const Size(0, 54),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _weekLockNote(int weekNumber, int activeWeek) {
    if (weekNumber <= activeWeek) return null;
    if (weekNumber == 2) {
      return 'Opens after 5 Week 1 steps and a Week 1 review.';
    }
    if (weekNumber == 3) return 'Opens after 5 Week 2 steps and a review.';
    return 'Opens after 5 Week 3 steps.';
  }
}

class _PathHero extends StatelessWidget {
  const _PathHero({
    required this.intake,
    required this.week,
    required this.weekDone,
    required this.requirement,
    required this.checkIn,
    required this.onCheckIn,
    required this.onOpenMap,
  });

  final IntakeRecord intake;
  final int week;
  final int weekDone;
  final String requirement;
  final DailyCheckIn? checkIn;
  final VoidCallback onCheckIn;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final title = switch (week) {
      1 => 'Start with\nnoticing.',
      2 => 'Practise\nsettling.',
      3 => 'Let someone\nin.',
      _ => 'Keep what\nholds you.',
    };
    final stepsDone = weekDone.clamp(0, missionsToUnlock);
    final progress = (stepsDone / missionsToUnlock).clamp(0.0, 1.0);
    final progressCopy = weekDone == 0
        ? 'Week $week is open. $requirement Nothing here is a '
              'streak you can lose.'
        : weekDone >= missionsToUnlock
        ? 'Week $week is open. All five steps are complete. $requirement'
        : 'Week $week is open. You have completed $stepsDone of '
              '$missionsToUnlock steps toward the next part. $requirement';
    return SoftCard(
      gradient: AppGradients.forest,
      borderColor: Colors.transparent,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'YOUR FIRST CYCLE · ${intake.recommendedTrack.shortLabel.toUpperCase()}',
                  style: AppTheme.sans(
                    9.5,
                    weight: FontWeight.w800,
                    color: AppColors.sageLight,
                    letterSpacing: 1.6,
                  ),
                ),
              ),
              Icon(
                week == 1 ? Icons.alt_route_rounded : Icons.wb_sunny_outlined,
                size: 16,
                color: AppColors.gold,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppTheme.display(
              34,
              color: AppColors.paper,
              height: 1.02,
              letterSpacing: -0.9,
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Text(
              progressCopy,
              style: AppTheme.sans(
                13.5,
                color: AppColors.paper.withValues(alpha: 0.74),
                height: 1.55,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: AppMotion.of(context, AppMotion.slow),
                  curve: AppMotion.ease,
                  builder: (context, value, child) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: AppColors.paper.withValues(
                          alpha: 0.16,
                        ),
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.gold,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$stepsDone / $missionsToUnlock',
                style: AppTheme.sans(
                  10,
                  weight: FontWeight.w700,
                  color: AppColors.paper.withValues(alpha: 0.66),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: onCheckIn,
                icon: const Icon(Icons.mood_outlined, size: 17),
                label: Text(
                  checkIn == null ? 'Today’s check-in' : 'Update check-in',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.paper,
                  foregroundColor: AppColors.forest,
                  minimumSize: const Size(0, 46),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  textStyle: AppTheme.sans(13, weight: FontWeight.w700),
                ),
              ),
              OutlinedButton.icon(
                onPressed: onOpenMap,
                icon: const Icon(Icons.map_outlined, size: 16),
                label: const Text('Open my Wellness Map'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.paper,
                  side: BorderSide(
                    color: AppColors.paper.withValues(alpha: 0.26),
                  ),
                  minimumSize: const Size(0, 46),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: AppTheme.sans(12.5, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThisWeekCard extends StatelessWidget {
  const _ThisWeekCard({
    required this.intake,
    required this.week,
    required this.missions,
    required this.recordsByBase,
    required this.todayBaseId,
  });

  final IntakeRecord intake;
  final int week;
  final List<PathMission> missions;
  final Map<String, DayMissionRecord> recordsByBase;
  final String? todayBaseId;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SectionLabel(
                  'This week · Week $week · ${weekTheme(week)}',
                ),
              ),
              const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: AppColors.muted,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Seven small steps. One is enough for today.',
            style: AppTheme.sans(12, color: AppColors.body, height: 1.45),
          ),
          const SizedBox(height: 12),
          for (var index = 0; index < missions.length; index++) ...[
            _WeekMissionRow(
              intake: intake,
              base: missions[index],
              record: recordsByBase[missions[index].id],
              isToday: todayBaseId == missions[index].id,
            ),
            if (index != missions.length - 1) const SizedBox(height: 4),
          ],
        ],
      ),
    );
  }
}

class _WeekMissionRow extends StatelessWidget {
  const _WeekMissionRow({
    required this.intake,
    required this.base,
    required this.record,
    required this.isToday,
  });

  final IntakeRecord intake;
  final PathMission base;
  final DayMissionRecord? record;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final status = record?.status ?? MissionStatus.pending;
    final displayed = record == null
        ? base
        : missionById(intake, record!.missionId) ?? base;
    final done = status == MissionStatus.done;
    final skipped = status == MissionStatus.skipped;
    final active = isToday || done;
    final accent = done
        ? AppColors.forest
        : skipped
        ? AppColors.clay
        : isToday
        ? AppColors.amber
        : AppColors.muted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: isToday ? AppColors.sageSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 25,
            height: 25,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: done
                  ? AppColors.forest
                  : skipped
                  ? AppColors.claySoft
                  : AppColors.paper,
              shape: BoxShape.circle,
              border: Border.all(
                color: done
                    ? AppColors.forest
                    : skipped
                    ? AppColors.clay.withValues(alpha: 0.3)
                    : AppColors.line,
              ),
            ),
            child: done
                ? const Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: AppColors.paper,
                  )
                : skipped
                ? const Icon(
                    Icons.remove_rounded,
                    size: 14,
                    color: AppColors.clay,
                  )
                : Text(
                    '${base.day}',
                    style: AppTheme.sans(
                      9,
                      weight: FontWeight.w800,
                      color: isToday ? AppColors.forest : AppColors.muted,
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        displayed.title,
                        style: AppTheme.sans(
                          12,
                          weight: active ? FontWeight.w700 : FontWeight.w600,
                          color: active ? AppColors.ink : AppColors.body,
                          height: 1.4,
                        ),
                      ),
                    ),
                    if (isToday && !done && !skipped) ...[
                      const SizedBox(width: 6),
                      const Tag(
                        text: 'Today',
                        color: AppColors.forest,
                        background: AppColors.paper,
                      ),
                    ] else if (done) ...[
                      const SizedBox(width: 6),
                      const Tag(
                        text: 'Done',
                        color: AppColors.forest,
                        background: AppColors.sageSoft,
                      ),
                    ] else if (skipped) ...[
                      const SizedBox(width: 6),
                      const Tag(
                        text: 'Resting',
                        color: AppColors.clay,
                        background: AppColors.claySoft,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${displayed.kind.shortLabel}  ·  ${displayed.minutesLabel}'
                  '${record != null && record!.missionId != base.id ? '  ·  swapped' : ''}',
                  style: AppTheme.sans(9.8, color: accent, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyReviewCard extends StatelessWidget {
  const _WeeklyReviewCard({
    required this.week,
    required this.review,
    required this.intake,
    required this.onReview,
    required this.onSupport,
  });

  final int week;
  final WeeklyReview? review;
  final IntakeRecord intake;
  final VoidCallback onReview;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    final saved = review;
    return SoftCard(
      color: saved == null ? AppColors.claySoft : AppColors.paper,
      borderColor: saved == null
          ? AppColors.clay.withValues(alpha: 0.2)
          : AppColors.line,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: SectionLabel('Week $week review')),
              Tag(
                text: saved == null ? 'Ready' : 'Saved',
                color: saved == null ? AppColors.clay : AppColors.forest,
                background: saved == null
                    ? AppColors.paper
                    : AppColors.sageSoft,
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            saved == null ? 'A short look back.' : 'Your review is here.',
            style: AppTheme.display(25, height: 1.07, letterSpacing: -0.4),
          ),
          const SizedBox(height: 6),
          Text(
            saved == null
                ? 'The same wellbeing questions, once more. It helps Week '
                      '${week + 1} start in the right place — and it is not a '
                      'test.'
                : '${scoreShiftLabel(saved, intake)} ${saved.riskBand.label} '
                      'support band. Completed ${formatDate(saved.completedAt)}.',
            style: AppTheme.sans(11.8, color: AppColors.body, height: 1.5),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onReview,
                icon: const Icon(Icons.assignment_outlined, size: 16),
                label: Text(
                  saved == null ? 'Start week $week review' : 'Review again',
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                ),
              ),
              if (saved != null && saved.riskBand != RiskBand.green)
                TextButton(
                  onPressed: onSupport,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.clay,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: const Text('Support now'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.week,
    required this.isOpen,
    this.isPast = false,
    this.progressNote,
    this.isLast = false,
  });

  final WeekPlan week;
  final bool isOpen;
  final bool isPast;
  final String? progressNote;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 18, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isOpen
                      ? AppColors.forest
                      : isPast
                      ? AppColors.forestSoft
                      : AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  '0${week.number}',
                  style: AppTheme.sans(
                    11,
                    weight: FontWeight.w800,
                    color: isOpen ? AppColors.paper : AppColors.forest,
                  ),
                ),
              ),
              if (!isLast)
                Container(
                  width: 1,
                  height: 34,
                  margin: const EdgeInsets.only(top: 6),
                  color: AppColors.line,
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Week ${week.number}',
                      style: AppTheme.sans(
                        9.5,
                        weight: FontWeight.w800,
                        color: AppColors.muted,
                        letterSpacing: 1,
                      ),
                    ),
                    if (isOpen)
                      const Tag(
                        text: 'Open now',
                        color: AppColors.forest,
                        background: AppColors.sageSoft,
                      )
                    else if (isPast)
                      const Tag(
                        text: 'Complete',
                        color: AppColors.forest,
                        background: AppColors.forestSoft,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  week.theme,
                  style: AppTheme.display(22, height: 1.1, letterSpacing: -0.3),
                ),
                Text(
                  week.subtitle,
                  style: AppTheme.sans(
                    12,
                    weight: FontWeight.w600,
                    color: AppColors.body,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  week.examples,
                  style: AppTheme.sans(
                    11.5,
                    color: AppColors.muted,
                    height: 1.45,
                  ),
                ),
                if (progressNote != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    progressNote!,
                    style: AppTheme.sans(
                      10,
                      weight: FontWeight.w600,
                      color: AppColors.clay,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Icon(
            isOpen
                ? Icons.play_circle_outline_rounded
                : isPast
                ? Icons.check_circle_outline_rounded
                : Icons.lock_outline_rounded,
            size: 16,
            color: isOpen || isPast ? AppColors.forest : AppColors.muted,
          ),
        ],
      ),
    );
  }
}

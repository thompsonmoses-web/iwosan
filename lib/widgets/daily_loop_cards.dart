import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/daily_loop.dart';
import '../models/intake.dart';
import 'page.dart';
import 'soft_card.dart';
import 'visual_motifs.dart';

/// The two daily actions: a sixty-second check-in and one small practice.
class DailyLoopSection extends StatelessWidget {
  const DailyLoopSection({
    super.key,
    required this.intake,
    required this.week,
    required this.checkIn,
    required this.mission,
    required this.missionRecord,
    required this.weekDone,
    required this.nextWeekStartsTomorrow,
    required this.trendCheckIns,
    required this.trendInsight,
    required this.onCheckIn,
    required this.onStartPractice,
    required this.onDoneMission,
    required this.onSkipMission,
    required this.onSwapMission,
    required this.onUndoMission,
    required this.onOpenTrend,
    required this.onOpenPath,
    required this.onSupport,
    this.onOpenJournal,
    this.hasJournalToday = false,
  });

  final IntakeRecord intake;
  final int week;
  final DailyCheckIn? checkIn;
  final PathMission? mission;
  final DayMissionRecord? missionRecord;
  final int weekDone;
  final bool nextWeekStartsTomorrow;
  final List<DailyCheckIn> trendCheckIns;
  final String trendInsight;
  final VoidCallback onCheckIn;
  final VoidCallback onStartPractice;
  final VoidCallback onDoneMission;
  final VoidCallback onSkipMission;
  final VoidCallback onSwapMission;
  final VoidCallback onUndoMission;
  final VoidCallback onOpenTrend;
  final VoidCallback? onOpenPath;
  final VoidCallback onSupport;
  final VoidCallback? onOpenJournal;
  final bool hasJournalToday;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final checkInCard = CheckInCard(
          checkIn: checkIn,
          nextMission: mission,
          onStartNext: onStartPractice,
          onCheckIn: onCheckIn,
          onOpenTrend: onOpenTrend,
          onOpenJournal: onOpenJournal,
          hasJournalToday: hasJournalToday,
        );
        final missionCard = DailyMissionCard(
          week: week,
          mission: mission,
          record: missionRecord,
          weekDone: weekDone,
          nextWeekStartsTomorrow: nextWeekStartsTomorrow,
          onStartPractice: onStartPractice,
          onDone: onDoneMission,
          onSkip: onSkipMission,
          onSwap: onSwapMission,
          onUndo: onUndoMission,
          onOpenPath: onOpenPath,
        );
        if (!wide) {
          return Column(
            children: [checkInCard, const SizedBox(height: 14), missionCard],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 5, child: checkInCard),
            const SizedBox(width: 16),
            Expanded(flex: 6, child: missionCard),
          ],
        );
      },
    );
  }
}

class CheckInCard extends StatelessWidget {
  const CheckInCard({
    super.key,
    required this.checkIn,
    required this.onCheckIn,
    required this.onOpenTrend,
    this.nextMission,
    this.onStartNext,
    this.onOpenJournal,
    this.hasJournalToday = false,
  });

  final DailyCheckIn? checkIn;
  final PathMission? nextMission;
  final VoidCallback? onStartNext;
  final VoidCallback onCheckIn;
  final VoidCallback onOpenTrend;
  final VoidCallback? onOpenJournal;
  final bool hasJournalToday;

  @override
  Widget build(BuildContext context) {
    final entry = checkIn;
    return SoftCard(
      padding: const EdgeInsets.all(18),
      color: entry == null ? AppColors.paper : AppColors.sageSoft,
      borderColor: entry == null
          ? AppColors.line
          : AppColors.sage.withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Today’s check-in'),
          const SizedBox(height: 11),
          Text(
            entry == null ? 'How is today,\nreally?' : 'Checked in.',
            style: AppTheme.display(20, height: 1.06, letterSpacing: -0.5),
          ),
          const SizedBox(height: 7),
          if (entry == null)
            Text(
              'Mood, sleep, energy, one trigger and one small win. '
              'No performance, no score.',
              style: AppTheme.sans(12.5, color: AppColors.body, height: 1.5),
            )
          else ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _MiniStat(label: 'Mood', value: moodLabel(entry.mood)),
                _MiniStat(label: 'Sleep', value: sleepLabel(entry.sleep)),
                _MiniStat(label: 'Energy', value: energyLabel(entry.energy)),
              ],
            ),
            if (entry.winText.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                '“${entry.winText}”',
                style: AppTheme.sans(
                  11.5,
                  color: AppColors.forestDeep,
                  height: 1.45,
                ).copyWith(fontStyle: FontStyle.italic),
              ),
            ],
          ],
          if (entry != null && nextMission != null && onStartNext != null) ...[
            const SizedBox(height: 12),
            _NextStepLink(mission: nextMission!, onTap: onStartNext!),
          ],
          const SizedBox(height: 15),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (entry == null)
                FilledButton.icon(
                  onPressed: onCheckIn,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: const Text('Check in'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    textStyle: AppTheme.sans(13, weight: FontWeight.w700),
                  ),
                )
              else
                OutlinedButton(
                  onPressed: onCheckIn,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.forest,
                    side: const BorderSide(color: AppColors.line),
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    textStyle: AppTheme.sans(12.5, weight: FontWeight.w700),
                  ),
                  child: const Text('Edit check-in'),
                ),
              if (entry != null && onOpenJournal != null)
                TextButton.icon(
                  onPressed: onOpenJournal,
                  icon: const Icon(Icons.edit_note_rounded, size: 16),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.clay,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                  ),
                  label: Text(
                    hasJournalToday ? 'Open journal' : 'Private note',
                  ),
                ),
              TextButton(
                onPressed: onOpenTrend,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.forest,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                ),
                child: const Text('See trend'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.sage.withValues(alpha: 0.18)),
      ),
      child: RichText(
        text: TextSpan(
          style: AppTheme.sans(10.5, color: AppColors.body),
          children: [
            TextSpan(
              text: '$label  ',
              style: AppTheme.sans(9.5, color: AppColors.muted),
            ),
            TextSpan(
              text: value,
              style: AppTheme.sans(
                10.5,
                weight: FontWeight.w700,
                color: AppColors.forestDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A compact bridge from a saved check-in to today's one recommended practice.
///
/// It is deliberately a link, not a second copy of the mission card: the
/// detailed mission stays below (or beside) it, and this line makes the next
/// step obvious at the moment someone has just checked in.
class _NextStepLink extends StatelessWidget {
  const _NextStepLink({required this.mission, required this.onTap});

  final PathMission mission;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Start next practice: ${mission.title}',
      excludeSemantics: true,
      child: Material(
        color: AppColors.paper.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          key: const ValueKey('check-in-next-step'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 9, 8, 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.sage.withValues(alpha: 0.24)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.play_circle_outline_rounded,
                  size: 18,
                  color: AppColors.forest,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NEXT PRACTICE',
                        style: AppTheme.sans(
                          8.5,
                          weight: FontWeight.w800,
                          color: AppColors.forest,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        mission.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.sans(
                          11.5,
                          weight: FontWeight.w700,
                          color: AppColors.forestDeep,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${mission.minutesLabel} · ${mission.kind.shortLabel}',
                        style: AppTheme.sans(
                          9.5,
                          color: AppColors.muted,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: AppColors.forest,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DailyMissionCard extends StatelessWidget {
  const DailyMissionCard({
    super.key,
    required this.week,
    required this.mission,
    required this.record,
    required this.weekDone,
    required this.nextWeekStartsTomorrow,
    required this.onStartPractice,
    required this.onDone,
    required this.onSkip,
    required this.onSwap,
    required this.onUndo,
    required this.onOpenPath,
  });

  final int week;
  final PathMission? mission;
  final DayMissionRecord? record;
  final int weekDone;
  final bool nextWeekStartsTomorrow;
  final VoidCallback onStartPractice;
  final VoidCallback onDone;
  final VoidCallback onSkip;
  final VoidCallback onSwap;
  final VoidCallback onUndo;
  final VoidCallback? onOpenPath;

  @override
  Widget build(BuildContext context) {
    if (nextWeekStartsTomorrow || mission == null) {
      return _MissionShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: SectionLabel('Your path')),
                const Icon(
                  Icons.alt_route_rounded,
                  size: 17,
                  color: AppColors.forest,
                ),
              ],
            ),
            const SizedBox(height: 11),
            Text(
              'Week $week is open.',
              style: AppTheme.display(20, height: 1.06, letterSpacing: -0.5),
            ),
            const SizedBox(height: 7),
            Text(
              'You have done what today could hold. The first practice of the '
              'new week can wait for tomorrow — there is no streak to protect.',
              style: AppTheme.sans(12.5, color: AppColors.body, height: 1.5),
            ),
            const SizedBox(height: 14),
            if (onOpenPath != null)
              OutlinedButton.icon(
                onPressed: onOpenPath,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('See the path'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.forest,
                  side: const BorderSide(color: AppColors.line),
                  minimumSize: const Size(0, 44),
                ),
              ),
          ],
        ),
      );
    }

    final step = mission!;
    final status = record?.status ?? MissionStatus.pending;

    if (status == MissionStatus.done) {
      final stepsDone = weekDone.clamp(0, 5);
      return _MissionShell(
        color: AppColors.sageSoft,
        borderColor: AppColors.sage.withValues(alpha: 0.28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: SectionLabel('Today’s practice')),
                _StatusPill(
                  icon: Icons.check_rounded,
                  label: 'Saved',
                  color: AppColors.forest,
                  background: AppColors.paper,
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Center(child: BloomMotif(size: 54)),
            const SizedBox(height: 6),
            Text(
              'That counts.',
              style: AppTheme.display(20, height: 1.06, letterSpacing: -0.5),
            ),
            const SizedBox(height: 6),
            Text(
              step.title,
              style: AppTheme.sans(
                13,
                weight: FontWeight.w700,
                color: AppColors.forestDeep,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              stepsDone >= 5
                  ? 'One small thing, kept. Week $week has all five practices '
                        'toward what comes next.'
                  : 'One small thing, kept. Week $week has $stepsDone of 5 '
                        'practices toward what comes next.',
              style: AppTheme.sans(11.5, color: AppColors.body, height: 1.45),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: onUndo,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.body,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: const Text('Undo'),
            ),
          ],
        ),
      );
    }

    if (status == MissionStatus.skipped) {
      return _MissionShell(
        color: AppColors.claySoft,
        borderColor: AppColors.clay.withValues(alpha: 0.2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: SectionLabel('Today’s practice')),
                _StatusPill(
                  icon: Icons.nights_stay_outlined,
                  label: 'Resting',
                  color: AppColors.clay,
                  background: AppColors.paper,
                ),
              ],
            ),
            const SizedBox(height: 11),
            Text(
              'Not today.\nThat is allowed.',
              style: AppTheme.display(20, height: 1.06, letterSpacing: -0.5),
            ),
            const SizedBox(height: 7),
            Text(
              'We will keep tomorrow lighter. Nothing has been lost, and you '
              'can come back to this practice if it would help.',
              style: AppTheme.sans(12.5, color: AppColors.body, height: 1.5),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 4,
              children: [
                TextButton(
                  onPressed: onUndo,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.forest,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: const Text('Try it anyway'),
                ),
                TextButton(
                  onPressed: onSwap,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.clay,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: const Text('Swap this'),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return _MissionShell(
      color: AppColors.sageSoft,
      borderColor: AppColors.sageLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SectionLabel('Today’s practice · ${step.minutesLabel}'),
              ),
              _StatusPill(
                icon: _kindIcon(step.kind),
                label: step.kind.shortLabel,
                color: AppColors.forest,
                background: AppColors.sageSoft,
              ),
            ],
          ),
          const SizedBox(height: 11),
          Text(
            step.title,
            style: AppTheme.display(19, height: 1.08, letterSpacing: -0.4),
          ),
          const SizedBox(height: 7),
          Text(
            step.detail,
            style: AppTheme.sans(12.5, color: AppColors.body, height: 1.5),
          ),
          const SizedBox(height: 7),
          Text(
            'A guided practice, not a task to tick off.',
            style: AppTheme.sans(10.5, color: AppColors.muted),
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 6,
            runSpacing: 0,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 13,
                color: AppColors.muted,
              ),
              Text(
                '${step.minutesLabel}  ·  fits your day',
                style: AppTheme.sans(10.5, color: AppColors.muted),
              ),
              TextButton(
                onPressed: () => _showWhy(context, step),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.forest,
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  textStyle: AppTheme.sans(11, weight: FontWeight.w700),
                ),
                child: const Text('Why this helps'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onStartPractice,
                icon: const Icon(Icons.play_arrow_rounded, size: 17),
                label: const Text('Start practice'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  textStyle: AppTheme.sans(12.5, weight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: onDone,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.forest,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  textStyle: AppTheme.sans(11.5, weight: FontWeight.w700),
                ),
                child: const Text('Mark done'),
              ),
              TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.body,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  textStyle: AppTheme.sans(11.5, weight: FontWeight.w700),
                ),
                child: const Text('Not today'),
              ),
              TextButton(
                onPressed: onSwap,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.clay,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  textStyle: AppTheme.sans(11.5, weight: FontWeight.w700),
                ),
                child: const Text('Swap'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MissionShell extends StatelessWidget {
  const _MissionShell({
    required this.child,
    this.color = AppColors.paper,
    this.borderColor = AppColors.line,
  });

  final Widget child;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(18),
      color: color,
      borderColor: borderColor,
      child: child,
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            label.toUpperCase(),
            style: AppTheme.sans(
              8,
              weight: FontWeight.w800,
              color: color,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

IconData _kindIcon(MissionKind kind) => switch (kind) {
  MissionKind.micro => Icons.spa_outlined,
  MissionKind.reflection => Icons.edit_note_rounded,
  MissionKind.social => Icons.people_outline_rounded,
  MissionKind.human => Icons.favorite_border_rounded,
};

void _showWhy(BuildContext context, PathMission mission) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Why this practice?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mission.title,
            style: AppTheme.sans(
              13,
              weight: FontWeight.w700,
              color: AppColors.ink,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            mission.why,
            style: AppTheme.sans(13, color: AppColors.body, height: 1.55),
          ),
          const SizedBox(height: 12),
          Text(
            'This is a small practice, not a diagnosis or a test.',
            style: AppTheme.sans(11, color: AppColors.muted, height: 1.4),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

class MoodTrendCard extends StatelessWidget {
  const MoodTrendCard({
    super.key,
    required this.checkIns,
    required this.insight,
    required this.onOpenTrend,
  });

  final List<DailyCheckIn> checkIns;
  final String insight;
  final VoidCallback onOpenTrend;

  @override
  Widget build(BuildContext context) {
    final average = averageMood(checkIns);
    return SoftCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const SectionLabel('Your week, gently'),
              Text(
                checkIns.isEmpty
                    ? 'No entries yet'
                    : '${checkIns.length} check-ins',
                style: AppTheme.sans(9.5, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 13),
          MoodBars(checkIns: checkIns, days: 7),
          const SizedBox(height: 13),
          Text(
            insight,
            style: AppTheme.sans(12, color: AppColors.body, height: 1.5),
          ),
          if (average != null) ...[
            const SizedBox(height: 7),
            Text(
              'Average mood ${average.toStringAsFixed(1)} of 5  ·  not a score for who you are',
              style: AppTheme.sans(9.8, color: AppColors.muted),
            ),
          ],
          const SizedBox(height: 8),
          TextButton(
            onPressed: onOpenTrend,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.forest,
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              textStyle: AppTheme.sans(11.5, weight: FontWeight.w700),
            ),
            child: const Text('See 7 and 30 days'),
          ),
        ],
      ),
    );
  }
}

/// A small, label-free mood chart. Missing days are shown as quiet marks, not
/// as failures.
class MoodBars extends StatelessWidget {
  const MoodBars({super.key, required this.checkIns, required this.days});

  final List<DailyCheckIn> checkIns;
  final int days;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entries = {for (final entry in checkIns) entry.dayKey: entry};
    final dates = [
      for (var offset = days - 1; offset >= 0; offset--)
        today.subtract(Duration(days: offset)),
    ];
    final compact = days > 10;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: AppMotion.of(context, AppMotion.slow),
      curve: AppMotion.ease,
      builder: (context, progress, child) {
        return SizedBox(
          height: compact ? 82 : 92,
          child: Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final date in dates)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 1 : 3,
                          ),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: _bar(date, entries, progress, compact),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              if (compact)
                Row(
                  children: [
                    Text(
                      '30 days ago',
                      style: AppTheme.sans(8.5, color: AppColors.muted),
                    ),
                    const Spacer(),
                    Text(
                      'Today',
                      style: AppTheme.sans(8.5, color: AppColors.muted),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    for (final date in dates)
                      Expanded(
                        child: Text(
                          shortWeekday(date),
                          textAlign: TextAlign.center,
                          style: AppTheme.sans(
                            7.5,
                            color: AppColors.muted,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _bar(
    DateTime date,
    Map<String, DailyCheckIn> entries,
    double progress,
    bool compact,
  ) {
    final mood = entries[dayKeyFor(date)]?.mood;
    final tone = _barColor(mood);
    return Container(
      width: compact ? 4 : 20,
      height: _barHeight(mood) * progress,
      decoration: BoxDecoration(
        color: mood == null ? tone : null,
        gradient: mood == null
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(tone, Colors.white, 0.18)!,
                  tone,
                  Color.lerp(tone, Colors.black, 0.06)!,
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
        borderRadius: BorderRadius.circular(99),
        boxShadow: mood == null || compact
            ? null
            : [
                BoxShadow(
                  color: tone.withValues(alpha: 0.16),
                  blurRadius: 7,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
    );
  }

  double _barHeight(int? mood) {
    if (mood == null) return 5;
    return 10 + ((mood.clamp(1, 5) - 1) / 4) * 45;
  }

  Color _barColor(int? mood) {
    if (mood == null) return AppColors.line;
    return AppColors.moodTone(mood);
  }
}

class SupportNudgeCard extends StatelessWidget {
  const SupportNudgeCard({
    super.key,
    required this.lowDays,
    required this.onSupport,
  });

  final int lowDays;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: AppColors.claySoft,
      borderColor: AppColors.clay.withValues(alpha: 0.22),
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.paper.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              size: 19,
              color: AppColors.clay,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lowDays >= 3
                      ? 'A few heavy days in a row.'
                      : 'Today looks heavy.',
                  style: AppTheme.sans(
                    13.5,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'You do not have to wait for a crisis to talk to someone. '
                  'A short call can be enough for today.',
                  style: AppTheme.sans(
                    11.8,
                    color: AppColors.body,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onSupport,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.clay,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              textStyle: AppTheme.sans(11.5, weight: FontWeight.w700),
            ),
            child: const Text('Support'),
          ),
        ],
      ),
    );
  }
}

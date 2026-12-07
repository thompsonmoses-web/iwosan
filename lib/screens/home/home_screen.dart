import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/daily_loop.dart';
import '../../models/intake.dart';
import '../../models/mission_library.dart';
import '../../models/wellness_map.dart';
import '../../state/app_scope.dart';
import '../../widgets/asset_motifs.dart';
import '../../widgets/breathing_sheet.dart';
import '../../widgets/daily_loop_cards.dart';
import '../../widgets/motion.dart';
import '../../widgets/page.dart';
import '../../widgets/practice_sheet.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/quick_exit.dart';
import '../../widgets/soft_card.dart';
import '../crisis/crisis_screen.dart';
import '../daily/check_in_screen.dart';
import '../daily/trend_sheet.dart';
import '../intake/intake_flow.dart';
import '../intake/wellness_map_screen.dart';

const _mindVideoUrl = 'https://www.youtube.com/watch?v=wfDTp2GogaQ';
const _mindVideoShareText =
    'A 2-minute mindful breathing video from Every Mind Matters (NHS): '
    '$_mindVideoUrl';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenPath,
    required this.onOpenYou,
    required this.onOpenJournal,
  });

  final VoidCallback onOpenPath;
  final VoidCallback onOpenYou;
  final VoidCallback onOpenJournal;

  void _openIntake(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const IntakeFlow()));
  }

  void _openMap(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const WellnessMapScreen()));
  }

  Future<void> _openCheckIn(BuildContext context) async {
    final saved = await Navigator.of(context)
        .push(MaterialPageRoute<bool>(builder: (_) => const CheckInScreen()));
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check-in saved. Your next small step is ready.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openTrend(BuildContext context) {
    showMoodTrendSheet(context, AppScope.of(context).checkIns);
  }

  void _openSupport(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
  }

  Future<void> _openMindVideo(BuildContext context) async {
    final uri = Uri.parse(_mindVideoUrl);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open the video. Search “Every Mind Matters mindful '
            'breathing” on YouTube.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _shareMindVideo(BuildContext context) async {
    final uri = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent(_mindVideoShareText)}',
    );
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open WhatsApp. Try the Watch button to open the video.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _recordMission(
    BuildContext context, {
    required int week,
    required PathMission mission,
    required DayMissionRecord? record,
    required MissionStatus status,
  }) async {
    final now = DateTime.now();
    final baseId = record?.baseMissionId ?? mission.id;
    await AppScope.of(context).saveMissionRecord(
      DayMissionRecord(
        dayKey: dayKeyFor(now),
        missionId: mission.id,
        baseMissionId: baseId,
        week: week,
        status: status,
        updatedAt: now,
      ),
    );
  }

  Future<void> _openPractice(
    BuildContext context, {
    required int week,
    required PathMission mission,
    required DayMissionRecord? record,
  }) async {
    final completed = await showPracticeSheet(context, mission: mission);
    if (completed != true || !context.mounted) return;
    await _recordMission(
      context,
      week: week,
      mission: mission,
      record: record,
      status: MissionStatus.done,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Practice saved. That counts.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _swapMission(
    BuildContext context, {
    required IntakeRecord intake,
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
    final profile = state.profile;
    final intake = state.intake;
    final name = profile?.pseudonym ?? 'Friend';
    final initial = profile?.initial ?? 'Y';
    final now = DateTime.now();
    final records = state.missionRecords.values;
    final week = intake == null
        ? 1
        : unlockedWeek(records, state.weeklyReviews);
    final todayKey = dayKeyFor(now);
    final todayCheckIn = state.checkInForDay(todayKey);
    final hasJournalToday = state.journalEntriesForDay(todayKey).isNotEmpty;
    final rawTodayRecord = state.missionRecordForDay(todayKey);
    final todayRecord = rawTodayRecord?.week == week ? rawTodayRecord : null;
    final finishedToday =
        intake != null && hasFinishedToday(records, todayKey, week);
    final weekDone = doneMissionsInWeek(records, week);
    final recentCheckIns = checkInsInLastDays(state.checkIns, 7);
    final lowDays = lowMoodStreak(state.checkIns);
    final currentMission = intake == null || finishedToday
        ? null
        : missionForToday(
            intake: intake,
            week: week,
            todayKey: todayKey,
            records: records,
          );
    final reminderItems = <_ReminderItem>[];
    final settings = state.settings;
    if (settings.remindersActive && !settings.isQuietAt(now)) {
      if (settings.checkInReminder && todayCheckIn == null) {
        reminderItems.add(
          const _ReminderItem(
            icon: Icons.mood_outlined,
            text: 'A check-in is waiting when you have a minute.',
          ),
        );
      }
      if (settings.missionReminder && currentMission != null) {
        reminderItems.add(
          const _ReminderItem(
            icon: Icons.alt_route_rounded,
            text: 'Today’s practice is ready. One is enough.',
          ),
        );
      }
      if (settings.weeklyReviewReminder &&
          intake != null &&
          weekHasReview(week) &&
          state.weeklyReviewForWeek(week) == null) {
        reminderItems.add(
          _ReminderItem(
            icon: Icons.calendar_today_outlined,
            text: 'Week $week review is due when you feel ready.',
          ),
        );
      }
    }

    return AppPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeSlideIn(
            delay: AppMotion.stagger(0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionLabel(formatLongDate(now)),
                      const SizedBox(height: 8),
                      Text(
                        'Hello, $name',
                        style: AppTheme.display(
                          30,
                          height: 1.08,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ProfileAvatar(initial: initial, size: 44, showRing: false),
              ],
            ),
          ),
          const SizedBox(height: 26),
          if (intake != null) ...[
            FadeSlideIn(
              delay: AppMotion.stagger(1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionLabel('Today’s loop'),
                  const SizedBox(height: 7),
                  Text(
                    'Notice what is here. Practise one small thing. '
                    'Let it count.',
                    style: AppTheme.sans(
                      13,
                      color: AppColors.body,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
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
                onStartPractice: currentMission == null
                    ? () {}
                    : () => _openPractice(
                        context,
                        week: week,
                        mission: currentMission,
                        record: todayRecord,
                      ),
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
                        intake: intake,
                        week: week,
                        mission: currentMission,
                        record: todayRecord,
                        records: records,
                      ),
                onUndoMission: () =>
                    AppScope.of(context).removeMissionRecord(todayKey),
                onOpenTrend: () => _openTrend(context),
                onOpenPath: onOpenPath,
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
            const SizedBox(height: 18),
            FadeSlideIn(
              delay: AppMotion.stagger(3),
              child: const SunriseBanner(height: 88),
            ),
            const SizedBox(height: 18),
            FadeSlideIn(
              delay: AppMotion.stagger(4),
              child: _HeroCard(
                intake: intake,
                hasDraft: state.hasIntakeDraft,
                onStartIntake: () => _openIntake(context),
                onOpenMap: () => _openMap(context),
              ),
            ),
          ] else ...[
            FadeSlideIn(
              delay: AppMotion.stagger(1),
              child: _HeroCard(
                intake: intake,
                hasDraft: state.hasIntakeDraft,
                onStartIntake: () => _openIntake(context),
                onOpenMap: () => _openMap(context),
              ),
            ),
            const SizedBox(height: 22),
            FadeSlideIn(
              delay: AppMotion.stagger(2),
              child: const SunriseBanner(),
            ),
          ],
          const SizedBox(height: 18),
          FadeSlideIn(
            delay: AppMotion.stagger(3),
            child: _MindVideoCard(
              onWatch: () => _openMindVideo(context),
              onShare: () => _shareMindVideo(context),
            ),
          ),
          const SizedBox(height: 20),
          if (reminderItems.isNotEmpty) ...[
            FadeSlideIn(
              delay: AppMotion.stagger(4),
              child: _ReminderCard(items: reminderItems.take(2).toList()),
            ),
            const SizedBox(height: 14),
          ],
          FadeSlideIn(
            delay: AppMotion.stagger(4),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 760;
                final path = _PathPreviewCard(
                  onTap: onOpenPath,
                  intake: intake,
                );
                final rhythm = intake == null
                    ? _RhythmCard(intake: intake)
                    : MoodTrendCard(
                        checkIns: recentCheckIns,
                        insight: trendInsight(recentCheckIns),
                        onOpenTrend: () => _openTrend(context),
                      );
                if (!wide) {
                  return Column(
                    children: [
                      path,
                      const SizedBox(height: 16),
                      rhythm,
                      const SizedBox(height: 16),
                      _PrivacyStrip(onOpenYou: onOpenYou),
                    ],
                  );
                }
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: path),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: rhythm),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _PrivacyStrip(onOpenYou: onOpenYou),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(delay: AppMotion.stagger(5), child: const _SupportCard()),
          const SizedBox(height: 24),
          FadeSlideIn(
            delay: AppMotion.stagger(6),
            child: Center(
              child: Text(
                'Ìwòsàn is a wellness companion — not a diagnosis or emergency service.',
                textAlign: TextAlign.center,
                style: AppTheme.sans(10.5, color: AppColors.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MindVideoCard extends StatelessWidget {
  const _MindVideoCard({required this.onWatch, required this.onShare});

  final VoidCallback onWatch;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final actionStyle = TextButton.styleFrom(
      foregroundColor: AppColors.forest,
      minimumSize: const Size(0, 40),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      textStyle: AppTheme.sans(12, weight: FontWeight.w700),
    );

    return SoftCard(
      color: AppColors.goldSoft,
      borderColor: AppColors.gold.withValues(alpha: 0.32),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.forest,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.paper,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cool the mind',
                      style: AppTheme.sans(
                        14,
                        weight: FontWeight.w700,
                        color: AppColors.forest,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'A 2-minute mindful breathing video from Every Mind '
                      'Matters (NHS). Opens in YouTube.',
                      style: AppTheme.sans(
                        11.5,
                        color: AppColors.body,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 2,
            runSpacing: 0,
            children: [
              TextButton.icon(
                onPressed: onWatch,
                style: actionStyle,
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('Watch'),
              ),
              TextButton.icon(
                onPressed: onShare,
                style: actionStyle,
                icon: const Icon(Icons.send_rounded, size: 17),
                label: const Text('Send on WhatsApp'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.intake,
    required this.hasDraft,
    required this.onStartIntake,
    required this.onOpenMap,
  });

  final IntakeRecord? intake;
  final bool hasDraft;
  final VoidCallback onStartIntake;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final hasMap = intake != null;
    if (hasMap) {
      return SoftCard(
        color: AppColors.sageSoft,
        borderColor: AppColors.sageLight.withValues(alpha: 0.9),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: AppColors.forestSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.spa_outlined,
                    size: 16,
                    color: AppColors.forest,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'A little reminder',
                    style: AppTheme.sans(
                      12,
                      weight: FontWeight.w700,
                      color: AppColors.forest,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              'You don’t have to solve everything today. '
              'One small practice is enough.',
              style: AppTheme.sans(12.5, color: AppColors.body, height: 1.5),
            ),
            const SizedBox(height: 2),
            Wrap(
              spacing: 2,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: onOpenMap,
                  icon: const Icon(Icons.map_outlined, size: 15),
                  label: const Text('View my map'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.forest,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => showBreathingSheet(context),
                  icon: const Icon(Icons.play_arrow_rounded, size: 16),
                  label: const Text('Breathe for 60s'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.forest,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return SoftCard(
      color: AppColors.sageSoft,
      borderColor: AppColors.sageLight.withValues(alpha: 0.9),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: AppColors.forestSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.spa_outlined,
                  size: 16,
                  color: AppColors.forest,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Start here',
                  style: AppTheme.sans(
                    12,
                    weight: FontWeight.w700,
                    color: AppColors.forest,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Let’s find your\nstarting point.',
            style: AppTheme.display(
              24,
              height: 1.12,
              letterSpacing: -0.5,
              color: AppColors.forestDeep,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasDraft
                ? 'Your answers are still here. Pick up where you left off, '
                      'without starting over.'
                : 'Five quiet minutes. A few questions about what has been '
                      'heavy and what support fits. No diagnosis, no real name.',
            style: AppTheme.sans(13, color: AppColors.body, height: 1.55),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: onStartIntake,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(hasDraft ? 'Resume my intake' : 'Start my intake'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: AppTheme.sans(12.5, weight: FontWeight.w700),
                ),
              ),
              TextButton.icon(
                onPressed: () => showBreathingSheet(context),
                icon: const Icon(Icons.play_arrow_rounded, size: 16),
                label: const Text('Breathe for 60s'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.forest,
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PathPreviewCard extends StatelessWidget {
  const _PathPreviewCard({required this.onTap, required this.intake});

  final VoidCallback onTap;
  final IntakeRecord? intake;

  @override
  Widget build(BuildContext context) {
    final weeks = intake == null ? null : buildPathWeeks(intake!);
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const SectionLabel('Your four-week path'),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: intake == null
                      ? AppColors.claySoft
                      : AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  intake == null
                      ? 'PREVIEW'
                      : '${intake!.recommendedTrack.shortLabel.toUpperCase()} TRACK',
                  style: AppTheme.sans(
                    8.5,
                    weight: FontWeight.w800,
                    color: intake == null ? AppColors.clay : AppColors.forest,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Notice. Regulate.\nConnect. Sustain.',
            style: AppTheme.display(20, height: 1.08, letterSpacing: -0.5),
          ),
          const SizedBox(height: 7),
          Text(
            intake == null
                ? 'Your intake shapes the order and the missions. The rhythm stays small.'
                : 'Week one is open. Start with noticing '
                      '${intake!.concern.sentenceLabel} in '
                      '${intake!.timeLabel} a day.',
            style: AppTheme.sans(12.5, color: AppColors.body, height: 1.5),
          ),
          const SizedBox(height: 18),
          for (var index = 0; index < 4; index++) ...[
            _WeekRow(
              number: '0${index + 1}',
              title:
                  weeks?[index].theme ??
                  const ['Notice', 'Regulate', 'Connect', 'Sustain'][index],
              detail:
                  weeks?[index].subtitle ??
                  const [
                    'Name what you’re carrying',
                    'Settle your body and thoughts',
                    'Let one safe person in',
                    'Build a plan you can keep',
                  ][index],
              active: intake != null && index == 0,
              isLast: index == 3,
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  intake == null ? 'Preview the full path' : 'Open your path',
                  style: AppTheme.sans(
                    12,
                    weight: FontWeight.w700,
                    color: AppColors.forest,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 15,
                color: AppColors.forest,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({
    required this.number,
    required this.title,
    required this.detail,
    this.active = false,
    this.isLast = false,
  });

  final String number;
  final String title;
  final String detail;
  final bool active;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? AppColors.forest : AppColors.sageSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    number,
                    style: AppTheme.sans(
                      8.5,
                      weight: FontWeight.w800,
                      color: active ? AppColors.paper : AppColors.forest,
                    ),
                  ),
                ),
                if (!isLast)
                  Container(width: 1, height: 18, color: AppColors.line),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.sans(
                    12.5,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  detail,
                  style: AppTheme.sans(10.8, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RhythmCard extends StatelessWidget {
  const _RhythmCard({required this.intake});

  final IntakeRecord? intake;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Daily rhythm'),
          const SizedBox(height: 10),
          Text(
            'Small enough\nto keep.',
            style: AppTheme.display(20, height: 1.08, letterSpacing: -0.5),
          ),
          const SizedBox(height: 16),
          const _RhythmRow(
            icon: Icons.mood_outlined,
            title: 'Check-in',
            detail: '60 seconds',
          ),
          _RhythmRow(
            icon: Icons.spa_outlined,
            title: 'Mission',
            detail: intake?.timeLabel ?? '5–15 minutes',
          ),
          const _RhythmRow(
            icon: Icons.edit_note_rounded,
            title: 'Reflection',
            detail: 'When you want it',
            isLast: true,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  intake == null
                      ? Icons.lock_outline_rounded
                      : Icons.check_circle_outline_rounded,
                  size: 13,
                  color: AppColors.forest,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    intake == null ? 'Your rhythm unlocks after intake.' : 'Week one is open. Daily check-ins and missions are ready.',
                    style: AppTheme.sans(10.5, color: AppColors.forestDeep),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RhythmRow extends StatelessWidget {
  const _RhythmRow({
    required this.icon,
    required this.title,
    required this.detail,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 17, color: AppColors.forest),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              title,
              style: AppTheme.sans(
                12.5,
                weight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          Text(detail, style: AppTheme.sans(10.5, color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _PrivacyStrip extends StatelessWidget {
  const _PrivacyStrip({required this.onOpenYou});

  final VoidCallback onOpenYou;

  @override
  Widget build(BuildContext context) {
    final info = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.shield_outlined, size: 19, color: AppColors.forest),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Private by default',
                style: AppTheme.sans(
                  12.5,
                  weight: FontWeight.w700,
                  color: AppColors.forestDeep,
                ),
              ),
              Text(
                'No real name. Your profile stays on this device in this build.',
                style: AppTheme.sans(
                  10.8,
                  color: AppColors.forestDeep.withValues(alpha: 0.7),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final privacy = TextButton(
      onPressed: onOpenYou,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.forest,
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: const Text('Privacy'),
    );
    final leave = TextButton(
      onPressed: () => quickExit(context),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.clay,
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: const Text('Quick exit'),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;
        return SoftCard(
          color: AppColors.sageSoft,
          borderColor: AppColors.sage.withValues(alpha: 0.18),
          padding: EdgeInsets.fromLTRB(18, 14, 12, compact ? 8 : 14),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    info,
                    const SizedBox(height: 2),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 2,
                        children: [privacy, leave],
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: info),
                    privacy,
                    leave,
                  ],
                ),
        );
      },
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard();

  @override
  Widget build(BuildContext context) {
    final icon = Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(13),
      ),
      child: const Icon(
        Icons.favorite_border_rounded,
        size: 20,
        color: AppColors.clay,
      ),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'If today feels heavy',
          style: AppTheme.sans(
            14,
            weight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Free, confidential support is one tap away. You don’t have '
          'to explain everything to reach a human.',
          style: AppTheme.sans(12, color: AppColors.body, height: 1.45),
        ),
      ],
    );
    final action = TextButton(
      onPressed: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
      },
      style: TextButton.styleFrom(
        foregroundColor: AppColors.clay,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: const Text('Support now'),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;
        return SoftCard(
          color: AppColors.claySoft,
          borderColor: AppColors.clay.withValues(alpha: 0.18),
          padding: const EdgeInsets.all(20),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        icon,
                        const SizedBox(width: 14),
                        Expanded(child: text),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Align(alignment: Alignment.centerRight, child: action),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    icon,
                    const SizedBox(width: 14),
                    Expanded(child: text),
                    const SizedBox(width: 10),
                    action,
                  ],
                ),
        );
      },
    );
  }
}

class _ReminderItem {
  const _ReminderItem({required this.icon, required this.text});

  final IconData icon;
  final String text;
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.items});

  final List<_ReminderItem> items;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: AppColors.paper,
      borderColor: AppColors.line,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  size: 16,
                  color: AppColors.forest,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(child: SectionLabel('A gentle reminder')),
            ],
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < items.length; index++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(items[index].icon, size: 15, color: AppColors.forest),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    items[index].text,
                    style: AppTheme.sans(
                      12,
                      color: AppColors.body,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
            if (index != items.length - 1) const SizedBox(height: 5),
          ],
        ],
      ),
    );
  }
}

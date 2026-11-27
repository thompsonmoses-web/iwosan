import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/daily_loop.dart';
import '../../models/intake.dart';
import '../../models/mission_library.dart';
import '../../models/wellness_map.dart';
import '../../state/app_scope.dart';
import '../../widgets/breathing_sheet.dart';
import '../../widgets/daily_loop_cards.dart';
import '../../widgets/motion.dart';
import '../../widgets/page.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/quick_exit.dart';
import '../../widgets/soft_card.dart';
import '../crisis/crisis_screen.dart';
import '../daily/check_in_screen.dart';
import '../daily/trend_sheet.dart';
import '../intake/intake_flow.dart';
import '../intake/wellness_map_screen.dart';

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
    await Navigator.of(context)
        .push(MaterialPageRoute<bool>(builder: (_) => const CheckInScreen()));
  }

  void _openTrend(BuildContext context) {
    showMoodTrendSheet(context, AppScope.of(context).checkIns);
  }

  void _openSupport(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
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
                      const GoldRule(),
                      const SizedBox(height: 10),
                      SectionLabel(formatLongDate(now)),
                      const SizedBox(height: 8),
                      Text(
                        '${timeGreeting(now)},',
                        style: AppTheme.sans(
                          14,
                          weight: FontWeight.w600,
                          color: AppColors.body,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        name,
                        style: AppTheme.display(
                          34,
                          height: 1.05,
                          letterSpacing: -0.9,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ProfileAvatar(initial: initial, size: 48, showRing: true),
              ],
            ),
          ),
          const SizedBox(height: 26),
          FadeSlideIn(
            delay: AppMotion.stagger(1),
            child: _HeroCard(
              name: name,
              intake: intake,
              onStartIntake: () => _openIntake(context),
              onOpenMap: () => _openMap(context),
            ),
          ),
          const SizedBox(height: 22),
          if (intake != null) ...[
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
            const SizedBox(height: 22),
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

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.name,
    required this.intake,
    required this.onStartIntake,
    required this.onOpenMap,
  });

  final String name;
  final IntakeRecord? intake;
  final VoidCallback onStartIntake;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final hasMap = intake != null;
    final band = intake?.riskBand;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.forest,
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.15)),
        ),
        child: Stack(
          children: [
            const Positioned(
              top: -92,
              right: -76,
              child: IgnorePointer(
                child: SizedBox(
                  width: 250,
                  height: 250,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0x33D6A54A), Color(0x00D6A54A)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: -150,
              bottom: -190,
              child: IgnorePointer(
                child: SizedBox(
                  width: 420,
                  height: 420,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.sage.withValues(alpha: 0.10),
                          AppColors.sage.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: -56,
              bottom: -86,
              child: IgnorePointer(
                child: SizedBox(
                  width: 290,
                  height: 290,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: AppMotion.of(context, AppMotion.slow),
                    curve: AppMotion.ease,
                    builder: (context, progress, child) {
                      return CustomPaint(painter: _HeroRingPainter(progress));
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 28, 26, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: (constraints.maxWidth - 26).clamp(
                              0,
                              double.infinity,
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.paper.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(
                                color: AppColors.paper.withValues(alpha: 0.10),
                              ),
                            ),
                            child: Text(
                              hasMap ? 'YOUR WELLNESS MAP' : 'START HERE',
                              style: AppTheme.sans(
                                9.5,
                                weight: FontWeight.w800,
                                color: AppColors.sageLight,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            hasMap ? _bandIcon(band!) : Icons.explore_outlined,
                            size: 18,
                            color: AppColors.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    hasMap
                        ? 'Your map is ready,\n$name.'
                        : 'Let’s find your\nstarting point.',
                    style: AppTheme.display(
                      MediaQuery.sizeOf(context).width >= 700 ? 44 : 40,
                      color: AppColors.paper,
                      height: 1.02,
                      letterSpacing: -1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 470),
                    child: Text(
                      hasMap
                          ? 'Your answers point to ${band!.weather.toLowerCase()}. '
                                'Week one is shaped around '
                                '${intake!.concern.sentenceLabel} and the '
                                '${intake!.timeLabel} a day you can give.'
                          : 'Five quiet minutes. A few questions about what has '
                                'been heavy and what support fits. No diagnosis, '
                                'no real name, no performance.',
                      style: AppTheme.sans(
                        14,
                        color: AppColors.paper.withValues(alpha: 0.76),
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: hasMap ? onOpenMap : onStartIntake,
                        icon: Icon(
                          hasMap
                              ? Icons.map_outlined
                              : Icons.arrow_forward_rounded,
                          size: 19,
                        ),
                        label: Text(
                          hasMap ? 'Open my Wellness Map' : 'Start my intake',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.paper,
                          foregroundColor: AppColors.forest,
                          minimumSize: const Size(0, 50),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          textStyle: AppTheme.sans(14, weight: FontWeight.w700),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => showBreathingSheet(context),
                        icon: const Icon(Icons.play_arrow_rounded, size: 17),
                        label: const Text('Breathe for 60s'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.paper,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          textStyle: AppTheme.sans(
                            12.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        hasMap
                            ? Icons.lock_outline_rounded
                            : Icons.offline_bolt_outlined,
                        size: 13,
                        color: AppColors.paper.withValues(alpha: 0.45),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          hasMap
                              ? 'Built ${formatDate(intake!.completedAt)}  ·  '
                                    'Stored on this device'
                              : '5 minutes  ·  Private by default  ·  Works offline',
                          style: AppTheme.sans(
                            10.5,
                            color: AppColors.paper.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _bandIcon(RiskBand band) => switch (band) {
  RiskBand.green => Icons.wb_sunny_outlined,
  RiskBand.amber => Icons.cloud_outlined,
  RiskBand.red => Icons.thunderstorm_outlined,
};

class _PathPreviewCard extends StatelessWidget {
  const _PathPreviewCard({required this.onTap, required this.intake});

  final VoidCallback onTap;
  final IntakeRecord? intake;

  @override
  Widget build(BuildContext context) {
    final weeks = intake == null ? null : buildPathWeeks(intake!);
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.all(22),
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
            style: AppTheme.display(26, height: 1.08, letterSpacing: -0.5),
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
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Daily rhythm'),
          const SizedBox(height: 10),
          Text(
            'Small enough\nto keep.',
            style: AppTheme.display(26, height: 1.08, letterSpacing: -0.5),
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

class _HeroRingPainter extends CustomPainter {
  const _HeroRingPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.85, size.height * 0.85);
    for (var index = 0; index < 4; index++) {
      final delay = index * 0.11;
      final ring = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      canvas.drawCircle(
        center,
        44.0 + index * 38,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = AppColors.paper.withValues(
            alpha: (0.12 - index * 0.016) * ring,
          ),
      );
    }

    final arc = ((progress - 0.18) / 0.82).clamp(0.0, 1.0);
    if (arc > 0) {
      final radius = 44.0 + 3 * 38;
      final arcStart = math.pi * 1.03;
      final arcSweep = math.pi * 0.36 * arc;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        arcStart,
        arcSweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = AppColors.gold.withValues(alpha: 0.55 * arc),
      );
      final endAngle = arcStart + arcSweep;
      canvas.drawCircle(
        Offset(
          center.dx + radius * math.cos(endAngle),
          center.dy + radius * math.sin(endAngle),
        ),
        2.8 * arc,
        Paint()..color = AppColors.gold.withValues(alpha: 0.9 * arc),
      );
    }

    final dot = ((progress - 0.16) / 0.84).clamp(0.0, 1.0);
    canvas.drawCircle(
      Offset(size.width * 0.35, size.height * 0.22),
      4 * dot,
      Paint()..color = AppColors.gold.withValues(alpha: 0.85 * dot),
    );
  }

  @override
  bool shouldRepaint(covariant _HeroRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

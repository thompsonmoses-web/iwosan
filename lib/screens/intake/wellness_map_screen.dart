import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/intake.dart';
import '../../models/wellness_map.dart';
import '../../state/app_scope.dart';
import '../../widgets/brand.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/warm_background.dart';
import '../crisis/crisis_screen.dart';
import 'intake_flow.dart';
import 'post_intake_video_screen.dart';
import 'track_choice_screen.dart';

class WellnessMapScreen extends StatelessWidget {
  const WellnessMapScreen({super.key, this.justCompleted = false});

  final bool justCompleted;

  void _openSupport(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
  }

  Future<void> _changeTrack(BuildContext context) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const TrackChoiceScreen(justCompleted: false),
      ),
    );
  }

  Future<void> _editGoals(BuildContext context) async {
    final state = AppScope.of(context);
    final intake = state.intake;
    if (intake == null) return;
    final controller = TextEditingController();
    final selected = <String>{...intake.goals};
    final result = await showDialog<Set<String>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            void addCustom() {
              final value = controller.text.trim();
              if (value.isEmpty) return;
              if (selected.length >= 3) return;
              setDialogState(() {
                selected.add(value);
                controller.clear();
              });
            }

            return AlertDialog(
              title: const Text('Edit your aims'),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Choose up to three. These are yours; change them '
                        'whenever the season changes.',
                        style: AppTheme.sans(
                          12.5,
                          color: AppColors.body,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          for (final goal in {
                            ...intakeGoalOptions,
                            ...selected,
                          })
                            FilterChip(
                              label: Text(goal),
                              selected: selected.contains(goal),
                              onSelected: (value) {
                                if (value && selected.length >= 3) return;
                                setDialogState(() {
                                  if (value) {
                                    selected.add(goal);
                                  } else {
                                    selected.remove(goal);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: controller,
                        textInputAction: TextInputAction.done,
                        maxLength: 48,
                        onSubmitted: (_) => addCustom(),
                        decoration: InputDecoration(
                          hintText: 'Add your own aim',
                          counterText: '',
                          suffixIcon: IconButton(
                            onPressed: addCustom,
                            tooltip: 'Add aim',
                            icon: const Icon(Icons.add_rounded, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${selected.length} of 3 chosen',
                        style: AppTheme.sans(10.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(selected),
                  child: const Text('Save aims'),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
    if (result == null || !context.mounted) return;
    await state.updateIntakeGoals(result.toList());
  }

  Future<void> _retake(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Retake your intake?'),
        content: const Text(
          'Your current map will be replaced when you build a new one. Your '
          'old answers are not kept anywhere else in this demo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep my map'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.clay),
            child: const Text('Retake'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const IntakeFlow()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final intake = state.intake;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: WarmBackground(
        child: SafeArea(
          child: intake == null
              ? _EmptyMap(
                  onStart: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const IntakeFlow(),
                      ),
                    );
                  },
                )
              : _MapBody(
                  map: WellnessMap.fromIntake(intake),
                  justCompleted: justCompleted,
                  onSupport: () => _openSupport(context),
                  onRetake: () => _retake(context),
                  onEditGoals: () => _editGoals(context),
                  onChangeTrack: () => _changeTrack(context),
                  onClose: () => Navigator.of(context).pop(),
                ),
        ),
      ),
    );
  }
}

class _MapBody extends StatelessWidget {
  const _MapBody({
    required this.map,
    required this.justCompleted,
    required this.onSupport,
    required this.onRetake,
    required this.onEditGoals,
    required this.onChangeTrack,
    required this.onClose,
  });

  final WellnessMap map;
  final bool justCompleted;
  final VoidCallback onSupport;
  final VoidCallback onRetake;
  final VoidCallback onEditGoals;
  final VoidCallback onChangeTrack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final intake = map.intake;
    final band = map.band;
    return AppPage(
      maxWidth: 980,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandLockup(markSize: 32, wordmarkSize: 19),
              const Spacer(),
              TextButton.icon(
                onPressed: onClose,
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: const Text('Back'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (justCompleted) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.sageSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.sage.withValues(alpha: 0.22),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 17,
                    color: AppColors.forest,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Your map is ready. It is a starting point, not a label — '
                      'and you can change it any time.',
                      style: AppTheme.sans(
                        12,
                        color: AppColors.forestDeep,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          _MapHero(map: map, onSupport: onSupport),
          const SizedBox(height: 16),
          _BandNote(band: band, onSupport: onSupport),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 720;
              final drivers = _ListCard(
                eyebrow: 'What is heavy',
                title: 'The weather you named',
                icon: Icons.cloud_outlined,
                items: map.drivers,
                accent: AppColors.clay,
                background: AppColors.claySoft,
              );
              final strengths = _ListCard(
                eyebrow: 'What is holding you',
                title: 'The ground beneath it',
                icon: Icons.spa_outlined,
                items: map.strengths,
                accent: AppColors.forest,
                background: AppColors.sageSoft,
              );
              if (!wide) {
                return Column(
                  children: [drivers, const SizedBox(height: 12), strengths],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: drivers),
                  const SizedBox(width: 12),
                  Expanded(child: strengths),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          _GoalsCard(goals: map.goals, onEdit: onEditGoals),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 720;
              final rhythm = _RhythmCard(intake: intake);
              final week = _FirstWeekCard(missions: map.firstWeekMissions);
              if (!wide) {
                return Column(
                  children: [rhythm, const SizedBox(height: 12), week],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: rhythm),
                  const SizedBox(width: 12),
                  Expanded(flex: 5, child: week),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          const SafetyNote(
            text:
                'This map is not a diagnosis, a score or a prediction. It is a '
                'snapshot of what you shared today. Your check-in answers stay '
                'private on this device and never appear as a clinical result '
                'here.',
            icon: Icons.info_outline_rounded,
          ),
          const SizedBox(height: 20),
          if (justCompleted) ...[
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const TrackChoiceScreen(justCompleted: true),
                  ),
                );
              },
              icon: const Icon(Icons.alt_route_rounded, size: 18),
              label: const Text('Create my four-week path'),
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PostIntakeVideoScreen(),
                    ),
                  );
                },
                child: const Text('Continue with the recommended track'),
              ),
            ),
          ] else
            FilledButton.icon(
              onPressed: onClose,
              icon: const Icon(Icons.home_outlined, size: 18),
              label: const Text('Return home'),
            ),
          const SizedBox(height: 8),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                TextButton(
                  onPressed: onChangeTrack,
                  child: const Text('Change track'),
                ),
                Text('·', style: AppTheme.sans(13, color: AppColors.muted)),
                TextButton(
                  onPressed: onRetake,
                  child: const Text('Retake intake'),
                ),
                Text('·', style: AppTheme.sans(13, color: AppColors.muted)),
                TextButton(
                  onPressed: onSupport,
                  style: TextButton.styleFrom(foregroundColor: AppColors.clay),
                  child: const Text('Crisis resources'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Completed ${formatDate(intake.completedAt)} · '
              'Stored only on this device in this demo.',
              textAlign: TextAlign.center,
              style: AppTheme.sans(10.5, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapHero extends StatelessWidget {
  const _MapHero({required this.map, required this.onSupport});

  final WellnessMap map;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    final intake = map.intake;
    final band = map.band;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: const BoxDecoration(gradient: AppGradients.forest),
        child: Stack(
          children: [
            Positioned(
              right: -80,
              bottom: -120,
              child: IgnorePointer(
                child: SizedBox(
                  width: 360,
                  height: 360,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: AppMotion.of(context, AppMotion.slow),
                    curve: AppMotion.ease,
                    builder: (context, progress, child) {
                      return CustomPaint(painter: _MapHeroPainter(progress));
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _bandIcon(band),
                        size: 17,
                        color: AppColors.sageLight,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'YOUR WELLNESS MAP · ${formatDate(intake.completedAt).toUpperCase()}',
                          style: AppTheme.sans(
                            9.2,
                            weight: FontWeight.w800,
                            color: AppColors.sageLight,
                            letterSpacing: 1.3,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 17),
                  Text(
                    map.headline,
                    style: AppTheme.display(
                      34,
                      color: AppColors.paper,
                      height: 1.04,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 13),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: Text(
                      map.summary,
                      style: AppTheme.sans(
                        13.5,
                        color: AppColors.paper.withValues(alpha: 0.76),
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      _HeroTag(
                        icon: Icons.wb_cloudy_outlined,
                        label: band.label,
                      ),
                      _HeroTag(
                        icon: Icons.alt_route_rounded,
                        label: '${intake.track.shortLabel} track',
                      ),
                      _HeroTag(
                        icon: Icons.schedule_rounded,
                        label: intake.timeLabel,
                      ),
                    ],
                  ),
                  if (band != RiskBand.green) ...[
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: onSupport,
                      icon: const Icon(Icons.favorite_border_rounded, size: 17),
                      label: Text(
                        band == RiskBand.red
                            ? 'Talk to someone now'
                            : 'Open support options',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: band == RiskBand.red
                            ? AppColors.paper
                            : AppColors.paper.withValues(alpha: 0.12),
                        foregroundColor: band == RiskBand.red
                            ? AppColors.danger
                            : AppColors.paper,
                        minimumSize: const Size(0, 46),
                        side: band == RiskBand.red
                            ? null
                            : BorderSide(
                                color: AppColors.paper.withValues(alpha: 0.25),
                              ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BandNote extends StatelessWidget {
  const _BandNote({required this.band, required this.onSupport});

  final RiskBand band;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    final danger = band == RiskBand.red;
    final amber = band == RiskBand.amber;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: BoxDecoration(
        color: danger
            ? AppColors.dangerSoft
            : amber
            ? AppColors.amberSoft
            : AppColors.sageSoft,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: danger
              ? AppColors.danger.withValues(alpha: 0.22)
              : amber
              ? AppColors.amber.withValues(alpha: 0.20)
              : AppColors.sage.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            danger
                ? Icons.favorite_border_rounded
                : amber
                ? Icons.people_outline_rounded
                : Icons.wb_sunny_outlined,
            size: 19,
            color: danger
                ? AppColors.danger
                : amber
                ? AppColors.amber
                : AppColors.forest,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  danger
                      ? 'Please do not carry this alone tonight.'
                      : amber
                      ? 'Support is allowed before things get worse.'
                      : 'Keep the first steps small.',
                  style: AppTheme.sans(
                    12.5,
                    weight: FontWeight.w700,
                    color: danger
                        ? AppColors.danger
                        : amber
                        ? AppColors.ink
                        : AppColors.forestDeep,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  band == RiskBand.red
                      ? 'Your answers suggest you may need support beyond '
                            'this app. Call 112 if you are in immediate '
                            'danger, or open a free helpline now.'
                      : band == RiskBand.amber
                      ? 'You do not need a crisis to talk to a real person. '
                            'The support screen is free and confidential.'
                      : 'We will look again at the end of the week. If the '
                            'weather changes, the map can change with it.',
                  style: AppTheme.sans(
                    11.5,
                    color: danger ? AppColors.danger : AppColors.body,
                    height: 1.5,
                  ),
                ),
                if (band != RiskBand.green) ...[
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: onSupport,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 34),
                      foregroundColor: danger
                          ? AppColors.danger
                          : AppColors.clay,
                    ),
                    icon: const Icon(Icons.phone_in_talk_rounded, size: 14),
                    label: const Text('See free support lines'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({
    required this.eyebrow,
    required this.title,
    required this.icon,
    required this.items,
    required this.accent,
    required this.background,
  });

  final String eyebrow;
  final String title;
  final IconData icon;
  final List<String> items;
  final Color accent;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: SectionLabel(eyebrow)),
              const SizedBox(width: 8),
              Icon(icon, size: 17, color: accent),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            title,
            style: AppTheme.display(23, height: 1.1, letterSpacing: -0.3),
          ),
          const SizedBox(height: 14),
          for (var index = 0; index < items.length; index++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: BoxDecoration(
                    color: background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.circle, size: 6, color: accent),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    items[index],
                    style: AppTheme.sans(
                      12,
                      color: AppColors.body,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
            if (index != items.length - 1) const SizedBox(height: 9),
          ],
        ],
      ),
    );
  }
}

class _GoalsCard extends StatelessWidget {
  const _GoalsCard({required this.goals, required this.onEdit});

  final List<String> goals;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: AppColors.sageSoft,
      borderColor: AppColors.sage.withValues(alpha: 0.18),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SectionLabel('Your aims')),
              TextButton.icon(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                icon: const Icon(Icons.edit_outlined, size: 14),
                label: const Text('Edit'),
              ),
              const Icon(
                Icons.flag_outlined,
                size: 17,
                color: AppColors.forest,
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            'What you want to feel different',
            style: AppTheme.display(23, height: 1.1, letterSpacing: -0.3),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final goal in goals)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: AppColors.sage.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Text(
                    goal,
                    style: AppTheme.sans(
                      11.5,
                      weight: FontWeight.w600,
                      color: AppColors.forestDeep,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RhythmCard extends StatelessWidget {
  const _RhythmCard({required this.intake});

  final IntakeRecord intake;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SectionLabel('Your starting rhythm')),
              const SizedBox(width: 8),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  _trackIcon(intake.track),
                  size: 15,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            intake.track.label,
            style: AppTheme.display(24, height: 1.1, letterSpacing: -0.4),
          ),
          const SizedBox(height: 4),
          Text(
            intake.track.description,
            style: AppTheme.sans(11.5, color: AppColors.body, height: 1.5),
          ),
          const SizedBox(height: 14),
          _MetaRow(icon: Icons.schedule_rounded, text: intake.timeLabel),
          _MetaRow(icon: Icons.translate_rounded, text: intake.language.label),
          _MetaRow(
            icon: Icons.self_improvement_rounded,
            text: intake.faithLens.label,
          ),
          _MetaRow(
            icon: Icons.people_outline_rounded,
            text: intake.supportPreference.label,
            last: true,
          ),
        ],
      ),
    );
  }
}

class _FirstWeekCard extends StatelessWidget {
  const _FirstWeekCard({required this.missions});

  final List<String> missions;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SectionLabel('Week one'),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'OPEN',
                  style: AppTheme.sans(
                    8.5,
                    weight: FontWeight.w800,
                    color: AppColors.forest,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            'Notice, gently.',
            style: AppTheme.display(24, height: 1.1, letterSpacing: -0.4),
          ),
          const SizedBox(height: 4),
          Text(
            'Three small practices. None of them is a test.',
            style: AppTheme.sans(11.5, color: AppColors.body),
          ),
          const SizedBox(height: 12),
          for (var index = 0; index < missions.length; index++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: index == 0 ? AppColors.forest : AppColors.sageSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: AppTheme.sans(
                      9.5,
                      weight: FontWeight.w800,
                      color: index == 0 ? AppColors.paper : AppColors.forest,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    missions[index],
                    style: AppTheme.sans(
                      11.8,
                      color: AppColors.body,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
            if (index != missions.length - 1) const SizedBox(height: 9),
          ],
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.text, this.last = false});

  final IconData icon;
  final String text;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 9),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTheme.sans(11.5, color: AppColors.body),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  const _HeroTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.paper.withValues(alpha: 0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.sageLight),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTheme.sans(10, color: AppColors.paper, height: 1.2),
          ),
        ],
      ),
    );
  }
}

class _EmptyMap extends StatelessWidget {
  const _EmptyMap({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandLockup(markSize: 32, wordmarkSize: 19),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back'),
              ),
            ],
          ),
          const SizedBox(height: 55),
          Text(
            'Your map starts\nwith a few questions.',
            style: AppTheme.display(40, height: 1.04, letterSpacing: -1.1),
          ),
          const SizedBox(height: 14),
          Text(
            'Nothing has been built yet. The intake takes about five minutes '
            'and ends in a plain-language map of what is heavy, what is '
            'holding you, and where to begin.',
            style: AppTheme.sans(14, color: AppColors.body, height: 1.6),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: const Text('Start my intake'),
          ),
        ],
      ),
    );
  }
}

class _MapHeroPainter extends CustomPainter {
  const _MapHeroPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.84, size.height * 0.78);
    for (var index = 0; index < 5; index++) {
      final delay = index * 0.09;
      final ring = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      canvas.drawCircle(
        center,
        50.0 + index * 38,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = AppColors.paper.withValues(
            alpha: (0.10 - index * 0.014) * ring,
          ),
      );
    }
    final arcProgress = ((progress - 0.12) / 0.88).clamp(0.0, 1.0);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AppColors.gold.withValues(alpha: 0.32 * arcProgress);
    canvas.drawArc(
      Rect.fromCircle(
        center: center,
        radius: math.min(size.width, size.height) * 0.26,
      ),
      math.pi * 1.18,
      math.pi * 0.6 * arcProgress,
      false,
      arc,
    );
    final dotProgress = ((progress - 0.16) / 0.84).clamp(0.0, 1.0);
    canvas.drawCircle(
      Offset(size.width * 0.9, size.height * 0.2),
      4 * dotProgress,
      Paint()..color = AppColors.gold.withValues(alpha: dotProgress),
    );
  }

  @override
  bool shouldRepaint(covariant _MapHeroPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

IconData _bandIcon(RiskBand band) => switch (band) {
  RiskBand.green => Icons.wb_sunny_outlined,
  RiskBand.amber => Icons.cloud_outlined,
  RiskBand.red => Icons.thunderstorm_outlined,
};

IconData _trackIcon(Track track) => switch (track) {
  Track.student => Icons.school_outlined,
  Track.professional => Icons.work_outline_rounded,
  Track.parent => Icons.family_restroom_rounded,
};

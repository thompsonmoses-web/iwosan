import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/daily_loop.dart';
import '../../models/intake.dart';
import '../../models/mission_library.dart';
import '../../models/screening_questions.dart';
import '../../state/app_scope.dart';
import '../../widgets/brand.dart';
import '../../widgets/daily_loop_cards.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/step_progress.dart';
import '../../widgets/warm_background.dart';
import '../crisis/crisis_screen.dart';
import '../intake/intake_widgets.dart';

/// A weekly re-check that feeds the path. It uses the same standard questions
/// as intake, but the UI stays in plain language and never shows a diagnosis.
class WeeklyReviewFlow extends StatefulWidget {
  const WeeklyReviewFlow({super.key, required this.week});

  final int week;

  @override
  State<WeeklyReviewFlow> createState() => _WeeklyReviewFlowState();
}

class _WeeklyReviewFlowState extends State<WeeklyReviewFlow> {
  static const _totalSteps = 5;

  int _step = 0;
  final List<int?> _phq9 = List<int?>.filled(9, null);
  final List<int?> _gad7 = List<int?>.filled(7, null);
  SafetyCheck? _safety;
  bool _crisisOpened = false;
  bool _crisisShownForRisk = false;
  bool _busy = false;

  final ScrollController _scrollController = ScrollController();

  void _setStep(int step) {
    setState(() => _step = step);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  Future<void> _openCrisis({bool forRisk = false}) async {
    if (forRisk) _crisisShownForRisk = true;
    setState(() {});
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
    if (!mounted) return;
    setState(() => _crisisOpened = true);
  }

  void _selectSafety(SafetyCheck value) {
    setState(() => _safety = value);
    if (value == SafetyCheck.urgent) {
      _openCrisis(forRisk: true);
    }
  }

  Future<void> _continue() async {
    final item9 = _phq9[8] ?? 0;
    if ((_step == 1 || _step == 2) && item9 >= 2 && !_crisisShownForRisk) {
      await _openCrisis(forRisk: true);
      if (!mounted) return;
    }
    if (_step == 3) {
      if (_safety == null || _safety == SafetyCheck.urgent) return;
      _setStep(4);
      return;
    }
    if (_step == _totalSteps - 1) {
      await _finish();
      return;
    }
    _setStep(_step + 1);
  }

  WeeklyReview _buildReview() {
    final phq9 = _phq9.map((value) => value ?? 0).toList();
    final gad7 = _gad7.map((value) => value ?? 0).toList();
    final safety = _safety ?? SafetyCheck.safe;
    final state = AppScope.of(context);
    return WeeklyReview(
      week: widget.week,
      completedAt: DateTime.now(),
      phq9: phq9,
      gad7: gad7,
      safetyCheck: safety,
      riskBand: computeRiskBand(phq9, safety),
      checkInCount: checkInsInLastDays(state.checkIns, 7).length,
      missionsDone: doneMissionsInWeek(
        state.missionRecords.values,
        widget.week,
      ),
    );
  }

  Future<void> _finish() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await AppScope.of(context).saveWeeklyReview(_buildReview());
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your review: $error')),
      );
    }
  }

  Future<void> _confirmExit() async {
    if (_busy) return;
    if (_step == 0) {
      Navigator.of(context).pop();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave this review?'),
        content: const Text(
          'Nothing is saved until the final step. You can come back another '
          'time without losing your path.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep going'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.clay),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Widget _stepContent() {
    return switch (_step) {
      0 => _ReviewIntroStep(
        week: widget.week,
        onBegin: () => _setStep(1),
        onBack: () => Navigator.of(context).pop(),
      ),
      1 => _ReviewScaleStep(
        eyebrow: 'Week ${widget.week} · The last seven days',
        title: 'The same\nquestions.',
        subtitle:
            'Over the last seven days, how often have you been bothered by '
            'the following? These are standard wellbeing questions, not a '
            'diagnosis.',
        questions: phq9Questions,
        answers: _phq9,
        onAnswer: (index, value) => setState(() => _phq9[index] = value),
        onContinue: _continue,
        onBack: () => _setStep(0),
        onOpenSupport: _openCrisis,
        showSelfHarmNote: true,
        continueLabel: 'Continue to worry questions',
      ),
      2 => _ReviewScaleStep(
        eyebrow: 'Week ${widget.week} · Worry and tension',
        title: 'When the mind\nwill not settle.',
        subtitle:
            'Over the last seven days, how often have you been bothered by '
            'the following? Answer for how it has actually been.',
        questions: gad7Questions,
        answers: _gad7,
        onAnswer: (index, value) => setState(() => _gad7[index] = value),
        onContinue: _continue,
        onBack: () => _setStep(1),
        onOpenSupport: _openCrisis,
        showSelfHarmNote: false,
        continueLabel: 'Continue to safety check',
      ),
      3 => _ReviewSafetyStep(
        safety: _safety,
        crisisOpened: _crisisOpened,
        onSelect: _selectSafety,
        onContinue: _continue,
        onBack: () => _setStep(2),
        onOpenSupport: _openCrisis,
      ),
      4 => _ReviewSummaryStep(
        review: _buildReview(),
        onSave: _finish,
        onOpenSupport: _openCrisis,
        busy: _busy,
      ),
      _ => const SizedBox.shrink(),
    };
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 980;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: WarmBackground(
          child: SafeArea(
            child: Column(
              children: [
                _ReviewTopBar(
                  wide: wide,
                  step: _step,
                  total: _totalSteps,
                  week: widget.week,
                  onBack: _step > 0 && !_busy
                      ? () => _setStep(_step - 1)
                      : null,
                  onClose: _confirmExit,
                ),
                if (!wide)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: StepProgress(step: _step, total: _totalSteps),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Step ${_step + 1} of $_totalSteps',
                          style: AppTheme.sans(
                            10.5,
                            weight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(
                      wide ? 56 : 20,
                      wide ? 34 : 24,
                      wide ? 56 : 20,
                      24,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: AnimatedSwitcher(
                          duration: AppMotion.of(context, AppMotion.standard),
                          switchInCurve: AppMotion.ease,
                          switchOutCurve: Curves.easeInCubic,
                          child: KeyedSubtree(
                            key: ValueKey(_step),
                            child: _stepContent(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 56 : 20,
                    0,
                    wide ? 56 : 20,
                    14,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 12,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Saved on this device only  ·  Not a diagnosis or emergency service',
                          textAlign: TextAlign.center,
                          style: AppTheme.sans(10, color: AppColors.muted),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewTopBar extends StatelessWidget {
  const _ReviewTopBar({
    required this.wide,
    required this.step,
    required this.total,
    required this.week,
    required this.onBack,
    required this.onClose,
  });

  final bool wide;
  final int step;
  final int total;
  final int week;
  final VoidCallback? onBack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(wide ? 32 : 16, 12, wide ? 32 : 10, 12),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            IconButton(
              onPressed: onBack,
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
            ),
            const SizedBox(width: 2),
          ],
          const BrandLockup(markSize: 32, wordmarkSize: 19),
          if (wide) ...[
            const SizedBox(width: 22),
            Container(width: 1, height: 24, color: AppColors.line),
            const SizedBox(width: 22),
            Text(
              'WEEK $week REVIEW',
              style: AppTheme.sans(
                9.5,
                weight: FontWeight.w800,
                color: AppColors.muted,
                letterSpacing: 1.4,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: 200,
              child: StepProgress(step: step, total: total),
            ),
            const SizedBox(width: 12),
            Text(
              'Step ${step + 1} of $total',
              style: AppTheme.sans(
                10.5,
                weight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
          ] else
            const Spacer(),
          IconButton(
            onPressed: onClose,
            tooltip: 'Close review',
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

class _ReviewIntroStep extends StatelessWidget {
  const _ReviewIntroStep({
    required this.week,
    required this.onBegin,
    required this.onBack,
  });

  final int week;
  final VoidCallback onBegin;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final entries = checkInsInLastDays(state.checkIns, 7);
    final done = doneMissionsInWeek(state.missionRecords.values, week);
    final average = averageMood(entries);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel('Week $week · A look back'),
        const SizedBox(height: 10),
        Text(
          'Notice what\nhas changed.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 10),
        Text(
          'A short review with yourself. The same wellbeing questions help you '
          'see the shape of the week; they are not a test and not a diagnosis.',
          style: AppTheme.sans(13.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        SoftCard(
          color: AppColors.sageSoft,
          borderColor: AppColors.sage.withValues(alpha: 0.22),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Your week so far'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ReviewStat(value: '${entries.length}', label: 'check-ins'),
                  _ReviewStat(value: '$done', label: 'practices done'),
                  if (average != null)
                    _ReviewStat(
                      value: average.toStringAsFixed(1),
                      label: 'average mood',
                    ),
                ],
              ),
              const SizedBox(height: 16),
              MoodBars(checkIns: entries, days: 7),
              const SizedBox(height: 12),
              Text(
                trendInsight(entries),
                style: AppTheme.sans(11.8, color: AppColors.body, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SafetyNote(
          text:
              'You can leave without saving. The review is yours, and no score '
              'is ever shown as a verdict here.',
          icon: Icons.lock_outline_rounded,
          compact: true,
        ),
        const SizedBox(height: 20),
        IntakeStepActions(
          label: 'Begin the review',
          onPressed: onBegin,
          onBack: onBack,
          icon: Icons.arrow_forward_rounded,
        ),
      ],
    );
  }
}

class _ReviewStat extends StatelessWidget {
  const _ReviewStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(11),
      ),
      child: RichText(
        text: TextSpan(
          style: AppTheme.sans(10, color: AppColors.body),
          children: [
            TextSpan(
              text: value,
              style: AppTheme.sans(
                16,
                weight: FontWeight.w800,
                color: AppColors.forestDeep,
              ),
            ),
            TextSpan(text: '  $label'),
          ],
        ),
      ),
    );
  }
}

class _ReviewScaleStep extends StatelessWidget {
  const _ReviewScaleStep({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.questions,
    required this.answers,
    required this.onAnswer,
    required this.onContinue,
    required this.onBack,
    required this.onOpenSupport,
    required this.showSelfHarmNote,
    required this.continueLabel,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final List<String> questions;
  final List<int?> answers;
  final void Function(int index, int value) onAnswer;
  final VoidCallback onContinue;
  final VoidCallback onBack;
  final VoidCallback onOpenSupport;
  final bool showSelfHarmNote;
  final String continueLabel;

  @override
  Widget build(BuildContext context) {
    final answered = answers.where((value) => value != null).length;
    final ready = answered == questions.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(eyebrow),
        const SizedBox(height: 10),
        Text(
          title,
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: AppTheme.sans(13.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 14),
        IntakeNote(
          text: answered == questions.length
              ? 'All ${questions.length} answered. You can change any answer.'
              : '$answered of ${questions.length} answered. Take your time.',
          icon: answered == questions.length
              ? Icons.check_circle_outline_rounded
              : Icons.edit_note_rounded,
        ),
        const SizedBox(height: 14),
        for (var index = 0; index < questions.length; index++) ...[
          ScaleQuestion(
            number: index + 1,
            question: questions[index],
            value: answers[index],
            onChanged: (value) => onAnswer(index, value),
            note: showSelfHarmNote && index == 8
                ? const SafetyNote(
                    text:
                        'If you are having thoughts of hurting yourself, '
                        'please reach a real person now. You deserve support, '
                        'not a score.',
                    icon: Icons.favorite_border_rounded,
                    color: AppColors.dangerSoft,
                    iconColor: AppColors.danger,
                  )
                : null,
            noteAction: showSelfHarmNote && index == 8
                ? TextButton.icon(
                    onPressed: onOpenSupport,
                    icon: const Icon(Icons.open_in_new_rounded, size: 14),
                    label: const Text('Open support now'),
                  )
                : null,
          ),
          if (index != questions.length - 1) const SizedBox(height: 9),
        ],
        const SizedBox(height: 22),
        IntakeStepActions(
          label: continueLabel,
          onPressed: ready ? onContinue : null,
          onBack: onBack,
        ),
      ],
    );
  }
}

class _ReviewSafetyStep extends StatelessWidget {
  const _ReviewSafetyStep({
    required this.safety,
    required this.crisisOpened,
    required this.onSelect,
    required this.onContinue,
    required this.onBack,
    required this.onOpenSupport,
  });

  final SafetyCheck? safety;
  final bool crisisOpened;
  final ValueChanged<SafetyCheck> onSelect;
  final VoidCallback onContinue;
  final VoidCallback onBack;
  final VoidCallback onOpenSupport;

  @override
  Widget build(BuildContext context) {
    final blocked = safety == null || safety == SafetyCheck.urgent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Before we close'),
        const SizedBox(height: 10),
        Text(
          'One honest check.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 10),
        Text(
          'This matters more than any answer before it. Are you safe in this '
          'moment?',
          style: AppTheme.sans(13.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        for (final item in SafetyCheck.values) ...[
          IntakeChoiceCard(
            title: item.label,
            description: item.description,
            icon: _safetyIcon(item),
            danger: item == SafetyCheck.urgent,
            selected: safety == item,
            onTap: () => onSelect(item),
          ),
          if (item != SafetyCheck.values.last) const SizedBox(height: 9),
        ],
        if (crisisOpened) ...[
          const SizedBox(height: 14),
          const IntakeNote(
            tone: IntakeNoteTone.danger,
            icon: Icons.favorite_border_rounded,
            text:
                'Support is open in another screen. Please use it before '
                'continuing; your safety comes first.',
          ),
        ],
        const SizedBox(height: 20),
        IntakeStepActions(
          label: 'See my review',
          onPressed: blocked ? null : onContinue,
          onBack: onBack,
          note: safety == SafetyCheck.urgent
              ? const IntakeNote(
                  tone: IntakeNoteTone.danger,
                  text:
                      'Please reach a real person before continuing. This '
                      'review can wait.',
                )
              : null,
        ),
        const SizedBox(height: 4),
        Center(
          child: TextButton.icon(
            onPressed: onOpenSupport,
            icon: const Icon(Icons.favorite_border_rounded, size: 15),
            label: const Text('Talk to someone now'),
          ),
        ),
      ],
    );
  }
}

class _ReviewSummaryStep extends StatelessWidget {
  const _ReviewSummaryStep({
    required this.review,
    required this.onSave,
    required this.onOpenSupport,
    required this.busy,
  });

  final WeeklyReview review;
  final VoidCallback onSave;
  final VoidCallback onOpenSupport;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final intake = state.intake;
    final band = review.riskBand;
    final tone = _riskTone(band);
    final reviewsWithThis = [
      ...state.weeklyReviews.where((entry) => entry.week != review.week),
      review,
    ];
    final next = intake == null
        ? ''
        : nextWeekRequirement(
            intake: intake,
            week: review.week,
            records: state.missionRecords.values,
            reviews: reviewsWithThis,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel('Week ${review.week} · Your review'),
        const SizedBox(height: 10),
        Text(
          'This is what\nthe week held.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 10),
        Text(
          'A snapshot, not a diagnosis. Nothing here decides who you are or '
          'what happens next.',
          style: AppTheme.sans(13.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        SoftCard(
          color: tone.background,
          borderColor: tone.color.withValues(alpha: 0.24),
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.paper.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(tone.icon, size: 20, color: tone.color),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      band.label,
                      style: AppTheme.display(
                        25,
                        color: tone.color,
                        height: 1.05,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      band.description,
                      style: AppTheme.sans(
                        12,
                        color: AppColors.body,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (intake != null) ...[
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('The shift'),
                const SizedBox(height: 9),
                Text(
                  scoreShiftLabel(review, intake),
                  style: AppTheme.sans(13, color: AppColors.body, height: 1.5),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ReviewStat(
                      value: '${review.checkInCount}',
                      label: 'check-ins',
                    ),
                    _ReviewStat(
                      value: '${review.missionsDone}',
                      label: 'practices done',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  next,
                  style: AppTheme.sans(
                    11.8,
                    weight: FontWeight.w700,
                    color: AppColors.forestDeep,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (band != RiskBand.green) ...[
          const SizedBox(height: 14),
          SafetyNote(
            text: band == RiskBand.red
                ? 'Please reach a real person now. This app can stay beside '
                      'you, but it cannot keep you safe alone.'
                : 'You do not have to wait for a crisis to talk to someone. '
                      'Support is available now.',
            icon: Icons.favorite_border_rounded,
            compact: true,
          ),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: busy ? null : onSave,
          icon: busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.paper,
                  ),
                )
              : const Icon(Icons.check_rounded, size: 18),
          label: const Text('Save my review'),
        ),
        const SizedBox(height: 4),
        Center(
          child: TextButton.icon(
            onPressed: onOpenSupport,
            icon: const Icon(Icons.open_in_new_rounded, size: 14),
            label: const Text('Talk to someone now'),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Completed ${formatDate(review.completedAt)}  ·  Stored on this device',
            style: AppTheme.sans(10, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}

class _RiskTone {
  const _RiskTone({
    required this.color,
    required this.background,
    required this.icon,
  });

  final Color color;
  final Color background;
  final IconData icon;
}

_RiskTone _riskTone(RiskBand band) => switch (band) {
  RiskBand.green => const _RiskTone(
    color: AppColors.forest,
    background: AppColors.sageSoft,
    icon: Icons.wb_sunny_outlined,
  ),
  RiskBand.amber => const _RiskTone(
    color: AppColors.amber,
    background: AppColors.amberSoft,
    icon: Icons.cloud_outlined,
  ),
  RiskBand.red => const _RiskTone(
    color: AppColors.danger,
    background: AppColors.dangerSoft,
    icon: Icons.thunderstorm_outlined,
  ),
};

IconData _safetyIcon(SafetyCheck check) => switch (check) {
  SafetyCheck.safe => Icons.shield_outlined,
  SafetyCheck.shaky => Icons.people_outline_rounded,
  SafetyCheck.urgent => Icons.emergency_rounded,
};

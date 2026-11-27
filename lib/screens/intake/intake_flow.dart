import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/intake.dart';
import '../../state/app_scope.dart';
import '../../widgets/brand.dart';
import '../../widgets/step_progress.dart';
import '../../widgets/warm_background.dart';
import '../crisis/crisis_screen.dart';
import 'intake_steps.dart';
import 'wellness_map_screen.dart';

/// A private, non-diagnostic intake that ends in a plain-language map.
class IntakeFlow extends StatefulWidget {
  const IntakeFlow({super.key});

  @override
  State<IntakeFlow> createState() => _IntakeFlowState();
}

class _IntakeFlowState extends State<IntakeFlow> {
  static const _totalSteps = 9;

  int _step = 0;
  LifeStage? _lifeStage;
  Concern? _concern;
  DurationBand? _duration;
  int _impact = 3;
  final Set<String> _goals = {};
  LanguagePreference _language = LanguagePreference.english;
  FaithLens _faithLens = FaithLens.preferNotToSay;
  int _timePerDay = 10;
  SupportPreference? _support;
  final List<int?> _phq9 = List<int?>.filled(9, null);
  final List<int?> _gad7 = List<int?>.filled(7, null);
  SafetyCheck? _safety;
  bool _crisisOpened = false;
  bool _crisisShownForRisk = false;
  bool _busy = false;

  void _setStep(int step) {
    setState(() => _step = step);
  }

  void _back() {
    if (_step > 0 && !_busy) _setStep(_step - 1);
  }

  void _toggleGoal(String goal) {
    if (_goals.contains(goal)) {
      setState(() => _goals.remove(goal));
      return;
    }
    if (_goals.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Choose up to three aims for now. You can change them later.',
          ),
        ),
      );
      return;
    }
    setState(() => _goals.add(goal));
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
    if (_step == 5 && (_phq9[8] ?? 0) >= 2 && !_crisisShownForRisk) {
      await _openCrisis(forRisk: true);
      if (!mounted) return;
    }

    if (_step == 7 &&
        _buildRecord().riskBand == RiskBand.red &&
        !_crisisShownForRisk) {
      await _openCrisis(forRisk: true);
      if (!mounted) return;
    }

    if (_step == _totalSteps - 1) {
      await _finish();
      return;
    }

    _setStep(_step + 1);
    _scrollToTop();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  final ScrollController _scrollController = ScrollController();

  IntakeRecord _buildRecord() {
    final phq9 = _phq9.map((value) => value ?? 0).toList();
    final gad7 = _gad7.map((value) => value ?? 0).toList();
    final safety = _safety ?? SafetyCheck.safe;
    return IntakeRecord(
      lifeStage: _lifeStage ?? LifeStage.other,
      concern: _concern ?? Concern.notSure,
      duration: _duration ?? DurationBand.twoToEightWeeks,
      impact: _impact,
      goals: _goals.toList(),
      language: _language,
      faithLens: _faithLens,
      timePerDay: _timePerDay,
      supportPreference: _support ?? SupportPreference.notSure,
      phq9: phq9,
      gad7: gad7,
      safetyCheck: safety,
      riskBand: computeRiskBand(phq9, safety),
      recommendedTrack: recommendTrack(_lifeStage ?? LifeStage.other),
      completedAt: DateTime.now(),
    );
  }

  Future<void> _finish() async {
    setState(() => _busy = true);
    final record = _buildRecord();
    final state = AppScope.of(context);
    try {
      await state.saveIntake(record);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const WellnessMapScreen(justCompleted: true),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your map: $error')),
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
        title: const Text('Leave your intake?'),
        content: const Text(
          'Your answers so far will not be saved. You can start again another '
          'time — nothing is held against you.',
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
      0 => IntakeIntroStep(
        onBegin: () => _setStep(1),
        onClose: () => Navigator.of(context).pop(),
      ),
      1 => IntakeLifeStageStep(
        selected: _lifeStage,
        onSelect: (value) => setState(() => _lifeStage = value),
        onContinue: _continue,
        onBack: _back,
      ),
      2 => IntakeConcernStep(
        concern: _concern,
        duration: _duration,
        onConcern: (value) => setState(() => _concern = value),
        onDuration: (value) => setState(() => _duration = value),
        onContinue: _continue,
        onBack: _back,
      ),
      3 => IntakeImpactStep(
        impact: _impact,
        goals: _goals,
        onImpact: (value) => setState(() => _impact = value),
        onToggleGoal: _toggleGoal,
        onContinue: _continue,
        onBack: _back,
      ),
      4 => IntakePreferencesStep(
        language: _language,
        faithLens: _faithLens,
        timePerDay: _timePerDay,
        supportPreference: _support,
        onLanguage: (value) => setState(() => _language = value),
        onFaithLens: (value) => setState(() => _faithLens = value),
        onTime: (value) => setState(() => _timePerDay = value),
        onSupport: (value) => setState(() => _support = value),
        onContinue: _continue,
        onBack: _back,
      ),
      5 => IntakePhqStep(
        answers: _phq9,
        onAnswer: (index, value) => setState(() => _phq9[index] = value),
        onContinue: _continue,
        onBack: _back,
        onOpenSupport: _openCrisis,
      ),
      6 => IntakeGadStep(
        answers: _gad7,
        onAnswer: (index, value) => setState(() => _gad7[index] = value),
        onContinue: _continue,
        onBack: _back,
        onOpenSupport: _openCrisis,
      ),
      7 => IntakeSafetyStep(
        safety: _safety,
        crisisOpened: _crisisOpened,
        onSelect: _selectSafety,
        onContinue: _continue,
        onBack: _back,
        onOpenSupport: _openCrisis,
      ),
      8 => IntakeReviewStep(
        intake: _buildRecord(),
        onBuild: _continue,
        onBack: _back,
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: WarmBackground(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 980;
                return Column(
                  children: [
                    _IntakeTopBar(
                      step: _step,
                      total: _totalSteps,
                      wide: wide,
                      onBack: _step > 0 && !_busy ? _back : null,
                      onClose: _confirmExit,
                    ),
                    if (!wide)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: StepProgress(
                                step: _step,
                                total: _totalSteps,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Step ${_step + 1} of $_totalSteps',
                              style: AppTheme.sans(
                                10.5,
                                weight: FontWeight.w700,
                                color: AppColors.muted,
                                letterSpacing: 0.5,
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
                              duration: AppMotion.of(
                                context,
                                AppMotion.standard,
                              ),
                              switchInCurve: AppMotion.ease,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) {
                                final offset = Tween<Offset>(
                                  begin: const Offset(0.02, 0.015),
                                  end: Offset.zero,
                                ).animate(animation);
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: offset,
                                    child: child,
                                  ),
                                );
                              },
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
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _IntakeTopBar extends StatelessWidget {
  const _IntakeTopBar({
    required this.step,
    required this.total,
    required this.wide,
    required this.onBack,
    required this.onClose,
  });

  final int step;
  final int total;
  final bool wide;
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
            const Text(
              'YOUR WELLNESS MAP',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                color: AppColors.muted,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: 220,
              child: StepProgress(step: step, total: total),
            ),
            const SizedBox(width: 14),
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
            tooltip: 'Exit intake',
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

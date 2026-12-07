import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/daily_loop.dart';
import '../models/journal_entry.dart';
import '../state/app_scope.dart';
import 'page.dart';
import 'safety_note.dart';
import 'visual_motifs.dart';

/// Opens the guided practice for one path mission.
///
/// The sheet returns `true` only when the person reaches the completion state.
/// The caller is responsible for recording the mission so the practice and the
/// path stay in sync.
Future<bool?> showPracticeSheet(
  BuildContext context, {
  required PathMission mission,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PracticeSheet(mission: mission),
  );
}

class _PracticeSheet extends StatefulWidget {
  const _PracticeSheet({required this.mission});

  final PathMission mission;

  @override
  State<_PracticeSheet> createState() => _PracticeSheetState();
}

class _PracticeSheetState extends State<_PracticeSheet> {
  static const _practiceSeconds = 60;

  final TextEditingController _reflectionController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  Timer? _timer;
  int _step = 0;
  int _secondsLeft = _practiceSeconds;
  bool _timerRunning = false;
  bool _saving = false;
  int? _shift;

  PathMission get _mission => widget.mission;

  bool get _isReflection => _mission.kind == MissionKind.reflection;
  bool get _isHuman => _mission.kind == MissionKind.social ||
      _mission.kind == MissionKind.human;

  @override
  void dispose() {
    _timer?.cancel();
    _reflectionController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    setState(() => _step = step);
  }

  void _toggleTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      setState(() => _timerRunning = false);
      return;
    }
    if (_secondsLeft <= 0) {
      _secondsLeft = _practiceSeconds;
    }
    setState(() => _timerRunning = true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 1) {
          _secondsLeft--;
          return;
        }
        _secondsLeft = 0;
        _timerRunning = false;
        _timer?.cancel();
      });
    });
  }

  String get _timerLabel {
    if (_secondsLeft <= 0) return 'Done';
    final seconds = _secondsLeft.toString().padLeft(2, '0');
    return '0:$seconds';
  }

  Future<void> _finish() async {
    if (_saving) return;
    _timer?.cancel();
    setState(() => _saving = true);

    final body = [
      _reflectionController.text.trim(),
      _noteController.text.trim(),
    ].where((part) => part.isNotEmpty).join('\n\n');

    String? saveError;
    if (body.isNotEmpty) {
      final now = DateTime.now();
      try {
        await AppScope.of(context).saveJournalEntry(
          JournalEntry(
            id: newJournalEntryId(now),
            dayKey: dayKeyFor(now),
            promptId: 'practice',
            promptTitle: 'After today’s practice',
            promptQuestion: _mission.title,
            body: body,
            createdAt: now,
            updatedAt: now,
          ),
        );
      } catch (error) {
        saveError = error.toString();
      }
    }

    if (!mounted) return;
    setState(() {
      _saving = false;
      _step = 3;
    });
    if (saveError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your practice counts. The private note could not be saved.',
          ),
        ),
      );
    }
  }

  void _close() {
    Navigator.of(context).pop(_step == 3);
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: height * 0.92),
        decoration: const BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
            child: AnimatedSwitcher(
              duration: AppMotion.of(context, AppMotion.standard),
              switchInCurve: AppMotion.ease,
              switchOutCurve: Curves.easeInCubic,
              child: KeyedSubtree(
                key: ValueKey(_step),
                child: _step == 3 ? _completion(context) : _practice(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _practice(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _header(context),
        const SizedBox(height: 18),
        _progress(),
        const SizedBox(height: 20),
        if (_step == 0) _arrive(context),
        if (_step == 1) _practise(context),
        if (_step == 2) _notice(context),
        const SizedBox(height: 18),
        const SafetyNote(
          text:
              'This is a small practice, not a treatment or a diagnosis. '
              'If today does not feel safe, please reach a real person.',
          icon: Icons.favorite_border_rounded,
          compact: true,
        ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: AppColors.sageSoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.spa_outlined,
            size: 17,
            color: AppColors.forest,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'A small practice',
            style: AppTheme.sans(
              13,
              weight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
        IconButton(
          onPressed: _close,
          tooltip: 'Close',
          icon: const Icon(Icons.close_rounded, size: 19),
        ),
      ],
    );
  }

  Widget _progress() {
    return Row(
      children: [
        for (var index = 0; index < 3; index++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 3,
              decoration: BoxDecoration(
                color: index <= _step ? AppColors.forest : AppColors.line,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          if (index != 2) const SizedBox(width: 6),
        ],
      ],
    );
  }

  Widget _arrive(BuildContext context) {
    final reduceMotion = AppMotion.reduced(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Step 1 of 3 · Arrive'),
        const SizedBox(height: 10),
        Text(
          'Let the next thing\nwait.',
          style: AppTheme.display(32, height: 1.04, letterSpacing: -0.9),
        ),
        const SizedBox(height: 10),
        Text(
          'Take one slow breath. Let your shoulders drop. '
          'You do not have to do this perfectly.',
          style: AppTheme.sans(13.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 24),
        Center(
          child: _ArrivalPulse(reduceMotion: reduceMotion),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _goTo(1),
            icon: const Icon(Icons.arrow_forward_rounded, size: 17),
            label: const Text('I’m here'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: TextButton(
            onPressed: () => _goTo(1),
            child: const Text('Skip the settling'),
          ),
        ),
      ],
    );
  }

  Widget _practise(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel('Step 2 of 3 · Practise · ${_mission.minutesLabel}'),
        const SizedBox(height: 10),
        Text(
          _mission.title,
          style: AppTheme.display(27, height: 1.08, letterSpacing: -0.7),
        ),
        const SizedBox(height: 9),
        Text(
          _mission.detail,
          style: AppTheme.sans(13.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: AppColors.sageSoft,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.sageLight),
          ),
          child: Text(
            _mission.why,
            style: AppTheme.sans(
              12,
              color: AppColors.forestDeep,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (_isReflection) _reflectionPrompt(context),
        if (!_isReflection && _isHuman) _humanScript(context),
        if (!_isReflection && !_isHuman) _timerCard(context),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _goTo(2),
            icon: const Icon(Icons.arrow_forward_rounded, size: 17),
            label: const Text('Continue to notice'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: () => _goTo(0),
            child: const Text('Back'),
          ),
        ),
      ],
    );
  }

  Widget _reflectionPrompt(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('One honest line'),
        const SizedBox(height: 8),
        TextField(
          controller: _reflectionController,
          minLines: 3,
          maxLines: 5,
          maxLength: 280,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Write it as it is, not as it should be.',
            counterStyle: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 10,
              color: AppColors.muted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _humanScript(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('A small script'),
          const SizedBox(height: 8),
          Text(
            '“I was thinking of you. Could we talk for ten minutes?”',
            style: AppTheme.sans(
              13,
              color: AppColors.forestDeep,
              height: 1.55,
            ).copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 8),
          Text(
            'You do not have to explain everything. One honest sentence is '
            'enough to let someone in.',
            style: AppTheme.sans(11.5, color: AppColors.body, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _timerCard(BuildContext context) {
    final progress = 1 - (_secondsLeft / _practiceSeconds);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.sageSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.sageLight),
      ),
      child: Column(
        children: [
          const SectionLabel('A one-minute start'),
          const SizedBox(height: 12),
          SizedBox(
            width: 104,
            height: 104,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 104,
                  height: 104,
                  child: CircularProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    strokeWidth: 6,
                    backgroundColor: AppColors.paper,
                    color: AppColors.forest,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  _timerLabel,
                  style: AppTheme.display(
                    24,
                    height: 1,
                    color: AppColors.forestDeep,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _secondsLeft <= 0
                ? 'That is enough. Notice what is here.'
                : 'A one-minute start counts. You can take the full '
                    '${_mission.minutesLabel} if you want.',
            textAlign: TextAlign.center,
            style: AppTheme.sans(11.5, color: AppColors.body, height: 1.5),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _toggleTimer,
            icon: Icon(
              _timerRunning
                  ? Icons.pause_rounded
                  : _secondsLeft <= 0
                  ? Icons.replay_rounded
                  : Icons.play_arrow_rounded,
              size: 17,
            ),
            label: Text(
              _timerRunning
                  ? 'Pause'
                  : _secondsLeft <= 0
                  ? 'One more minute'
                  : 'Start one minute',
            ),
          ),
        ],
      ),
    );
  }

  Widget _notice(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Step 3 of 3 · Notice'),
        const SizedBox(height: 10),
        Text(
          'What shifted,\neven a little?',
          style: AppTheme.display(31, height: 1.04, letterSpacing: -0.8),
        ),
        const SizedBox(height: 10),
        Text(
          'There is no right answer. “About the same” is information too.',
          style: AppTheme.sans(13, color: AppColors.body, height: 1.55),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ShiftChoice(
              label: 'A little lighter',
              icon: Icons.wb_sunny_outlined,
              selected: _shift == 0,
              onTap: () => setState(() => _shift = 0),
            ),
            _ShiftChoice(
              label: 'About the same',
              icon: Icons.horizontal_rule_rounded,
              selected: _shift == 1,
              onTap: () => setState(() => _shift = 1),
            ),
            _ShiftChoice(
              label: 'Still heavy',
              icon: Icons.cloud_outlined,
              selected: _shift == 2,
              onTap: () => setState(() => _shift = 2),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const SectionLabel('Anything you want to keep?'),
        const SizedBox(height: 8),
        TextField(
          controller: _noteController,
          minLines: 2,
          maxLines: 4,
          maxLength: 240,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Optional. One line is enough.',
            counterStyle: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 10,
              color: AppColors.muted,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _saving ? null : _finish,
            icon: _saving
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.paper,
                    ),
                  )
                : const Icon(Icons.check_rounded, size: 18),
            label: const Text('Finish practice'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: _saving ? null : () => _goTo(1),
            child: const Text('Back'),
          ),
        ),
      ],
    );
  }

  Widget _completion(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            onPressed: _close,
            tooltip: 'Close',
            icon: const Icon(Icons.close_rounded, size: 19),
          ),
        ),
        const SizedBox(height: 4),
        const BloomMotif(size: 76),
        const SizedBox(height: 18),
        Text(
          'You made a\nlittle room.',
          textAlign: TextAlign.center,
          style: AppTheme.display(32, height: 1.04, letterSpacing: -0.9),
        ),
        const SizedBox(height: 12),
        Text(
          'That counts. Nothing to score, nothing to prove. '
          'Carry one small thing with you.',
          textAlign: TextAlign.center,
          style: AppTheme.sans(13.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _close,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            child: const Text('Carry on'),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _noteController.text.trim().isEmpty &&
                  _reflectionController.text.trim().isEmpty
              ? 'Saved on this device. No note was added.'
              : 'Your note is saved on this device.',
          textAlign: TextAlign.center,
          style: AppTheme.sans(10.5, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _ArrivalPulse extends StatelessWidget {
  const _ArrivalPulse({required this.reduceMotion});

  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final ring = Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [AppColors.sageSoft, AppColors.paper],
        ),
        border: Border.all(color: AppColors.sageLight, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.forest.withValues(alpha: 0.10),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 74,
          height: 74,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.sage.withValues(alpha: 0.18),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
          ),
          child: const Icon(
            Icons.air_rounded,
            size: 28,
            color: AppColors.forest,
          ),
        ),
      ),
    );

    if (reduceMotion) return ring;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 3600),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        final scale = 0.94 + (0.08 * (1 - (2 * value - 1).abs()));
        return Transform.scale(scale: scale, child: child);
      },
      child: ring,
    );
  }
}

class _ShiftChoice extends StatelessWidget {
  const _ShiftChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppColors.sageSoft : AppColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? AppColors.sage : AppColors.line,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? AppColors.forest : AppColors.body,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    softWrap: true,
                    style: AppTheme.sans(
                      12,
                      weight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? AppColors.forestDeep : AppColors.body,
                    ),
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

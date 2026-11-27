import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'safety_note.dart';

Future<void> showBreathingSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _BreathingSheet(),
  );
}

enum _Phase { inhale, holdIn, exhale, holdOut }

class _BreathingSheet extends StatefulWidget {
  const _BreathingSheet();

  @override
  State<_BreathingSheet> createState() => _BreathingSheetState();
}

class _BreathingSheetState extends State<_BreathingSheet> {
  static const _secondsPerPhase = 4;
  static const _cycles = 4;

  Timer? _timer;
  _Phase _phase = _Phase.inhale;
  int _secondsLeft = _secondsPerPhase;
  int _cycle = 0;
  bool _running = false;
  bool _complete = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    setState(() {
      _phase = _Phase.inhale;
      _secondsLeft = _secondsPerPhase;
      _cycle = 0;
      _running = true;
      _complete = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 1) {
          _secondsLeft--;
          return;
        }

        switch (_phase) {
          case _Phase.inhale:
            _phase = _Phase.holdIn;
            _secondsLeft = _secondsPerPhase;
            break;
          case _Phase.holdIn:
            _phase = _Phase.exhale;
            _secondsLeft = _secondsPerPhase;
            break;
          case _Phase.exhale:
            _phase = _Phase.holdOut;
            _secondsLeft = _secondsPerPhase;
            break;
          case _Phase.holdOut:
            _cycle++;
            if (_cycle >= _cycles) {
              _running = false;
              _complete = true;
              _timer?.cancel();
            } else {
              _phase = _Phase.inhale;
              _secondsLeft = _secondsPerPhase;
            }
            break;
        }
      });
    });
  }

  void _stop() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _complete = false;
      _phase = _Phase.inhale;
      _secondsLeft = _secondsPerPhase;
      _cycle = 0;
    });
  }

  String get _phaseLabel => switch (_phase) {
    _Phase.inhale => 'Breathe in',
    _Phase.holdIn => 'Hold gently',
    _Phase.exhale => 'Breathe out',
    _Phase.holdOut => 'Rest',
  };

  double get _circleScale {
    if (!_running) return 0.82;
    return switch (_phase) {
      _Phase.inhale || _Phase.holdIn => 1,
      _Phase.exhale || _Phase.holdOut => 0.68,
    };
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = AppMotion.reduced(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.spa_outlined,
                      size: 18,
                      color: AppColors.forest,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'One minute for you',
                      style: AppTheme.sans(
                        13,
                        weight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 19),
                      tooltip: 'Close',
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _complete ? 'That was one minute\nfor you.' : 'Box breathing',
                  textAlign: TextAlign.center,
                  style: AppTheme.display(
                    34,
                    height: 1.05,
                    letterSpacing: -0.9,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _complete
                      ? 'Nothing to score. Nothing to prove. Notice how you feel, then carry on.'
                      : reduceMotion
                      ? 'A simple rhythm to settle your body. Follow the count.'
                      : 'A simple rhythm to settle your body. Follow the circle.',
                  textAlign: TextAlign.center,
                  style: AppTheme.sans(
                    12.5,
                    color: AppColors.body,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 230,
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.sageSoft.withValues(alpha: 0.7),
                          ),
                        ),
                        Container(
                          width: 174,
                          height: 174,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.sageSoft,
                            border: Border.all(
                              color: AppColors.sage.withValues(alpha: 0.3),
                            ),
                          ),
                        ),
                        AnimatedScale(
                          scale: reduceMotion ? 1 : _circleScale,
                          duration: reduceMotion
                              ? Duration.zero
                              : Duration(
                                  seconds:
                                      _phase == _Phase.holdIn ||
                                          _phase == _Phase.holdOut
                                      ? 1
                                      : _secondsPerPhase,
                                ),
                          curve: Curves.easeInOut,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppGradients.button,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.forest.withValues(
                                    alpha: 0.2,
                                  ),
                                  blurRadius: 30,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _complete
                                        ? 'Done'
                                        : _running
                                        ? _phaseLabel
                                        : 'Ready',
                                    style: AppTheme.sans(
                                      12.5,
                                      weight: FontWeight.w700,
                                      color: AppColors.paper,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _complete ? '✓' : '$_secondsLeft',
                                    style: AppTheme.display(
                                      38,
                                      color: AppColors.paper,
                                      height: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _complete
                      ? 'Four gentle cycles complete'
                      : 'Cycle ${_cycle + 1} of $_cycles  ·  4 seconds each',
                  style: AppTheme.sans(11.5, color: AppColors.muted),
                ),
                const SizedBox(height: 18),
                if (_complete)
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Carry on'),
                  )
                else
                  Row(
                    children: [
                      if (_running)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _stop,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              foregroundColor: AppColors.forest,
                              side: const BorderSide(color: AppColors.line),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text('Stop'),
                          ),
                        )
                      else
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _start,
                            icon: const Icon(
                              Icons.play_arrow_rounded,
                              size: 18,
                            ),
                            label: const Text('Begin'),
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 14),
                const SafetyNote(
                  text:
                      'This is a calming exercise, not a treatment. Stop if '
                      'you feel uncomfortable.',
                  compact: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

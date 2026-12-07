import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/consent_record.dart';
import '../../state/app_scope.dart';
import '../auth/auth_screen.dart';
import '../care/therapist_join_screen.dart';
import 'age_blocked_screen.dart';
import 'age_gate_step.dart';
import 'consent_step.dart';
import 'onboarding_scaffold.dart';
import 'pseudonym_step.dart';
import 'welcome_step.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  static const _totalSteps = 4;

  int _step = 0;
  String _pseudonym = '';
  final Set<ConsentType> _selectedConsents = {};
  bool _blocked = false;
  bool _busy = false;

  void _goTo(int step) {
    setState(() => _step = step);
  }

  void _back() {
    if (_step > 0) _goTo(_step - 1);
  }

  void _openTherapistJoin() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TherapistJoinScreen()),
    );
  }

  void _openClientAuth() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AuthScreen(audience: AuthAudience.client),
      ),
    );
  }

  Future<void> _finish() async {
    setState(() => _busy = true);
    try {
      await AppScope.of(context).completeOnboarding(
        pseudonym: _pseudonym,
        granted: _selectedConsents.toList(),
        ageVerified: true,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your space: $error')),
      );
    }
  }

  Widget _stepContent() {
    return switch (_step) {
      0 => WelcomeStep(
        onStart: () => _goTo(1),
        onTherapist: _openTherapistJoin,
        onClientSignIn: _openClientAuth,
      ),
      1 => PseudonymStep(
        initialValue: _pseudonym,
        onContinue: (value) {
          setState(() => _pseudonym = value);
          _goTo(2);
        },
      ),
      2 => AgeGateStep(
        onAdult: () => _goTo(3),
        onMinor: () => setState(() => _blocked = true),
      ),
      3 => ConsentStep(
        selected: _selectedConsents,
        onToggle: (type) {
          setState(() {
            if (!_selectedConsents.add(type)) {
              _selectedConsents.remove(type);
            }
          });
        },
        onContinue: _finish,
        busy: _busy,
      ),
      _ => WelcomeStep(
        onStart: () => _goTo(1),
        onTherapist: _openTherapistJoin,
        onClientSignIn: _openClientAuth,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_blocked) {
      return AgeBlockedScreen(
        onBack: () => setState(() {
          _blocked = false;
          _step = 2;
        }),
      );
    }

    return OnboardingScaffold(
      step: _step,
      total: _totalSteps,
      showProgress: _step > 0,
      showBrand: _step > 0,
      onBack: _step > 0 && !_busy ? _back : null,
      background: _step == 0 ? const WelcomeBackdrop() : null,
      child: AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.page),
        switchInCurve: AppMotion.ease,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final offset = Tween<Offset>(
            begin: const Offset(0.025, 0.02),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offset, child: child),
          );
        },
        child: KeyedSubtree(key: ValueKey(_step), child: _stepContent()),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'core/app_info.dart';
import 'core/theme.dart';
import 'screens/onboarding/onboarding_flow.dart';
import 'screens/shell/app_shell.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';

class IwosanApp extends StatelessWidget {
  const IwosanApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: AppInfo.name,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _AppGate(),
      ),
    );
  }
}

class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.page),
      switchInCurve: AppMotion.ease,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.ease,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.992, end: 1).animate(curved),
            child: child,
          ),
        );
      },
      child: state.isOnboarded
          ? const AppShell(key: ValueKey('shell'))
          : const OnboardingFlow(key: ValueKey('onboarding')),
    );
  }
}

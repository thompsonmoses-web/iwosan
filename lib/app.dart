import 'package:flutter/material.dart';

import 'core/app_info.dart';
import 'core/theme.dart';
import 'screens/auth/therapist_status_screen.dart';
import 'screens/onboarding/onboarding_flow.dart';
import 'screens/security/app_lock_screen.dart';
import 'screens/shell/app_shell.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';

class IwosanApp extends StatefulWidget {
  const IwosanApp({super.key, required this.state});

  final AppState state;

  @override
  State<IwosanApp> createState() => _IwosanAppState();
}

class _IwosanAppState extends State<IwosanApp> with WidgetsBindingObserver {
  final _navigatorKey = GlobalKey<NavigatorState>();
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgroundedAt = DateTime.now();
      return;
    }
    if (state != AppLifecycleState.resumed) return;
    final settings = widget.state.settings;
    final backgroundedAt = _backgroundedAt;
    _backgroundedAt = null;
    if (!settings.sessionLockEnabled || !settings.hasPin) return;
    if (backgroundedAt == null) return;
    final elapsed = DateTime.now().difference(backgroundedAt);
    if (elapsed < Duration(minutes: settings.autoLockMinutes)) return;
    final wasLocked = widget.state.isLocked;
    widget.state.lockNow();
    if (wasLocked) return;
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const AppLockScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: MaterialApp(
        title: AppInfo.name,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        navigatorKey: _navigatorKey,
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
    final locked =
        state.settings.sessionLockEnabled &&
        state.settings.hasPin &&
        state.isLocked;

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
      child: locked
          ? const AppLockScreen(key: ValueKey('locked'))
          : state.isSignedIn && state.isTherapistAccount
          ? const TherapistStatusScreen(
              key: ValueKey('therapist-status'),
              showBack: false,
            )
          : state.isOnboarded
          ? const AppShell(key: ValueKey('shell'))
          : const OnboardingFlow(key: ValueKey('onboarding')),
    );
  }
}

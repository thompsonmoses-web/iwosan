import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../state/app_scope.dart';
import '../../widgets/brand.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/warm_background.dart';

/// The PIN gate shown at launch or after the configured auto-lock period.
/// Locks the app and shows the PIN screen above the current route.
///
/// The root gate covers a cold start; this helper covers an in-app "Lock now"
/// action and keeps the route stack intact behind the lock.
Future<void> showAppLock(BuildContext context) async {
  final state = AppScope.of(context);
  if (state.isLocked) return;
  state.lockNow();
  if (!state.isLocked || !context.mounted) return;
  await Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => const AppLockScreen(),
    ),
  );
}

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _unlock() {
    final pin = _controller.text.trim();
    if (pin.length != 4) {
      setState(() => _error = 'Enter your 4-digit PIN.');
      return;
    }
    final state = AppScope.of(context);
    if (!state.unlock(pin)) {
      setState(() => _error = 'That PIN did not match.');
      _controller.clear();
      return;
    }
    _controller.clear();
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _reset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete local data?'),
        content: const Text(
          'This removes your PIN and all local wellness data on this device. '
          'You will return to the welcome screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep my space'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await AppScope.of(context).resetDemo();
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: WarmBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BrandLockup(markSize: 40, wordmarkSize: 23),
                    const SizedBox(height: 34),
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.sageSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.lock_outline_rounded,
                        size: 26,
                        color: AppColors.forest,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Your space is\nlocked.',
                      textAlign: TextAlign.center,
                      style: AppTheme.display(
                        30,
                        height: 1.06,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Enter your 4-digit PIN to continue. Nothing is shown '
                      'until you unlock.',
                      textAlign: TextAlign.center,
                      style: AppTheme.sans(
                        13.5,
                        color: AppColors.body,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _controller,
                      autofocus: true,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 4,
                      style: AppTheme.sans(
                        28,
                        weight: FontWeight.w800,
                        color: AppColors.ink,
                        letterSpacing: 12,
                      ),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        counterText: '',
                        hintText: '••••',
                      ),
                      onSubmitted: (_) => _unlock(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: AppTheme.sans(12, color: AppColors.danger),
                      ),
                    ],
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: _unlock,
                      child: const Text('Unlock'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _reset,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.muted,
                      ),
                      child: const Text('Forgot PIN? Delete local data'),
                    ),
                    const SizedBox(height: 24),
                    const SafetyNote(
                      text:
                          'This PIN is stored as a salted digest on this device. '
                          'It is not sent to a server.',
                      icon: Icons.security_rounded,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

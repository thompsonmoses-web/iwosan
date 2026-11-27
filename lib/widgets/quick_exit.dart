import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../screens/panic/neutral_screen.dart';

/// One tap: clear the recent screen and leave the app.
/// On mobile the app closes; on desktop/web a neutral weather screen is shown.
Future<void> quickExit(BuildContext context, {bool confirm = false}) async {
  if (confirm) {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave this screen?'),
        content: const Text(
          'This clears the current screen immediately. In this demo build, '
          'your local profile stays on the device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (leave != true || !context.mounted) return;
  }

  final platform = Theme.of(context).platform;
  final isMobile =
      platform == TargetPlatform.android || platform == TargetPlatform.iOS;

  if (!kIsWeb && isMobile) {
    await SystemNavigator.pop();
    return;
  }

  if (!context.mounted) return;
  Navigator.of(
    context,
    rootNavigator: true,
  ).push(MaterialPageRoute<void>(builder: (_) => const NeutralScreen()));
}

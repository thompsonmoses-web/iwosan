import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_settings.dart';
import '../screens/panic/neutral_screen.dart';
import '../state/app_scope.dart';

/// One tap: clear the recent screen and leave the app.
///
/// On mobile the app closes; on desktop/web a neutral screen is shown. The
/// destination is configurable in Privacy & safety. Any dialogs or nested
/// routes above the app shell are removed so the sensitive screen is not left
/// in the navigation stack.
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

  final settings = AppScope.of(context).settings;
  final platform = Theme.of(context).platform;
  final isMobile =
      platform == TargetPlatform.android || platform == TargetPlatform.iOS;

  if (settings.quickExitDestination == QuickExitDestination.closeApp) {
    if (!kIsWeb && isMobile) {
      await SystemNavigator.pop();
      return;
    }
    if (!context.mounted) return;
    _showNeutral(context, blank: true);
    return;
  }

  if (!context.mounted) return;
  _showNeutral(
    context,
    blank: settings.quickExitDestination == QuickExitDestination.blankPage,
  );
}

void _showNeutral(BuildContext context, {required bool blank}) {
  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => NeutralScreen(blank: blank)),
    (route) => route.isFirst,
  );
}

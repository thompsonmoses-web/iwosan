import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/pin.dart';
import '../../core/theme.dart';
import '../../models/app_settings.dart';
import '../../state/app_scope.dart';
import '../../widgets/brand.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/warm_background.dart';
import '../security/app_lock_screen.dart';

/// Local-first controls for the P0 privacy and safety requirements.
class PrivacySafetyScreen extends StatelessWidget {
  const PrivacySafetyScreen({super.key});

  Future<void> _toggleSessionLock(BuildContext context) async {
    final state = AppScope.of(context);
    if (state.settings.sessionLockEnabled) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Turn off session lock?'),
          content: const Text(
            'The PIN will be removed from this device. Anyone who opens the '
            'app will be able to see your space.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep lock'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              child: const Text('Turn off'),
            ),
          ],
        ),
      );
      if (confirmed == true) await state.disableSessionLock();
      return;
    }

    final pin = await showDialog<String>(
      context: context,
      builder: (_) =>
          const _PinDialog(title: 'Set a session PIN', confirm: true),
    );
    if (pin != null) await state.setPin(pin);
  }

  Future<void> _changePin(BuildContext context) async {
    final state = AppScope.of(context);
    final current = await showDialog<String>(
      context: context,
      builder: (_) =>
          const _PinDialog(title: 'Enter your current PIN', confirm: false),
    );
    if (current == null || !context.mounted) return;
    if (!state.verifyPin(current)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('That PIN did not match.')),
        );
      }
      return;
    }
    final next = await showDialog<String>(
      context: context,
      builder: (_) => const _PinDialog(title: 'Set a new PIN', confirm: true),
    );
    if (next != null) await state.setPin(next);
  }

  Future<void> _setAutoLock(BuildContext context, int? minutes) async {
    if (minutes == null) return;
    final state = AppScope.of(context);
    await state.updateSettings(
      state.settings.copyWith(autoLockMinutes: minutes),
    );
  }

  Future<void> _pickQuietTime(
    BuildContext context, {
    required bool start,
  }) async {
    final state = AppScope.of(context);
    final current = start
        ? state.settings.quietStartMinutes
        : state.settings.quietEndMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
      helpText: start ? 'Quiet hours begin' : 'Quiet hours end',
    );
    if (picked == null) return;
    final minutes = picked.hour * 60 + picked.minute;
    await state.updateSettings(
      start
          ? state.settings.copyWith(quietStartMinutes: minutes)
          : state.settings.copyWith(quietEndMinutes: minutes),
    );
  }

  Future<void> _editContact(BuildContext context) async {
    final state = AppScope.of(context);
    final result = await showDialog<_ContactResult>(
      context: context,
      builder: (_) => _EmergencyContactDialog(
        initialName: state.settings.emergencyContactName,
        initialPhone: state.settings.emergencyContactPhone,
        initialConsent: state.settings.emergencyContactConsent,
      ),
    );
    if (result == null) return;
    await state.updateSettings(
      state.settings.copyWith(
        emergencyContactName: result.name,
        emergencyContactPhone: result.phone,
        emergencyContactConsent: result.consent,
      ),
    );
  }

  Future<void> _clearContact(BuildContext context) async {
    final state = AppScope.of(context);
    await state.updateSettings(
      state.settings.copyWith(
        emergencyContactName: '',
        emergencyContactPhone: '',
        emergencyContactConsent: false,
      ),
    );
  }

  Future<void> _testContact(BuildContext context) async {
    final settings = AppScope.of(context).settings;
    if (!settings.hasEmergencyContact) return;
    final uri = Uri(
      scheme: 'sms',
      path: settings.emergencyContactPhone,
      queryParameters: {
        'body':
            'This is a test message from Ìwòsàn. I am checking that my '
            'emergency contact is set up. Please reply when you can.',
      },
    );
    try {
      final launched = await launchUrl(uri);
      if (!launched && context.mounted) {
        await Clipboard.setData(
          ClipboardData(text: settings.emergencyContactPhone),
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Messaging is not available here. The number was copied.',
              ),
            ),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        await Clipboard.setData(
          ClipboardData(text: settings.emergencyContactPhone),
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Messaging is not available here. The number was copied.',
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> _setQuickExit(
    BuildContext context,
    QuickExitDestination destination,
  ) async {
    final state = AppScope.of(context);
    await state.updateSettings(
      state.settings.copyWith(quickExitDestination: destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final settings = state.settings;
    final quietStart = _timeLabel(context, settings.quietStartMinutes);
    final quietEnd = _timeLabel(context, settings.quietEndMinutes);
    final compactHeader = MediaQuery.textScalerOf(context).scale(1) > 1.4;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: WarmBackground(
        child: SafeArea(
          child: AppPage(
            maxWidth: 760,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BrandLockup(markSize: 32, wordmarkSize: 19),
                    const Spacer(),
                    if (compactHeader)
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Back',
                        icon: const Icon(Icons.arrow_back_rounded),
                      )
                    else
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_rounded, size: 16),
                        label: const Text('Back'),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                const SectionLabel('Privacy & safety'),
                const SizedBox(height: 10),
                Text(
                  'Your controls.',
                  style: AppTheme.display(
                    32,
                    height: 1.05,
                    letterSpacing: -0.9,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'These settings stay on this device. Nothing here is shared '
                  'with a third party, and every option starts off until you '
                  'choose it.',
                  style: AppTheme.sans(14, color: AppColors.body, height: 1.6),
                ),
                const SizedBox(height: 24),

                const SectionLabel('Session security'),
                const SizedBox(height: 10),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        value: settings.sessionLockEnabled,
                        onChanged: (_) => _toggleSessionLock(context),
                        title: const Text('Session lock'),
                        subtitle: const Text(
                          'Ask for a 4-digit PIN when the app reopens.',
                        ),
                        secondary: const Icon(Icons.lock_outline_rounded),
                        contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                      ),
                      if (settings.sessionLockEnabled) ...[
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 12, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text('Auto-lock after'),
                                  ),
                                  DropdownButton<int>(
                                    value: settings.autoLockMinutes,
                                    underline: const SizedBox.shrink(),
                                    items:
                                        ({
                                              1,
                                              5,
                                              10,
                                              15,
                                              30,
                                              settings.autoLockMinutes,
                                            }.toList()..sort())
                                            .map(
                                              (minutes) =>
                                                  DropdownMenuItem<int>(
                                                    value: minutes,
                                                    child: Text('$minutes min'),
                                                  ),
                                            )
                                            .toList(),
                                    onChanged: (value) =>
                                        _setAutoLock(context, value),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => _changePin(context),
                                    icon: const Icon(
                                      Icons.password_rounded,
                                      size: 15,
                                    ),
                                    label: const Text('Change PIN'),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => showAppLock(context),
                                    icon: const Icon(
                                      Icons.lock_clock_outlined,
                                      size: 15,
                                    ),
                                    label: const Text('Lock now'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                const SectionLabel('Reminders'),
                const SizedBox(height: 10),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        value: settings.remindersPaused,
                        onChanged: (value) async {
                          await state.updateSettings(
                            settings.copyWith(remindersPaused: value),
                          );
                        },
                        title: const Text('Pause all reminders'),
                        subtitle: const Text(
                          'Useful during a hard week. Nothing is lost.',
                        ),
                        secondary: const Icon(Icons.pause_circle_outline),
                        contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _ReminderSwitch(
                        title: 'Daily check-in',
                        subtitle: 'A gentle prompt, at most once a day.',
                        value: settings.checkInReminder,
                        onChanged: (value) async {
                          await state.updateSettings(
                            settings.copyWith(checkInReminder: value),
                          );
                        },
                      ),
                      _ReminderSwitch(
                        title: 'Today’s mission',
                        subtitle: 'One small practice, never a guilt trip.',
                        value: settings.missionReminder,
                        onChanged: (value) async {
                          await state.updateSettings(
                            settings.copyWith(missionReminder: value),
                          );
                        },
                      ),
                      _ReminderSwitch(
                        title: 'Weekly review',
                        subtitle: 'Weeks 1, 2 and 4, when a review is due.',
                        value: settings.weeklyReviewReminder,
                        onChanged: (value) async {
                          await state.updateSettings(
                            settings.copyWith(weeklyReviewReminder: value),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      SwitchListTile.adaptive(
                        value: settings.quietHoursEnabled,
                        onChanged: (value) async {
                          await state.updateSettings(
                            settings.copyWith(quietHoursEnabled: value),
                          );
                        },
                        title: const Text('Quiet hours'),
                        subtitle: Text('$quietStart – $quietEnd'),
                        secondary: const Icon(Icons.bedtime_outlined),
                        contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                      ),
                      if (settings.quietHoursEnabled)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 12, 12),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              OutlinedButton(
                                onPressed: () =>
                                    _pickQuietTime(context, start: true),
                                child: Text('Starts $quietStart'),
                              ),
                              OutlinedButton(
                                onPressed: () =>
                                    _pickQuietTime(context, start: false),
                                child: Text('Ends $quietEnd'),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SafetyNote(
                  text:
                      'This local build shows reminders while the app is open. '
                      'Scheduled push notifications need the production mobile '
                      'build and notification permission.',
                  icon: Icons.notifications_none_rounded,
                ),
                const SizedBox(height: 20),

                const SectionLabel('Emergency contact'),
                const SizedBox(height: 10),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  child: settings.hasEmergencyContact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              settings.emergencyContactName,
                              style: AppTheme.sans(
                                14,
                                weight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              settings.emergencyContactPhone,
                              style: AppTheme.sans(12, color: AppColors.body),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Shown on the crisis screen with a call and '
                              'message option. Only you can trigger it.',
                              style: AppTheme.sans(
                                11.5,
                                color: AppColors.body,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => _editContact(context),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 15,
                                  ),
                                  label: const Text('Edit'),
                                ),
                                TextButton.icon(
                                  onPressed: () => _testContact(context),
                                  icon: const Icon(
                                    Icons.sms_outlined,
                                    size: 15,
                                  ),
                                  label: const Text('Send test'),
                                ),
                                TextButton(
                                  onPressed: () => _clearContact(context),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.clay,
                                  ),
                                  child: const Text('Remove'),
                                ),
                              ],
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add someone you trust.',
                              style: AppTheme.sans(
                                13,
                                weight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'They will only see your name and number on the '
                              'crisis screen. We never message them without '
                              'you tapping send.',
                              style: AppTheme.sans(
                                11.5,
                                color: AppColors.body,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => _editContact(context),
                              icon: const Icon(Icons.person_add_alt, size: 16),
                              label: const Text('Add emergency contact'),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 20),

                const SectionLabel('Quick exit'),
                const SizedBox(height: 10),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: RadioGroup<QuickExitDestination>(
                    groupValue: settings.quickExitDestination,
                    onChanged: (value) {
                      if (value != null) {
                        _setQuickExit(context, value);
                      }
                    },
                    child: Column(
                      children: [
                        for (final destination
                            in QuickExitDestination.values) ...[
                          RadioListTile<QuickExitDestination>(
                            value: destination,
                            title: Text(destination.label),
                            subtitle: Text(destination.description),
                            contentPadding: const EdgeInsets.fromLTRB(
                              12,
                              0,
                              12,
                              0,
                            ),
                          ),
                          if (destination != QuickExitDestination.values.last)
                            const Divider(height: 1, indent: 16, endIndent: 16),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                const SectionLabel('Data controls'),
                const SizedBox(height: 10),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        value: settings.analyticsOptIn,
                        onChanged: (value) async {
                          await state.updateSettings(
                            settings.copyWith(analyticsOptIn: value),
                          );
                        },
                        title: const Text('Anonymous product analytics'),
                        subtitle: const Text(
                          'Local event names only. Never notes, messages or '
                          'contact details.',
                        ),
                        secondary: const Icon(Icons.insights_outlined),
                        contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      SwitchListTile.adaptive(
                        value: settings.guideSharingOptIn,
                        onChanged: (value) async {
                          await state.updateSettings(
                            settings.copyWith(guideSharingOptIn: value),
                          );
                        },
                        title: const Text('Share with a future guide'),
                        subtitle: const Text(
                          'Off by default. A guide would only see your '
                          'pseudonym and the plan you choose to share.',
                        ),
                        secondary: const Icon(Icons.people_outline_rounded),
                        contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const SafetyNote(
                  text:
                      'Research consent is managed separately in Your space. '
                      'You can withdraw any consent at any time.',
                  icon: Icons.verified_user_outlined,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _timeLabel(BuildContext context, int minutes) {
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    return time.format(context);
  }
}

class _ReminderSwitch extends StatelessWidget {
  const _ReminderSwitch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      value: value,
      onChanged: onChanged,
      title: Text(title),
      subtitle: Text(subtitle),
      contentPadding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
      dense: true,
    );
  }
}

class _PinDialog extends StatefulWidget {
  const _PinDialog({required this.title, required this.confirm});

  final String title;
  final bool confirm;

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final pin = _pin.text.trim();
    if (!isValidPin(pin)) {
      setState(() => _error = 'Use exactly four digits.');
      return;
    }
    if (widget.confirm && pin != _confirm.text.trim()) {
      setState(() => _error = 'The two PINs do not match.');
      return;
    }
    Navigator.of(context).pop(pin);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _pin,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: '4-digit PIN',
              counterText: '',
            ),
            onSubmitted: (_) => _submit(),
          ),
          if (widget.confirm) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _confirm,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 4,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Confirm PIN',
                counterText: '',
              ),
              onSubmitted: (_) => _submit(),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _error!,
                style: AppTheme.sans(11.5, color: AppColors.danger),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirm ? 'Save PIN' : 'Continue'),
        ),
      ],
    );
  }
}

class _ContactResult {
  const _ContactResult({
    required this.name,
    required this.phone,
    required this.consent,
  });

  final String name;
  final String phone;
  final bool consent;
}

class _EmergencyContactDialog extends StatefulWidget {
  const _EmergencyContactDialog({
    required this.initialName,
    required this.initialPhone,
    required this.initialConsent,
  });

  final String initialName;
  final String initialPhone;
  final bool initialConsent;

  @override
  State<_EmergencyContactDialog> createState() =>
      _EmergencyContactDialogState();
}

class _EmergencyContactDialogState extends State<_EmergencyContactDialog> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late bool _consent;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _phone = TextEditingController(text: widget.initialPhone);
    _consent = widget.initialConsent;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      setState(() => _error = 'Add a name and a phone number.');
      return;
    }
    if (!_consent) {
      setState(() => _error = 'Confirm that they have agreed to be contacted.');
      return;
    }
    Navigator.of(context)
        .pop(_ContactResult(name: name, phone: phone, consent: true));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Emergency contact'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Their name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: '+234…',
              ),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _consent,
              onChanged: (value) => setState(() => _consent = value ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'They have agreed to be contacted in an emergency.',
              ),
              subtitle: const Text(
                'We will not message them unless you tap send.',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(
                _error!,
                style: AppTheme.sans(11.5, color: AppColors.danger),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save contact')),
      ],
    );
  }
}

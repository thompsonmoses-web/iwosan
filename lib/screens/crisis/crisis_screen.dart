import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../widgets/brand.dart';
import '../../widgets/crisis_resources_list.dart';
import '../../core/crisis_resources.dart';
import '../../core/theme.dart';
import '../../state/app_scope.dart';
import '../../widgets/page.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/warm_background.dart';

/// A static, offline-capable crisis surface. It never depends on AI.
class CrisisScreen extends StatelessWidget {
  const CrisisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context).settings;
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: WarmBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const BrandLockup(markSize: 32, wordmarkSize: 19),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, size: 16),
                          label: const Text('Close'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.dangerSoft,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.favorite_border_rounded,
                        color: AppColors.danger,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const SectionLabel(
                      'You deserve support',
                      color: AppColors.danger,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Right now,\nyou don’t have to\ncarry this alone.',
                      style: AppTheme.display(
                        30,
                        height: 1.06,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'If you are in immediate danger, call 112 now or go to '
                      'the nearest emergency department. If you can, stay with '
                      'someone you trust until you feel safer.',
                      style: AppTheme.sans(
                        14,
                        color: AppColors.body,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.dangerSoft,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.danger.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.emergency_rounded,
                            color: AppColors.danger,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Emergency: 112  ·  Lagos: 767',
                              style: AppTheme.sans(
                                15,
                                weight: FontWeight.w800,
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (settings.hasEmergencyContact) ...[
                      const SizedBox(height: 16),
                      _EmergencyContactCard(
                        name: settings.emergencyContactName,
                        phone: settings.emergencyContactPhone,
                      ),
                    ],
                    const SizedBox(height: 28),
                    Text(
                      'Talk to someone now',
                      style: AppTheme.sans(
                        13,
                        weight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'These lines are confidential and free where marked. '
                      'If one is busy, try another.',
                      style: AppTheme.sans(
                        12.5,
                        color: AppColors.body,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const CrisisResourcesList(resources: crisisResources),
                    const SizedBox(height: 18),
                    Text(
                      nearestHospitalHint,
                      style: AppTheme.sans(
                        12,
                        color: AppColors.muted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          size: 13,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'This screen works without AI or a connection.',
                          style: AppTheme.sans(11, color: AppColors.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Directory last verified $crisisLastVerified. Re-verify '
                      'before any public release.',
                      style: AppTheme.sans(
                        10.5,
                        color: AppColors.muted.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 22),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: AppColors.forest,
                        side: const BorderSide(color: AppColors.line),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('I’m safe for now'),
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

class _EmergencyContactCard extends StatelessWidget {
  const _EmergencyContactCard({required this.name, required this.phone});

  final String name;
  final String phone;

  Future<void> _open(BuildContext context, Uri uri) async {
    try {
      final launched = await launchUrl(uri);
      if (launched || !context.mounted) return;
      await Clipboard.setData(ClipboardData(text: phone));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open the app. The number was copied.'),
        ),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: phone));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open the app. The number was copied.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 19,
                  color: AppColors.forest,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your emergency contact',
                      style: AppTheme.sans(
                        10,
                        weight: FontWeight.w800,
                        color: AppColors.muted,
                        letterSpacing: 0.9,
                      ),
                    ),
                    Text(
                      name,
                      style: AppTheme.sans(
                        14,
                        weight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton.icon(
                onPressed: () => _open(context, Uri(scheme: 'tel', path: phone)),
                icon: const Icon(Icons.call_outlined, size: 16),
                label: Text('Call $name'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _open(
                  context,
                  Uri(
                    scheme: 'sms',
                    path: phone,
                    queryParameters: {
                      'body':
                          'I am having a hard moment. Can you stay with me '
                          'for a little while?',
                    },
                  ),
                ),
                icon: const Icon(Icons.sms_outlined, size: 16),
                label: const Text('Send a message'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.forest,
                  side: const BorderSide(color: AppColors.line),
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Only you can send this. Nothing is automatic.',
            style: AppTheme.sans(10.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

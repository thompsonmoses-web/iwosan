import 'package:flutter/material.dart';

import '../../widgets/brand.dart';
import '../../widgets/crisis_resources_list.dart';
import '../../core/crisis_resources.dart';
import '../../core/theme.dart';
import '../../widgets/warm_background.dart';

/// A static, offline-capable crisis surface. It never depends on AI.
class CrisisScreen extends StatelessWidget {
  const CrisisScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                    const SizedBox(height: 36),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.dangerSoft,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.favorite_border_rounded,
                        color: AppColors.danger,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'YOU DESERVE SUPPORT',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6,
                        color: AppColors.danger,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Right now,\nyou don’t have to\ncarry this alone.',
                      style: AppTheme.display(
                        40,
                        height: 1.02,
                        letterSpacing: -1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'If you are in immediate danger, call 112 now or go to '
                      'the nearest emergency department. If you can, stay with '
                      'someone you trust until you feel safer.',
                      style: AppTheme.sans(
                        15,
                        color: AppColors.body,
                        height: 1.65,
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
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: AppColors.forest,
                        side: const BorderSide(color: AppColors.line),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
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

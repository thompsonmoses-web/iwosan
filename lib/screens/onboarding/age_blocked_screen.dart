import 'package:flutter/material.dart';

import '../../core/crisis_resources.dart';
import '../../core/theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/crisis_resources_list.dart';
import '../../widgets/page.dart';
import '../../widgets/warm_background.dart';

/// Shown when someone tells us they are under 18. Supportive, not punitive.
class AgeBlockedScreen extends StatelessWidget {
  const AgeBlockedScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: WarmBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const BrandLockup(markSize: 34, wordmarkSize: 20),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: onBack,
                          icon: const Icon(Icons.arrow_back_rounded, size: 16),
                          label: const Text('Go back'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 44),
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: AppColors.claySoft,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.volunteer_activism_outlined,
                        color: AppColors.clay,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const SectionLabel('A different kind of support'),
                    const SizedBox(height: 12),
                    Text(
                      'This space isn’t\nthe right fit yet.',
                      style: AppTheme.display(
                        40,
                        height: 1.02,
                        letterSpacing: -1.2,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Ìwòsàn is only for adults 18 and over. That’s not a '
                      'judgement — it’s how we keep the space safe. You still '
                      'deserve support, and there are people who can help today.',
                      style: AppTheme.sans(
                        15,
                        color: AppColors.body,
                        height: 1.65,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'People you can call',
                      style: AppTheme.sans(
                        13,
                        weight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const CrisisResourcesList(
                      resources: underageResources,
                      compact: true,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      nearestHospitalHint,
                      style: AppTheme.sans(
                        12,
                        color: AppColors.muted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 26),
                    TextButton.icon(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back_rounded, size: 16),
                      label: const Text('I entered the wrong answer'),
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

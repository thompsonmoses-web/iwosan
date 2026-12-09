import 'package:flutter/material.dart';

import '../../core/app_info.dart';
import '../../core/theme.dart';
import '../../widgets/dawn_portal.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/motion.dart';
import '../../widgets/page.dart';
import '../../widgets/soft_card.dart';

class WelcomeStep extends StatelessWidget {
  const WelcomeStep({
    super.key,
    required this.onStart,
    required this.onTherapist,
    required this.onClientSignIn,
  });

  final VoidCallback onStart;
  final VoidCallback onTherapist;
  final VoidCallback onClientSignIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        FadeSlideIn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('A private care space'),
              const SizedBox(height: 12),
              Text(
                'Welcome',
                style: AppTheme.display(22, height: 1.2, letterSpacing: -0.3),
              ),
              const SizedBox(height: 26),
              Text(
                AppInfo.name,
                style: AppTheme.brand(
                  50,
                  color: AppColors.forest,
                  height: 0.98,
                  letterSpacing: -1.2,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                AppInfo.tagline,
                style: AppTheme.sans(
                  17,
                  weight: FontWeight.w500,
                  color: AppColors.forest,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 34),
        FadeSlideIn(
          delay: AppMotion.stagger(1),
          child: SoftCard(
            color: AppColors.forestSoft,
            borderColor: AppColors.sageLight,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Care for clients and therapists.',
                  style: AppTheme.sans(
                    15,
                    weight: FontWeight.w700,
                    height: 1.35,
                    color: AppColors.forest,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Self-guided tools for what you’re carrying, with a path '
                  'toward verified therapist support when you need more. The '
                  'separate therapist account entry is built. Live sessions '
                  'are not enabled in this review build.',
                  style: AppTheme.sans(13, height: 1.5, color: AppColors.body),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 26),
        FadeSlideIn(
          delay: AppMotion.stagger(2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('For clients'),
              const SizedBox(height: 10),
              GradientButton(label: 'Get started', onPressed: onStart),
              const SizedBox(height: 4),
              Center(
                child: TextButton.icon(
                  onPressed: onClientSignIn,
                  icon: const Icon(Icons.login_rounded, size: 16),
                  label: const Text('Client sign in'),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cream.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.line.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Text(
                    'No sign-up  ·  No real name  ·  Leave anytime',
                    textAlign: TextAlign.center,
                    style: AppTheme.sans(
                      11.5,
                      weight: FontWeight.w600,
                      color: AppColors.forest,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FadeSlideIn(
          delay: AppMotion.stagger(3),
          child: SoftCard(
            onTap: onTherapist,
            color: AppColors.glass,
            borderColor: AppColors.line,
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.forestSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.badge_outlined,
                    color: AppColors.forest,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'For therapists',
                        style: AppTheme.sans(
                          10,
                          weight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: AppColors.body,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'I’m a therapist',
                        style: AppTheme.sans(
                          14.5,
                          weight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Preview the therapist space and pilot. The separate '
                        'therapist sign-in is built; live sessions are not '
                        'enabled.',
                        style: AppTheme.sans(
                          11.5,
                          color: AppColors.body,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.forest,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

/// The painted dawn doorway that replaces the old brain artwork on welcome.
///
/// A lavender sky, low sun, cloud banks and a translucent arch carry the new
/// visual direction. The single twelve-second drift is finite; reduced-motion
/// users see the still final composition immediately.
class WelcomeBackdrop extends StatelessWidget {
  const WelcomeBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.dawn),
        ),
        const DawnPortal(),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.paper.withValues(alpha: 0.08),
                  AppColors.paper.withValues(alpha: 0),
                  AppColors.cream.withValues(alpha: 0.03),
                  AppColors.cream.withValues(alpha: 0.46),
                ],
                stops: const [0, 0.22, 0.58, 1],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

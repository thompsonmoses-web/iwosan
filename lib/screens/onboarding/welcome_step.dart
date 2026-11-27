import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/motion.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';

class WelcomeStep extends StatelessWidget {
  const WelcomeStep({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeSlideIn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Welcome'),
              const SizedBox(height: 14),
              Text(
                'A quiet place\nto start.',
                style: AppTheme.display(44, height: 1.02, letterSpacing: -1.4),
              ),
              const SizedBox(height: 18),
              Text(
                'You don’t need the right words. A few gentle questions will help '
                'us understand what you’re carrying and build a plan that fits '
                'your life.',
                style: AppTheme.sans(15.5, color: AppColors.body, height: 1.65),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        FadeSlideIn(
          delay: AppMotion.stagger(1),
          child: const _StepPreview(
            number: '01',
            title: 'A five-minute intake',
            description:
                'No diagnosis. Just a clearer picture of what’s heavy.',
          ),
        ),
        FadeSlideIn(
          delay: AppMotion.stagger(2),
          child: const _StepPreview(
            number: '02',
            title: 'Your Wellness Map',
            description:
                'Drivers, strengths and two or three goals you choose.',
          ),
        ),
        FadeSlideIn(
          delay: AppMotion.stagger(3),
          child: const _StepPreview(
            number: '03',
            title: 'A four-week path',
            description:
                'Small daily steps, built around your time and faith lens.',
          ),
        ),
        const SizedBox(height: 22),
        FadeSlideIn(
          delay: AppMotion.stagger(4),
          child: const SafetyNote(
            text: 'No real name. No public profile. You can leave at any time.',
            icon: Icons.lock_outline_rounded,
          ),
        ),
        const SizedBox(height: 26),
        FadeSlideIn(
          delay: AppMotion.stagger(5),
          child: GradientButton(label: 'Begin privately', onPressed: onStart),
        ),
        const SizedBox(height: 14),
        FadeSlideIn(
          delay: AppMotion.stagger(6),
          child: Center(
            child: Text(
              'About 5 minutes  ·  English or Pidgin',
              style: AppTheme.sans(11.5, color: AppColors.muted),
            ),
          ),
        ),
      ],
    );
  }
}

class _StepPreview extends StatelessWidget {
  const _StepPreview({
    required this.number,
    required this.title,
    required this.description,
  });

  final String number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              number,
              style: AppTheme.sans(
                11,
                weight: FontWeight.w800,
                color: AppColors.forest,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.sans(
                    14.5,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: AppTheme.sans(
                    12.8,
                    color: AppColors.body,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

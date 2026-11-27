import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';

class AgeGateStep extends StatelessWidget {
  const AgeGateStep({super.key, required this.onAdult, required this.onMinor});

  final VoidCallback onAdult;
  final VoidCallback onMinor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Before we begin'),
        const SizedBox(height: 14),
        Text(
          'First, a quick\ncheck.',
          style: AppTheme.display(42, height: 1.02, letterSpacing: -1.2),
        ),
        const SizedBox(height: 16),
        Text(
          'Ìwòsàn is built for adults 18 and over. This helps us keep the '
          'space safe and appropriate for the people in it.',
          style: AppTheme.sans(15, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 28),
        _ChoiceCard(
          icon: Icons.check_circle_outline_rounded,
          title: 'I’m 18 or older',
          subtitle: 'Continue to the privacy agreements.',
          accent: AppColors.forest,
          background: AppColors.forestSoft,
          onTap: onAdult,
        ),
        const SizedBox(height: 12),
        _ChoiceCard(
          icon: Icons.volunteer_activism_outlined,
          title: 'I’m under 18',
          subtitle: 'We’ll point you to support that’s right for you.',
          accent: AppColors.clay,
          background: AppColors.claySoft,
          onTap: onMinor,
        ),
        const SizedBox(height: 26),
        const SafetyNote(
          text:
              'This is a product boundary, not a judgement. If you are '
              'under 18, you still deserve support — we’ll show you where '
              'to find it.',
          icon: Icons.info_outline_rounded,
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      color: background,
      borderColor: accent.withValues(alpha: 0.18),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.paper.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.sans(
                    15,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: AppTheme.sans(
                    12.5,
                    color: AppColors.body,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_rounded, size: 18, color: accent),
        ],
      ),
    );
  }
}

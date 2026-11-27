import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/step_progress.dart';
import '../../widgets/warm_background.dart';

/// Responsive onboarding shell: an editorial brand panel on desktop and a
/// focused single column on phones. Each step supplies its own content.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.step,
    required this.total,
    required this.child,
    this.onBack,
    this.showProgress = true,
  });

  final int step;
  final int total;
  final Widget child;
  final VoidCallback? onBack;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        if (wide) {
          return Scaffold(
            backgroundColor: AppColors.cream,
            body: Row(
              children: [
                const Expanded(flex: 44, child: _EditorialPanel()),
                Expanded(
                  flex: 56,
                  child: _FormPanel(
                    step: step,
                    total: total,
                    onBack: onBack,
                    showProgress: showProgress,
                    child: child,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.cream,
          body: WarmBackground(
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: const BrandLockup(
                                markSize: 34,
                                wordmarkSize: 20,
                              ),
                            ),
                          ),
                        ),
                        if (onBack != null) ...[
                          const SizedBox(width: 12),
                          _BackButton(onTap: onBack!),
                        ],
                      ],
                    ),
                  ),
                  if (showProgress)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: StepProgress(step: step, total: total),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            'Step ${step + 1} of $total',
                            style: AppTheme.sans(
                              10.5,
                              weight: FontWeight.w700,
                              color: AppColors.muted,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                      child: child,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: _PrivacyFooter(center: true),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FormPanel extends StatelessWidget {
  const _FormPanel({
    required this.step,
    required this.total,
    required this.onBack,
    required this.showProgress,
    required this.child,
  });

  final int step;
  final int total;
  final VoidCallback? onBack;
  final bool showProgress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return WarmBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(44, 30, 44, 0),
              child: Row(
                children: [
                  SizedBox(
                    width: 42,
                    height: 42,
                    child: onBack == null ? null : _BackButton(onTap: onBack!),
                  ),
                  const SizedBox(width: 16),
                  if (showProgress) ...[
                    Expanded(
                      child: StepProgress(step: step, total: total),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Step ${step + 1} of $total',
                      style: AppTheme.sans(
                        10.5,
                        weight: FontWeight.w700,
                        color: AppColors.muted,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(56, 32, 56, 32),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 64).clamp(
                        0,
                        double.infinity,
                      ),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(44, 0, 44, 26),
              child: _PrivacyFooter(),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditorialPanel extends StatelessWidget {
  const _EditorialPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppGradients.forest),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _PanelArtPainter()),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(52, 44, 52, 38),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandLockup(
                      markSize: 40,
                      wordmarkSize: 24,
                      onDark: true,
                    ),
                    const SizedBox(height: 76),
                    Text(
                      'A PRIVATE WELLNESS COMPANION',
                      style: AppTheme.sans(
                        10.5,
                        weight: FontWeight.w700,
                        color: AppColors.sageLight,
                        letterSpacing: 1.8,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Your way\nback to whole.',
                      style: AppTheme.display(
                        62,
                        color: AppColors.paper,
                        height: 0.98,
                        letterSpacing: -2,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 390),
                      child: Text(
                        'For Nigerian adults carrying stress, burnout, grief, '
                        'or the things that are hard to name. Rooted in faith, '
                        'family, money and real life.',
                        style: AppTheme.sans(
                          15.5,
                          color: AppColors.paper.withValues(alpha: 0.78),
                          height: 1.65,
                        ),
                      ),
                    ),
                    const SizedBox(height: 46),
                    const _Feature(
                      icon: Icons.visibility_off_outlined,
                      title: 'Anonymous by default',
                      description: 'No real name. No public profile.',
                    ),
                    const _Feature(
                      icon: Icons.schedule_rounded,
                      title: 'Five minutes a day',
                      description: 'Small steps, built around your time.',
                    ),
                    const _Feature(
                      icon: Icons.favorite_border_rounded,
                      title: 'Human help when it matters',
                      description: 'A real person is one tap away.',
                    ),
                    const SizedBox(height: 56),
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                      decoration: BoxDecoration(
                        color: AppColors.paper.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.paper.withValues(alpha: 0.10),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '“You don’t have to name it perfectly to start.”',
                            style: AppTheme.display(
                              21,
                              color: AppColors.paper,
                              height: 1.25,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'The Ìwòsàn principle',
                            style: AppTheme.sans(
                              11,
                              color: AppColors.sageLight,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    Text(
                      '18+  ·  Private by default  ·  Not an emergency service',
                      style: AppTheme.sans(
                        11,
                        color: AppColors.paper.withValues(alpha: 0.46),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.paper.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.paper.withValues(alpha: 0.09),
              ),
            ),
            child: Icon(icon, size: 18, color: AppColors.sageLight),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.sans(
                    14,
                    weight: FontWeight.w700,
                    color: AppColors.paper,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: AppTheme.sans(
                    12.5,
                    color: AppColors.paper.withValues(alpha: 0.55),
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

class _PrivacyFooter extends StatelessWidget {
  const _PrivacyFooter({this.center = false});

  final bool center;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: center
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        const Icon(
          Icons.lock_outline_rounded,
          size: 12,
          color: AppColors.muted,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'Your real name is never required.',
            style: AppTheme.sans(11, color: AppColors.muted),
          ),
        ),
      ],
    );
    return center ? Center(child: content) : content;
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: const SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            Icons.arrow_back_rounded,
            size: 18,
            color: AppColors.forest,
          ),
        ),
      ),
    );
  }
}

class _PanelArtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 1.02, size.height * 0.82);
    for (var index = 0; index < 5; index++) {
      final radius = 70.0 + index * 62;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.paper.withValues(alpha: 0.07 - index * 0.008);
      canvas.drawCircle(center, radius, paint);
    }

    canvas.drawCircle(
      Offset(size.width * 0.86, size.height * 0.24),
      5,
      Paint()..color = AppColors.gold,
    );
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.30),
      2,
      Paint()..color = AppColors.paper.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.35),
      3,
      Paint()..color = AppColors.sage.withValues(alpha: 0.6),
    );

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AppColors.gold.withValues(alpha: 0.28);
    final arcRect = Rect.fromCircle(
      center: Offset(size.width * 0.62, size.height * 0.58),
      radius: math.min(size.width, size.height) * 0.24,
    );
    canvas.drawArc(arcRect, math.pi * 1.1, math.pi * 0.7, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/step_progress.dart';
import '../../widgets/warm_background.dart';

/// A single, focused column on the cream canvas. The approved screen pack is
/// mobile-first, so desktop simply centres the same reading width instead of
/// switching to an editorial split panel.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.step,
    required this.total,
    required this.child,
    this.onBack,
    this.showProgress = true,
    this.showBrand = true,
    this.background,
  });

  final int step;
  final int total;
  final Widget child;
  final VoidCallback? onBack;
  final bool showProgress;
  final bool showBrand;
  final Widget? background;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        fit: StackFit.expand,
        children: [
          background ??
              WarmBackground(showGlow: true, child: const SizedBox.expand()),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    if (showBrand || onBack != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                        child: Row(
                          children: [
                            if (showBrand)
                              const BrandLockup(markSize: 34, wordmarkSize: 20)
                            else
                              const SizedBox.shrink(),
                            const Spacer(),
                            if (onBack != null) _BackButton(onTap: onBack!),
                          ],
                        ),
                      ),
                    if (showProgress)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: StepProgress(step: step, total: total),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              '${step + 1}'.padLeft(2, '0'),
                              style: AppTheme.sans(
                                11,
                                weight: FontWeight.w700,
                                color: AppColors.muted,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
                        child: child,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 0, 24, 16),
                      child: _PrivacyFooter(),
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

class _PrivacyFooter extends StatelessWidget {
  const _PrivacyFooter();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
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
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: const SizedBox(
          width: 40,
          height: 40,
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

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/page.dart';
import '../../widgets/warm_background.dart';
import '../crisis/crisis_screen.dart';

/// Shared chrome for account, application and therapist-status screens.
///
/// The account surfaces sit outside the main shell, so they need their own
/// back route, brand and support entry point.
class AuthChrome extends StatelessWidget {
  const AuthChrome({
    super.key,
    required this.child,
    this.onBack,
    this.maxWidth = 680,
  });

  final Widget child;
  final VoidCallback? onBack;
  final double maxWidth;

  void _openSupport(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 420;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: WarmBackground(
        child: SafeArea(
          child: AppPage(
            maxWidth: maxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (onBack != null) ...[
                      if (largeText)
                        IconButton(
                          onPressed: onBack,
                          tooltip: 'Back',
                          icon: const Icon(Icons.arrow_back_rounded, size: 20),
                        )
                      else
                        TextButton.icon(
                          onPressed: onBack,
                          icon: const Icon(Icons.arrow_back_rounded, size: 16),
                          label: const Text('Back'),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: const Size(0, 38),
                            textStyle: AppTheme.sans(
                              12,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      const SizedBox(width: 2),
                    ],
                    if (narrow && largeText)
                      const BrandMark(size: 28)
                    else
                      BrandLockup(
                        markSize: narrow ? 28 : 32,
                        wordmarkSize: narrow ? 16 : 19,
                      ),
                    const Spacer(),
                    if (narrow || largeText)
                      IconButton(
                        onPressed: () => _openSupport(context),
                        tooltip: 'Support',
                        icon: const Icon(
                          Icons.favorite_border_rounded,
                          size: 18,
                          color: AppColors.clay,
                        ),
                      )
                    else
                      TextButton.icon(
                        onPressed: () => _openSupport(context),
                        icon: const Icon(
                          Icons.favorite_border_rounded,
                          size: 14,
                        ),
                        label: const Text('Support'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.clay,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 38),
                          textStyle: AppTheme.sans(
                            11.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

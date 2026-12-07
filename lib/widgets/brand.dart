import 'package:flutter/material.dart';

import '../core/theme.dart';

/// The Ìwòsàn mark: a quiet doorway with a small gold point of light.
/// Built from widgets rather than an image so it scales cleanly everywhere.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 44, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final background = onDark ? AppColors.paper : AppColors.forest;
    final foreground = onDark ? AppColors.forest : AppColors.paper;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'Ì',
            style: AppTheme.brand(
              size * 0.58,
              color: foreground,
              height: 1,
              letterSpacing: -1,
            ),
          ),
          Positioned(
            right: size * 0.17,
            bottom: size * 0.17,
            child: Container(
              width: size * 0.13,
              height: size * 0.13,
              decoration: const BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.color = AppColors.ink, this.size = 23});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    // The wordmark is a fixed brand element, not body copy. Clamping it keeps
    // headers usable at 200% text without pushing page actions off-screen.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Text(
        'Ìwòsàn',
        style: AppTheme.brand(
          size,
          color: color,
          height: 1,
          letterSpacing: -0.4,
        ),
      ),
    );
  }
}

class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    this.markSize = 38,
    this.wordmarkSize = 22,
    this.onDark = false,
  });

  final double markSize;
  final double wordmarkSize;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandMark(size: markSize, onDark: onDark),
        const SizedBox(width: 12),
        Wordmark(
          size: wordmarkSize,
          color: onDark ? AppColors.paper : AppColors.ink,
        ),
      ],
    );
  }
}

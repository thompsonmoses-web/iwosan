import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Soft, organic background used across onboarding and the app shell.
class WarmBackground extends StatelessWidget {
  const WarmBackground({
    super.key,
    required this.child,
    this.showGlow = true,
    this.topColor = AppColors.glowSage,
    this.bottomColor = AppColors.glowClay,
  });

  final Widget child;
  final bool showGlow;

  /// These can change as the person moves between tabs. The glows cross-fade
  /// rather than jumping to a new colour.
  final Color topColor;
  final Color bottomColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.screen),
        ),
        if (showGlow) ...[
          Positioned(
            top: -180,
            right: -140,
            child: _Glow(color: topColor, size: 460),
          ),
          Positioned(
            bottom: -220,
            left: -180,
            child: _Glow(color: bottomColor, size: 460),
          ),
        ],
        child,
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.slow),
        curve: AppMotion.ease,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.24), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

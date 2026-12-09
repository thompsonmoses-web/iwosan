import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// The shared dawn wash used across onboarding, auth and the app shell.
///
/// Adapted from the MotionSite "Mindful Companion" reference: a lavender sky,
/// a low sun, and soft cloud bands. Everything is painted locally with
/// [CustomPaint], so the new visual direction adds no image assets, network
/// requests or runtime dependencies. The layer is still, which keeps reduced
/// motion safe and avoids another ambient loop.
class WarmBackground extends StatelessWidget {
  const WarmBackground({
    super.key,
    required this.child,
    this.showGlow = false,
    this.showBotanical = true,
    this.showGrain = true,
    this.topColor = AppColors.glowSage,
    this.bottomColor = AppColors.glowClay,
  });

  final Widget child;
  final bool showGlow;
  final bool showBotanical;
  final bool showGrain;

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
            child: _Glow(color: topColor, size: 460, opacity: 0.13),
          ),
          Positioned(
            bottom: -220,
            left: -180,
            child: _Glow(color: bottomColor, size: 460, opacity: 0.10),
          ),
        ],
        if (showBotanical)
          Positioned.fill(child: DawnVeil(showGrain: showGrain)),
        child,
      ],
    );
  }
}

/// The quiet cloud and star layer on its own, so screens can place it over a
/// full-bleed image without bringing the opaque screen gradient with it.
///
/// [strength] is a multiplier for the existing low-opacity washes. The welcome
/// screen uses a little more so the dawn reads against the arch artwork; the
/// rest of the app keeps the default subtlety.
class DawnVeil extends StatelessWidget {
  const DawnVeil({super.key, this.showGrain = true, this.strength = 1.0});

  final bool showGrain;
  final double strength;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _DawnVeilPainter(showGrain: showGrain, strength: strength),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size, this.opacity = 0.24});

  final Color color;
  final double size;
  final double opacity;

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
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

/// A soft, static dawn bank: a few overlapping radial ovals in lavender,
/// peach and white. The low alphas keep copy legible on every screen.
class _DawnVeilPainter extends CustomPainter {
  const _DawnVeilPainter({required this.showGrain, required this.strength});

  final bool showGrain;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 140 || size.height < 140) return;

    final scale = strength.clamp(0.0, 3.0);
    final shortest = size.shortestSide;

    _horizon(canvas, size, scale);
    _sun(canvas, size, scale);
    _clouds(canvas, size, scale, shortest);
    _stars(canvas, size, scale);
    if (showGrain) _grain(canvas, size, scale);
  }

  void _horizon(Canvas canvas, Size size, double scale) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.glowSage.withValues(alpha: 0.02 * scale),
            AppColors.glowSage.withValues(alpha: 0),
            AppColors.glowClay.withValues(alpha: 0.06 * scale),
          ],
          stops: const [0, 0.58, 1],
        ).createShader(rect),
    );
  }

  void _sun(Canvas canvas, Size size, double scale) {
    final center = Offset(size.width * 0.78, size.height * 0.12);
    final radius = size.shortestSide * 0.44;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.glowGold.withValues(alpha: 0.15 * scale),
            AppColors.glowGold.withValues(alpha: 0.05 * scale),
            AppColors.glowGold.withValues(alpha: 0),
          ],
          stops: const [0, 0.36, 1],
        ).createShader(rect),
    );
  }

  void _clouds(Canvas canvas, Size size, double scale, double shortest) {
    // A high bank on the right and a lower bank on the left frame the page
    // without forming a recognisable illustration behind dense content.
    _bank(
      canvas,
      center: Offset(size.width * 0.90, size.height * 0.20),
      width: shortest * 0.92,
      height: shortest * 0.40,
      color: AppColors.glowSage,
      alpha: 0.075 * scale,
      blobs: const [
        (dx: -0.22, dy: 0.06, w: 0.54, h: 0.54),
        (dx: 0.10, dy: -0.03, w: 0.58, h: 0.64),
        (dx: 0.34, dy: 0.09, w: 0.46, h: 0.48),
        (dx: 0.02, dy: 0.16, w: 0.62, h: 0.38),
      ],
    );
    _bank(
      canvas,
      center: Offset(size.width * 0.08, size.height * 0.84),
      width: shortest * 0.84,
      height: shortest * 0.38,
      color: AppColors.glowClay,
      alpha: 0.08 * scale,
      blobs: const [
        (dx: -0.10, dy: 0.02, w: 0.56, h: 0.50),
        (dx: 0.20, dy: -0.05, w: 0.54, h: 0.58),
        (dx: 0.42, dy: 0.08, w: 0.42, h: 0.44),
        (dx: 0.06, dy: 0.17, w: 0.56, h: 0.34),
      ],
    );
    _bank(
      canvas,
      center: Offset(size.width * 0.48, size.height * 0.58),
      width: shortest * 0.70,
      height: shortest * 0.24,
      color: AppColors.paper,
      alpha: 0.09 * scale,
      blobs: const [
        (dx: -0.14, dy: 0.02, w: 0.52, h: 0.40),
        (dx: 0.14, dy: -0.02, w: 0.48, h: 0.44),
        (dx: 0.30, dy: 0.08, w: 0.34, h: 0.28),
      ],
    );
  }

  void _bank(
    Canvas canvas, {
    required Offset center,
    required double width,
    required double height,
    required Color color,
    required double alpha,
    required List<({double dx, double dy, double w, double h})> blobs,
  }) {
    for (final blob in blobs) {
      final rect = Rect.fromCenter(
        center: Offset(
          center.dx + width * blob.dx,
          center.dy + height * blob.dy,
        ),
        width: width * blob.w,
        height: height * blob.h,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              color.withValues(alpha: alpha * 0.48),
              color.withValues(alpha: 0),
            ],
            stops: const [0, 0.46, 1],
          ).createShader(rect),
      );
    }
  }

  void _stars(Canvas canvas, Size size, double scale) {
    final random = math.Random(73);
    final count = (size.shortestSide / 90).round().clamp(8, 18);
    final paint = Paint();
    for (var index = 0; index < count; index++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.48;
      final radius = 0.8 + random.nextDouble() * 1.5;
      final alpha = (0.12 + random.nextDouble() * 0.20) * scale;
      paint.color = (index.isEven ? AppColors.gold : AppColors.sage).withValues(
        alpha: alpha,
      );
      canvas.drawCircle(Offset(x, y), radius, paint);
      if (index % 4 == 0) {
        final sparkle = radius * 2.8;
        canvas.drawLine(
          Offset(x - sparkle, y),
          Offset(x + sparkle, y),
          Paint()
            ..color = paint.color.withValues(alpha: alpha * 0.68)
            ..strokeWidth = 0.7,
        );
        canvas.drawLine(
          Offset(x, y - sparkle),
          Offset(x, y + sparkle),
          Paint()
            ..color = paint.color.withValues(alpha: alpha * 0.68)
            ..strokeWidth = 0.7,
        );
      }
    }
  }

  void _grain(Canvas canvas, Size size, double scale) {
    final random = math.Random(19);
    final paint = Paint();
    final count = (size.width * size.height / 16000).round().clamp(20, 90);
    for (var index = 0; index < count; index++) {
      paint.color = AppColors.ink.withValues(
        alpha: (0.012 + random.nextDouble() * 0.013) * scale,
      );
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        0.6 + random.nextDouble() * 0.6,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DawnVeilPainter oldDelegate) {
    return oldDelegate.showGrain != showGrain ||
        oldDelegate.strength != strength;
  }
}

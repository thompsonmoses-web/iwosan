import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// A painted sunrise doorway inspired by the MotionSite "Mindful Companion"
/// reference. The old owner image is replaced by a lavender dawn, a low sun,
/// soft cloud banks and a translucent arch. It is painted locally so it scales
/// cleanly without adding another asset or network request.
///
/// One finite, twelve-second drift gives the scene life. The animation settles
/// on the final composition; reduced-motion users get that frame immediately.
class DawnPortal extends StatelessWidget {
  const DawnPortal({super.key});

  static const _duration = Duration(milliseconds: 12000);

  @override
  Widget build(BuildContext context) {
    Widget frame(double value) {
      return SizedBox.expand(
        key: const ValueKey('welcome-dawn-portal'),
        child: CustomPaint(painter: _DawnPortalPainter(progress: value)),
      );
    }

    return IgnorePointer(
      child: RepaintBoundary(
        child: ExcludeSemantics(
          child: AppMotion.reduced(context)
              ? frame(1)
              : TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: _duration,
                  curve: Curves.linear,
                  builder: (context, value, child) => frame(value),
                ),
        ),
      ),
    );
  }
}

class _DawnPortalPainter extends CustomPainter {
  const _DawnPortalPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 220 || size.height < 220) return;

    final t = progress.clamp(0.0, 1.0).toDouble();
    final entrance = Curves.easeOutCubic.transform((t / 0.24).clamp(0.0, 1.0));
    final breath = math.sin(math.pi * t);
    final drift = math.sin(math.pi * t);
    final shortest = size.shortestSide;

    _sky(canvas, size);
    _stars(canvas, size, t, entrance);
    _sun(canvas, size, shortest, breath, entrance);
    _clouds(canvas, size, shortest, drift, entrance);
    _arch(canvas, size, shortest, entrance);
    _motes(canvas, size, t, entrance);
  }

  void _sky(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()..shader = AppGradients.dawn.createShader(rect),
    );

    // A barely-there vignette keeps the bright centre from flattening the
    // composition on very tall phone screens.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.18),
          radius: 1.2,
          colors: [
            Colors.white.withValues(alpha: 0.18),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
  }

  void _stars(Canvas canvas, Size size, double t, double entrance) {
    final random = math.Random(41);
    final count = (size.shortestSide / 16).round().clamp(18, 46);
    final paint = Paint();
    for (var index = 0; index < count; index++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.62;
      final radius = 0.65 + random.nextDouble() * 1.65;
      final phase = random.nextDouble() * math.pi * 2;
      final twinkle = 0.54 + 0.46 * math.sin(t * math.pi * 2.4 + phase).abs();
      final color = index % 5 == 0 ? AppColors.clay : AppColors.gold;
      paint.color = color.withValues(alpha: 0.20 * twinkle * entrance);
      canvas.drawCircle(Offset(x, y), radius, paint);

      if (index % 7 == 0) {
        final cross = radius * 3.2;
        final sparkle = Paint()
          ..color = color.withValues(alpha: 0.16 * twinkle * entrance)
          ..strokeWidth = 0.7
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(x - cross, y), Offset(x + cross, y), sparkle);
        canvas.drawLine(Offset(x, y - cross), Offset(x, y + cross), sparkle);
      }
    }
  }

  void _sun(
    Canvas canvas,
    Size size,
    double shortest,
    double breath,
    double entrance,
  ) {
    final center = Offset(size.width * 0.80, size.height * 0.23);
    final radius = shortest * 0.175 * (0.94 + 0.07 * breath);
    final glow = Rect.fromCircle(center: center, radius: radius * 2.2);

    canvas.drawCircle(
      center,
      radius * 2.2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.glowGold.withValues(alpha: 0.32 * entrance),
            AppColors.glowClay.withValues(alpha: 0.18 * entrance),
            AppColors.glowClay.withValues(alpha: 0),
          ],
          stops: const [0, 0.44, 1],
        ).createShader(glow),
    );

    canvas.drawCircle(
      center,
      radius * 1.42,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.gold.withValues(alpha: 0.13 * entrance),
    );
    canvas.drawCircle(
      center,
      radius * 1.70,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = AppColors.glowClay.withValues(alpha: 0.16 * entrance),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.26, -0.32),
          radius: 0.95,
          colors: [
            Colors.white.withValues(alpha: 0.94 * entrance),
            const Color(0xFFFFF3D8).withValues(alpha: 0.88 * entrance),
            const Color(0xFFF8CFA2).withValues(alpha: 0.50 * entrance),
            const Color(0xFFF5BFA0).withValues(alpha: 0),
          ],
          stops: const [0, 0.42, 0.76, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _clouds(
    Canvas canvas,
    Size size,
    double shortest,
    double drift,
    double entrance,
  ) {
    final shift = (drift - 0.5) * shortest * 0.035;

    _bank(
      canvas,
      center: Offset(size.width * 0.22 + shift, size.height * 0.22),
      width: shortest * 0.90,
      height: shortest * 0.34,
      color: Colors.white,
      alpha: 0.55 * entrance,
      blobs: const [
        (dx: -0.25, dy: 0.02, w: 0.58, h: 0.56),
        (dx: 0.06, dy: -0.04, w: 0.52, h: 0.66),
        (dx: 0.34, dy: 0.08, w: 0.42, h: 0.44),
      ],
    );
    _bank(
      canvas,
      center: Offset(size.width * 0.84 - shift, size.height * 0.31),
      width: shortest * 0.82,
      height: shortest * 0.30,
      color: AppColors.glowSage,
      alpha: 0.38 * entrance,
      blobs: const [
        (dx: -0.26, dy: 0.02, w: 0.54, h: 0.54),
        (dx: 0.04, dy: -0.02, w: 0.50, h: 0.60),
        (dx: 0.30, dy: 0.08, w: 0.40, h: 0.40),
      ],
    );
    _bank(
      canvas,
      center: Offset(size.width * 0.15 - shift, size.height * 0.62),
      width: shortest * 0.92,
      height: shortest * 0.34,
      color: AppColors.glowClay,
      alpha: 0.42 * entrance,
      blobs: const [
        (dx: -0.24, dy: 0.02, w: 0.58, h: 0.50),
        (dx: 0.06, dy: -0.04, w: 0.54, h: 0.58),
        (dx: 0.34, dy: 0.08, w: 0.42, h: 0.42),
      ],
    );
    _bank(
      canvas,
      center: Offset(size.width * 0.72 + shift, size.height * 0.74),
      width: shortest * 1.00,
      height: shortest * 0.32,
      color: Colors.white,
      alpha: 0.50 * entrance,
      blobs: const [
        (dx: -0.28, dy: 0.02, w: 0.56, h: 0.48),
        (dx: 0.02, dy: -0.04, w: 0.56, h: 0.56),
        (dx: 0.32, dy: 0.06, w: 0.46, h: 0.42),
      ],
    );
    _bank(
      canvas,
      center: Offset(size.width * 0.42, size.height * 0.90),
      width: shortest * 1.20,
      height: shortest * 0.28,
      color: const Color(0xFFFFF4E8),
      alpha: 0.64 * entrance,
      blobs: const [
        (dx: -0.26, dy: 0.02, w: 0.58, h: 0.44),
        (dx: 0.04, dy: -0.02, w: 0.62, h: 0.50),
        (dx: 0.34, dy: 0.06, w: 0.48, h: 0.38),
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
            stops: const [0, 0.48, 1],
          ).createShader(rect),
      );
    }
  }

  void _arch(Canvas canvas, Size size, double shortest, double entrance) {
    final archWidth = math.min(size.width * 0.80, shortest * 1.08);
    final archHeight = math.min(size.height * 0.66, 700.0);
    final rect = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.48),
      width: archWidth,
      height: archHeight,
    );
    final radius = rect.width / 2;
    final path = Path()
      ..moveTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top + radius)
      ..arcTo(
        Rect.fromCircle(
          center: Offset(rect.center.dx, rect.top + radius),
          radius: radius,
        ),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(rect.right, rect.bottom);

    // A pale inner light turns the outline into a doorway rather than a frame.
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.30 * entrance),
            Colors.white.withValues(alpha: 0.08 * entrance),
            AppColors.gold.withValues(alpha: 0.14 * entrance),
          ],
          stops: const [0, 0.62, 1],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = AppColors.forest.withValues(alpha: 0.13 * entrance),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..color = Colors.white.withValues(alpha: 0.72 * entrance),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = AppColors.gold.withValues(alpha: 0.30 * entrance),
    );

    // Two quiet base marks suggest the threshold without adding a literal
    // building illustration.
    final base = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.10 * entrance)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(rect.left - shortest * 0.04, rect.bottom),
      Offset(rect.right + shortest * 0.04, rect.bottom),
      base,
    );
  }

  void _motes(Canvas canvas, Size size, double t, double entrance) {
    final random = math.Random(97);
    final count = (size.shortestSide / 34).round().clamp(10, 24);
    final paint = Paint();
    for (var index = 0; index < count; index++) {
      final startX = random.nextDouble() * size.width;
      final startY = size.height * (0.20 + random.nextDouble() * 0.66);
      final lift = 18 + random.nextDouble() * 38;
      final sway = (random.nextDouble() - 0.5) * 18;
      final phase = random.nextDouble() * 0.24;
      final local = ((t - phase) / (1 - phase)).clamp(0.0, 1.0);
      final rise = Curves.easeOutCubic.transform(local);
      final point = Offset(startX + sway * rise, startY - lift * rise);
      final alpha = (0.18 + 0.20 * (1 - (rise - 0.5).abs() * 2)) * entrance;
      final radius = 1.0 + random.nextDouble() * 1.7;

      paint.color = AppColors.gold.withValues(alpha: alpha * 0.32);
      canvas.drawCircle(point, radius * 4.4, paint);
      paint.color = (index.isEven ? AppColors.gold : AppColors.clay).withValues(
        alpha: alpha,
      );
      canvas.drawCircle(point, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DawnPortalPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

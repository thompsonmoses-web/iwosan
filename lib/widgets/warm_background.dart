import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Soft, organic background used across onboarding and the app shell.
///
/// The botanical layer is drawn locally with [CustomPaint], so it adds no
/// image assets or network requests. The motion in this widget is limited to
/// the existing finite glow cross-fades; nothing loops in the background.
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
            child: _Glow(color: topColor, size: 460, opacity: 0.10),
          ),
          Positioned(
            bottom: -220,
            left: -180,
            child: _Glow(color: bottomColor, size: 460, opacity: 0.08),
          ),
        ],
        if (showBotanical)
          Positioned.fill(child: BotanicalVines(showGrain: showGrain)),
        child,
      ],
    );
  }
}

/// The quiet frond layer on its own, so screens can place it over a full-bleed
/// image without bringing the opaque screen gradient with it.
///
/// [strength] is a multiplier for the existing low-opacity strokes. The welcome
/// screen uses a little more so the vines read against the seedling artwork;
/// the rest of the app keeps the default subtlety.
class BotanicalVines extends StatelessWidget {
  const BotanicalVines({super.key, this.showGrain = true, this.strength = 1.0});

  final bool showGrain;
  final double strength;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _BotanicalBackdropPainter(
            showGrain: showGrain,
            strength: strength,
          ),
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

/// A pair of quiet fronds entering from opposite corners, plus a barely-there
/// paper grain. It is static, cheap to paint and safe for reduced motion.
class _BotanicalBackdropPainter extends CustomPainter {
  const _BotanicalBackdropPainter({
    required this.showGrain,
    required this.strength,
  });

  final bool showGrain;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 240 || size.height < 240) return;

    final scale = strength.clamp(0.0, 4.0);
    final stem = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.055 * scale)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, size.width * 0.0011)
      ..strokeCap = StrokeCap.round;
    final vein = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.028 * scale)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.7, size.width * 0.0007)
      ..strokeCap = StrokeCap.round;
    final sageFill = Paint()
      ..color = AppColors.sage.withValues(alpha: 0.055 * scale);
    final clayFill = Paint()
      ..color = AppColors.clay.withValues(alpha: 0.040 * scale);

    final leafLength = math.min(size.width, size.height) * 0.042;

    _branch(
      canvas,
      size,
      start: Offset(size.width * 1.03, -size.height * 0.04),
      control1: Offset(size.width * 0.84, size.height * 0.00),
      control2: Offset(size.width * 0.80, size.height * 0.11),
      end: Offset(size.width * 0.62, size.height * 0.29),
      leaves: 7,
      leafLength: leafLength,
      fill: sageFill,
      vein: vein,
      line: stem,
    );
    _branch(
      canvas,
      size,
      start: Offset(-size.width * 0.03, size.height * 1.04),
      control1: Offset(size.width * 0.15, size.height * 0.90),
      control2: Offset(size.width * 0.16, size.height * 0.70),
      end: Offset(size.width * 0.27, size.height * 0.52),
      leaves: 6,
      leafLength: leafLength * 0.88,
      fill: clayFill,
      vein: vein,
      line: stem,
      flip: true,
    );
    _branch(
      canvas,
      size,
      start: Offset(size.width * 0.96, size.height * 0.72),
      control1: Offset(size.width * 0.86, size.height * 0.80),
      control2: Offset(size.width * 0.84, size.height * 0.90),
      end: Offset(size.width * 0.76, size.height * 0.98),
      leaves: 3,
      leafLength: leafLength * 0.72,
      fill: sageFill,
      vein: vein,
      line: stem,
    );

    if (showGrain) _grain(canvas, size);
  }

  void _branch(
    Canvas canvas,
    Size size, {
    required Offset start,
    required Offset control1,
    required Offset control2,
    required Offset end,
    required int leaves,
    required double leafLength,
    required Paint fill,
    required Paint vein,
    required Paint line,
    bool flip = false,
  }) {
    final stem = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        control1.dx,
        control1.dy,
        control2.dx,
        control2.dy,
        end.dx,
        end.dy,
      );
    canvas.drawPath(stem, line);

    for (var index = 1; index <= leaves; index++) {
      final t = 0.10 + 0.80 * (index / (leaves + 1));
      final point = _cubic(start, control1, control2, end, t);
      final ahead = _cubic(start, control1, control2, end, t + 0.012);
      final tangent = ahead - point;
      final baseAngle = math.atan2(tangent.dy, tangent.dx);
      final side = (index.isEven ? 1 : -1) * (flip ? -1 : 1);
      _leaf(
        canvas,
        point,
        leafLength * (0.76 + 0.24 * math.sin(index * 1.4)),
        baseAngle + side * math.pi * 0.54,
        fill,
        vein,
      );
    }
  }

  void _leaf(
    Canvas canvas,
    Offset point,
    double length,
    double angle,
    Paint fill,
    Paint vein,
  ) {
    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.rotate(angle);
    final rect = Rect.fromCenter(
      center: Offset(length * 0.48, 0),
      width: length * 0.96,
      height: length * 0.34,
    );
    canvas.drawOval(rect, fill);
    canvas.drawLine(Offset.zero, Offset(length * 0.9, 0), vein);
    canvas.restore();
  }

  void _grain(Canvas canvas, Size size) {
    final random = math.Random(17);
    final paint = Paint()..color = AppColors.forest.withValues(alpha: 0.020);
    final count = ((size.width * size.height) / 9000).clamp(80, 260).toInt();
    for (var index = 0; index < count; index++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        0.45 + random.nextDouble() * 0.9,
        paint,
      );
    }
  }

  Offset _cubic(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
    final u = 1 - t;
    return p0 * (u * u * u) +
        p1 * (3 * u * u * t) +
        p2 * (3 * u * t * t) +
        p3 * (t * t * t);
  }

  @override
  bool shouldRepaint(covariant _BotanicalBackdropPainter oldDelegate) {
    return oldDelegate.showGrain != showGrain ||
        oldDelegate.strength != strength;
  }
}

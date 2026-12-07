import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Small, native botanical motifs used alongside the main [BotanicalArt]
/// scenes. Everything is painted locally with [CustomPainter], so these
/// additions stay inside the low-bandwidth and no-external-assets constraints.
///
/// Motion is deliberately finite: each motif settles into a still final frame
/// and honours the platform's reduced-motion preference. The breathing orb is
/// the only repeating exercise animation elsewhere in the app.

/// A stem that grows with the week's progress. The plant is not a score or a
/// streak; it is a quiet visual echo of steps completed.
class GrowingPlantMotif extends StatelessWidget {
  const GrowingPlantMotif({
    super.key,
    required this.progress,
    this.width = 50,
    this.height,
    this.animate = true,
    this.semanticLabel,
  });

  final double progress;
  final double width;
  final double? height;
  final bool animate;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final artHeight = height ?? width * 1.38;
    final target = progress.clamp(0.0, 1.0).toDouble();
    final reduced = AppMotion.reduced(context);

    Widget painter(double value) {
      return SizedBox(
        width: width,
        height: artHeight,
        child: CustomPaint(painter: _GrowingPlantPainter(value)),
      );
    }

    final Widget body;
    if (!animate || reduced) {
      body = painter(target);
    } else {
      body = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) => painter(value),
      );
    }

    if (semanticLabel != null) {
      return Semantics(image: true, label: semanticLabel, child: body);
    }
    return ExcludeSemantics(child: body);
  }
}

/// A camellia-like bloom for mission completion. It opens once, then rests.
class BloomMotif extends StatelessWidget {
  const BloomMotif({super.key, this.size = 58, this.animate = true});

  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);

    if (!animate || reduced) {
      return ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: const CustomPaint(painter: _BloomPainter(1)),
        ),
      );
    }

    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          return SizedBox(
            width: size,
            height: size,
            child: CustomPaint(painter: _BloomPainter(value)),
          );
        },
      ),
    );
  }
}

/// A soft, finite glow around the companion mark. It settles after opening and
/// does not pulse indefinitely in the background.
class CompanionGlow extends StatelessWidget {
  const CompanionGlow({
    super.key,
    required this.child,
    this.size = 46,
    this.animate = true,
  });

  final Widget child;
  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);

    Widget glow(double value) {
      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _CompanionGlowPainter(value),
            ),
            child,
          ],
        ),
      );
    }

    if (!animate || reduced) return glow(1);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => glow(value),
    );
  }
}

/// A tiny animated face beside the mood picker. It reflects the selected mood
/// without turning the check-in into a score.
class MoodFace extends StatelessWidget {
  const MoodFace({super.key, this.value, this.size = 30});

  final int? value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final face = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MoodFacePainter(value)),
    );
    final reduced = AppMotion.reduced(context);

    if (reduced) return ExcludeSemantics(child: face);

    return ExcludeSemantics(
      child: AnimatedSwitcher(
        duration: AppMotion.quick,
        switchInCurve: AppMotion.ease,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.82, end: 1).animate(animation),
              child: child,
            ),
          );
        },
        child: SizedBox(
          key: ValueKey<int?>(value),
          width: size,
          height: size,
          child: CustomPaint(painter: _MoodFacePainter(value)),
        ),
      ),
    );
  }
}

/// A faint eucalyptus corner for the journal page. It is decoration only and
/// never competes with the writing surface.
class JournalCorner extends StatelessWidget {
  const JournalCorner({super.key, this.width = 110});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width * 0.68,
        child: const CustomPaint(painter: _JournalCornerPainter()),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Painters
// ---------------------------------------------------------------------------

class _GrowingPlantPainter extends CustomPainter {
  const _GrowingPlantPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = progress.clamp(0.0, 1.0).toDouble();

    final ground = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.89),
      width: w * 0.72,
      height: h * 0.07,
    );
    canvas.drawOval(
      ground,
      Paint()..color = AppColors.sage.withValues(alpha: 0.16),
    );
    canvas.drawOval(
      ground,
      Paint()
        ..color = AppColors.forest.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    final seed = Paint()..color = AppColors.gold.withValues(alpha: 0.82);
    if (p < 0.14) {
      canvas.drawCircle(Offset(w * 0.50, h * 0.84), w * 0.032, seed);
    }

    final stemTop = Offset(
      w * 0.50 + w * 0.09 * math.sin(p * math.pi * 1.15),
      h * 0.86 - h * 0.72 * p,
    );
    final c1 = Offset(w * 0.39, h * 0.86 - h * 0.26 * p);
    final c2 = Offset(w * 0.63, h * 0.86 - h * 0.50 * p);
    final start = Offset(w * 0.50, h * 0.86);

    final stem = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.58)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    final stemPath = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, stemTop.dx, stemTop.dy);
    if (p > 0.03) canvas.drawPath(stemPath, stem);

    final leafFill = Paint()..color = AppColors.sage.withValues(alpha: 0.42);
    final leafLine = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    final vein = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    const thresholds = [0.18, 0.36, 0.54, 0.70];
    for (var index = 0; index < thresholds.length; index++) {
      final threshold = thresholds[index];
      if (p < threshold) continue;
      final growth = ((p - threshold) / (1 - threshold))
          .clamp(0.0, 1.0)
          .toDouble();
      final t = 0.26 + index * 0.17;
      final point = _cubic(start, c1, c2, stemTop, t);
      final length = w * (0.16 + 0.08 * growth) * (index.isEven ? 1 : 0.88);
      final angle = (index.isEven ? -0.95 : -2.18) + (1 - growth) * 0.28;
      _leaf(canvas, point, length * growth, angle, leafFill, vein, leafLine);
    }

    if (p > 0.78) {
      final bud = Paint()..color = AppColors.clay.withValues(alpha: 0.55);
      final budLine = Paint()
        ..color = AppColors.clay.withValues(alpha: 0.50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      final budRect = Rect.fromCenter(
        center: stemTop,
        width: w * 0.10,
        height: h * 0.07,
      );
      canvas.drawOval(budRect, bud);
      canvas.drawOval(budRect, budLine);
    }

    if (p > 0.92) {
      canvas.drawCircle(
        Offset(w * 0.83, h * 0.20),
        w * 0.017,
        Paint()..color = AppColors.gold.withValues(alpha: 0.82),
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
    Paint line,
  ) {
    if (length < 0.8) return;
    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.rotate(angle);
    final rect = Rect.fromCenter(
      center: Offset(length * 0.48, 0),
      width: length,
      height: length * 0.42,
    );
    canvas.drawOval(rect, fill);
    canvas.drawOval(rect, line);
    canvas.drawLine(Offset.zero, Offset(length * 0.88, 0), vein);
    canvas.restore();
  }

  Offset _cubic(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
    final u = 1 - t;
    return p0 * (u * u * u) +
        p1 * (3 * u * u * t) +
        p2 * (3 * u * t * t) +
        p3 * (t * t * t);
  }

  @override
  bool shouldRepaint(covariant _GrowingPlantPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _BloomPainter extends CustomPainter {
  const _BloomPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = progress.clamp(0.0, 1.0).toDouble();
    final center = Offset(w * 0.50, h * 0.50);
    final scale = 0.64 + 0.36 * t;
    final opacity = 0.25 + 0.75 * t;

    final glowRect = Rect.fromCircle(center: center, radius: w * 0.48);
    canvas.drawCircle(
      center,
      w * 0.48,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.gold.withValues(alpha: 0.20 * opacity),
            AppColors.gold.withValues(alpha: 0),
          ],
        ).createShader(glowRect),
    );

    final leafFill = Paint()
      ..color = AppColors.sage.withValues(alpha: 0.32 * opacity);
    final leafLine = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.30 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    _leaf(
      canvas,
      center + Offset(-w * 0.20, h * 0.20),
      w * 0.23 * scale,
      -0.55,
      leafFill,
      leafLine,
    );
    _leaf(
      canvas,
      center + Offset(w * 0.16, h * 0.25),
      w * 0.20 * scale,
      0.55,
      leafFill,
      leafLine,
    );

    final petalFill = Paint()
      ..color = Color.lerp(
        AppColors.paper,
        AppColors.cream,
        0.35,
      )!.withValues(alpha: opacity);
    final petalLine = Paint()
      ..color = AppColors.sage.withValues(alpha: 0.55 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    final outerRadius = w * 0.33 * scale;
    for (var index = 0; index < 7; index++) {
      final angle = index * math.pi * 2 / 7 - math.pi / 2;
      _petal(canvas, center, outerRadius, angle, petalFill, petalLine);
    }

    final innerFill = Paint()
      ..color = Color.lerp(
        AppColors.goldSoft,
        AppColors.paper,
        0.36,
      )!.withValues(alpha: opacity);
    final innerLine = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.45 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final innerRadius = w * 0.20 * scale;
    for (var index = 0; index < 6; index++) {
      final angle = index * math.pi * 2 / 6 - math.pi / 2 + 0.24;
      _petal(canvas, center, innerRadius, angle, innerFill, innerLine);
    }

    canvas.drawCircle(
      center,
      w * 0.082 * scale,
      Paint()..color = AppColors.gold.withValues(alpha: opacity),
    );
    for (var index = 0; index < 5; index++) {
      final angle = index * math.pi * 2 / 5;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * (w * 0.055),
        w * 0.012,
        Paint()..color = AppColors.clay.withValues(alpha: 0.58 * opacity),
      );
    }
  }

  void _petal(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
    Paint fill,
    Paint line,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final petal = Path()
      ..moveTo(0, 0)
      ..cubicTo(
        -radius * 0.40,
        -radius * 0.20,
        -radius * 0.26,
        -radius * 0.88,
        0,
        -radius,
      )
      ..cubicTo(
        radius * 0.26,
        -radius * 0.88,
        radius * 0.40,
        -radius * 0.20,
        0,
        0,
      )
      ..close();
    canvas.drawPath(petal, fill);
    canvas.drawPath(petal, line);
    canvas.restore();
  }

  void _leaf(
    Canvas canvas,
    Offset point,
    double length,
    double angle,
    Paint fill,
    Paint line,
  ) {
    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.rotate(angle);
    final rect = Rect.fromCenter(
      center: Offset(length * 0.42, 0),
      width: length,
      height: length * 0.36,
    );
    canvas.drawOval(rect, fill);
    canvas.drawOval(rect, line);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BloomPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _CompanionGlowPainter extends CustomPainter {
  const _CompanionGlowPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final t = progress.clamp(0.0, 1.0).toDouble();
    final settle = Curves.easeOutCubic.transform(t);

    final glowRect = Rect.fromCircle(center: center, radius: s * 0.50);
    canvas.drawCircle(
      center,
      s * 0.50,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.sage.withValues(alpha: 0.22 * t),
            AppColors.gold.withValues(alpha: 0.08 * t),
            AppColors.sage.withValues(alpha: 0),
          ],
          stops: const [0.0, 0.56, 1.0],
        ).createShader(glowRect),
    );

    final ring = Paint()
      ..color = AppColors.sage.withValues(alpha: 0.28 * t)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    canvas.drawCircle(center, s * 0.38, ring);
    canvas.drawCircle(
      center,
      s * 0.47,
      Paint()
        ..color = AppColors.gold.withValues(alpha: 0.16 * t)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    for (var index = 0; index < 8; index++) {
      final angle = index * math.pi * 2 / 8 + 0.20;
      final radius = s * (0.30 + 0.13 * settle);
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      final dot = Paint()
        ..color = (index.isEven ? AppColors.gold : AppColors.sage).withValues(
          alpha: 0.62 * t,
        );
      canvas.drawCircle(point, s * (index.isEven ? 0.020 : 0.014), dot);
    }

    canvas.drawCircle(
      center + Offset(0, -s * 0.46),
      s * 0.014,
      Paint()..color = AppColors.gold.withValues(alpha: 0.85 * t),
    );
  }

  @override
  bool shouldRepaint(covariant _CompanionGlowPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _MoodFacePainter extends CustomPainter {
  const _MoodFacePainter(this.value);

  final int? value;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final mood = value ?? 3;
    final tone = AppColors.moodTone(mood);
    final fill = Color.lerp(tone, AppColors.paper, 0.78)!;

    canvas.drawCircle(center, s * 0.46, Paint()..color = fill);
    canvas.drawCircle(
      center,
      s * 0.46,
      Paint()
        ..color = tone.withValues(alpha: 0.50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );

    final ink = Paint()..color = AppColors.forestDeep.withValues(alpha: 0.82);
    canvas.drawCircle(
      Offset(size.width * 0.34, size.height * 0.42),
      s * 0.045,
      ink,
    );
    canvas.drawCircle(
      Offset(size.width * 0.66, size.height * 0.42),
      s * 0.045,
      ink,
    );

    final normalised = (mood - 3) / 2;
    final mouthY = size.height * 0.62;
    final mouth = Path()
      ..moveTo(size.width * 0.33, mouthY)
      ..quadraticBezierTo(
        size.width * 0.50,
        mouthY + normalised * size.height * 0.15,
        size.width * 0.67,
        mouthY,
      );
    canvas.drawPath(
      mouth,
      Paint()
        ..color = AppColors.forestDeep.withValues(alpha: 0.76)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MoodFacePainter oldDelegate) {
    return oldDelegate.value != value;
  }
}

class _JournalCornerPainter extends CustomPainter {
  const _JournalCornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stem = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = AppColors.sage.withValues(alpha: 0.10);
    final vein = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    _sprig(
      canvas,
      size,
      start: Offset(w * 1.02, -h * 0.02),
      c1: Offset(w * 0.82, h * 0.08),
      c2: Offset(w * 0.90, h * 0.34),
      end: Offset(w * 0.52, h * 0.62),
      leaves: 6,
      leafLength: w * 0.095,
      fill: fill,
      vein: vein,
      line: stem,
    );
    _sprig(
      canvas,
      size,
      start: Offset(w * 1.03, h * 0.44),
      c1: Offset(w * 0.84, h * 0.54),
      c2: Offset(w * 0.78, h * 0.76),
      end: Offset(w * 0.58, h * 0.95),
      leaves: 4,
      leafLength: w * 0.075,
      fill: Paint()..color = AppColors.clay.withValues(alpha: 0.075),
      vein: vein,
      line: stem,
      flip: true,
    );

    canvas.drawCircle(
      Offset(w * 0.83, h * 0.22),
      w * 0.012,
      Paint()..color = AppColors.gold.withValues(alpha: 0.62),
    );
    canvas.drawCircle(
      Offset(w * 0.67, h * 0.73),
      w * 0.010,
      Paint()..color = AppColors.gold.withValues(alpha: 0.46),
    );
  }

  void _sprig(
    Canvas canvas,
    Size size, {
    required Offset start,
    required Offset c1,
    required Offset c2,
    required Offset end,
    required int leaves,
    required double leafLength,
    required Paint fill,
    required Paint vein,
    required Paint line,
    bool flip = false,
  }) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
    canvas.drawPath(path, line);

    for (var index = 1; index <= leaves; index++) {
      final t = 0.12 + 0.78 * (index / (leaves + 1));
      final point = _cubic(start, c1, c2, end, t);
      final ahead = _cubic(start, c1, c2, end, t + 0.012);
      final tangent = ahead - point;
      final angle = math.atan2(tangent.dy, tangent.dx);
      final side = (index.isEven ? 1 : -1) * (flip ? -1 : 1);
      canvas.save();
      canvas.translate(point.dx, point.dy);
      canvas.rotate(angle + side * math.pi * 0.55);
      final rect = Rect.fromCenter(
        center: Offset(leafLength * 0.46, 0),
        width: leafLength * 0.92,
        height: leafLength * (index.isEven ? 0.48 : 0.38),
      );
      canvas.drawOval(rect, fill);
      canvas.drawOval(rect, line);
      canvas.drawLine(Offset.zero, Offset(leafLength * 0.82, 0), vein);
      canvas.restore();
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
  bool shouldRepaint(covariant _JournalCornerPainter oldDelegate) => false;
}

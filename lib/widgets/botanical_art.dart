import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Hand-drawn, resolution-independent botanical scenes used across the app.
///
/// Everything is painted locally with [CustomPainter]. There are no image
/// assets, network calls or generated downloads, so the scenes stay inside the
/// PRD's low-bandwidth budget and remain crisp at every text and device scale.
enum BotanicalScene { welcome, journal, path, companion }

class BotanicalArt extends StatelessWidget {
  const BotanicalArt({
    super.key,
    required this.scene,
    this.width = 160,
    this.height,
    this.animate = true,
    this.semanticLabel,
  });

  final BotanicalScene scene;
  final double width;
  final double? height;
  final bool animate;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final artHeight = height ?? width * 0.74;
    final reduced = AppMotion.reduced(context);

    final art = SizedBox(
      width: width,
      height: artHeight,
      child: CustomPaint(painter: _BotanicalPainter(scene)),
    );

    final body = animate && !reduced
        ? TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.scale(
                  scale: 0.94 + 0.06 * value,
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
              );
            },
            child: art,
          )
        : art;

    if (semanticLabel != null) {
      return Semantics(image: true, label: semanticLabel, child: body);
    }
    return ExcludeSemantics(child: body);
  }
}

class _BotanicalPainter extends CustomPainter {
  const _BotanicalPainter(this.scene);

  final BotanicalScene scene;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final paper = Paint()..color = AppColors.paper.withValues(alpha: 0.88);
    final softSage = Paint()
      ..color = AppColors.sageSoft.withValues(alpha: 0.78);
    final sageFill = Paint()..color = AppColors.sage.withValues(alpha: 0.30);
    final forestFill = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.20);
    final clayFill = Paint()..color = AppColors.clay.withValues(alpha: 0.22);
    final goldFill = Paint()..color = AppColors.gold.withValues(alpha: 0.92);
    final fineLine = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.46)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.009
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final vein = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.005
      ..strokeCap = StrokeCap.round;

    switch (scene) {
      case BotanicalScene.welcome:
        _welcome(
          canvas,
          size,
          paper,
          sageFill,
          clayFill,
          fineLine,
          vein,
          goldFill,
        );
        break;
      case BotanicalScene.journal:
        _journal(
          canvas,
          size,
          paper,
          softSage,
          sageFill,
          fineLine,
          vein,
          goldFill,
        );
        break;
      case BotanicalScene.path:
        _path(
          canvas,
          size,
          paper,
          softSage,
          sageFill,
          clayFill,
          fineLine,
          vein,
          goldFill,
        );
        break;
      case BotanicalScene.companion:
        _companion(
          canvas,
          size,
          paper,
          softSage,
          sageFill,
          forestFill,
          fineLine,
          vein,
          goldFill,
        );
        break;
    }
  }

  void _welcome(
    Canvas canvas,
    Size size,
    Paint paper,
    Paint sageFill,
    Paint clayFill,
    Paint fineLine,
    Paint vein,
    Paint goldFill,
  ) {
    final arch = Rect.fromLTRB(
      size.width * 0.30,
      size.height * 0.12,
      size.width * 0.70,
      size.height * 0.92,
    );
    canvas.drawPath(_archPath(arch), paper);
    canvas.drawPath(_archPath(arch), fineLine);

    final inner = Rect.fromLTRB(
      size.width * 0.36,
      size.height * 0.24,
      size.width * 0.64,
      size.height * 0.92,
    );
    canvas.drawPath(_archPath(inner), fineLine);

    _sun(canvas, _p(size, 0.76, 0.19), size.width * 0.030, goldFill, fineLine);
    _sprig(
      canvas,
      size,
      start: _p(size, 0.15, 0.91),
      control1: _p(size, 0.27, 0.64),
      control2: _p(size, 0.24, 0.34),
      end: _p(size, 0.38, 0.25),
      leaves: 5,
      leafLength: size.width * 0.075,
      fill: sageFill,
      vein: vein,
      line: fineLine,
    );
    _sprig(
      canvas,
      size,
      start: _p(size, 0.87, 0.92),
      control1: _p(size, 0.80, 0.70),
      control2: _p(size, 0.86, 0.50),
      end: _p(size, 0.68, 0.38),
      leaves: 3,
      leafLength: size.width * 0.065,
      fill: clayFill,
      vein: vein,
      line: fineLine,
      flip: true,
    );
    canvas.drawCircle(_p(size, 0.50, 0.84), size.width * 0.017, goldFill);
    _seeds(canvas, size);
  }

  void _journal(
    Canvas canvas,
    Size size,
    Paint paper,
    Paint softSage,
    Paint sageFill,
    Paint fineLine,
    Paint vein,
    Paint goldFill,
  ) {
    final arch = Rect.fromLTRB(
      size.width * 0.29,
      size.height * 0.08,
      size.width * 0.71,
      size.height * 0.70,
    );
    canvas.drawPath(_archPath(arch), softSage);
    canvas.drawPath(_archPath(arch), fineLine);
    _sun(canvas, _p(size, 0.79, 0.17), size.width * 0.030, goldFill, fineLine);

    final leftPage = Path()
      ..moveTo(size.width * 0.15, size.height * 0.67)
      ..cubicTo(
        size.width * 0.27,
        size.height * 0.61,
        size.width * 0.39,
        size.height * 0.61,
        size.width * 0.50,
        size.height * 0.68,
      )
      ..lineTo(size.width * 0.50, size.height * 0.90)
      ..cubicTo(
        size.width * 0.39,
        size.height * 0.83,
        size.width * 0.27,
        size.height * 0.83,
        size.width * 0.15,
        size.height * 0.90,
      )
      ..close();
    final rightPage = Path()
      ..moveTo(size.width * 0.50, size.height * 0.68)
      ..cubicTo(
        size.width * 0.61,
        size.height * 0.61,
        size.width * 0.73,
        size.height * 0.61,
        size.width * 0.85,
        size.height * 0.67,
      )
      ..lineTo(size.width * 0.85, size.height * 0.90)
      ..cubicTo(
        size.width * 0.73,
        size.height * 0.83,
        size.width * 0.61,
        size.height * 0.83,
        size.width * 0.50,
        size.height * 0.90,
      )
      ..close();

    canvas.drawPath(leftPage, paper);
    canvas.drawPath(rightPage, paper);
    canvas.drawPath(leftPage, fineLine);
    canvas.drawPath(rightPage, fineLine);

    for (var index = 0; index < 3; index++) {
      final y = size.height * (0.73 + index * 0.045);
      canvas.drawLine(
        Offset(size.width * 0.22, y),
        Offset(size.width * 0.43, y),
        vein,
      );
      canvas.drawLine(
        Offset(size.width * 0.57, y),
        Offset(size.width * 0.78, y),
        vein,
      );
    }

    _sprig(
      canvas,
      size,
      start: _p(size, 0.50, 0.69),
      control1: _p(size, 0.55, 0.58),
      control2: _p(size, 0.48, 0.45),
      end: _p(size, 0.57, 0.27),
      leaves: 4,
      leafLength: size.width * 0.068,
      fill: sageFill,
      vein: vein,
      line: fineLine,
    );
    canvas.drawCircle(_p(size, 0.50, 0.69), size.width * 0.014, goldFill);
  }

  void _path(
    Canvas canvas,
    Size size,
    Paint paper,
    Paint softSage,
    Paint sageFill,
    Paint clayFill,
    Paint fineLine,
    Paint vein,
    Paint goldFill,
  ) {
    final arch = Rect.fromLTRB(
      size.width * 0.45,
      size.height * 0.09,
      size.width * 0.83,
      size.height * 0.76,
    );
    canvas.drawPath(_archPath(arch), paper);
    canvas.drawPath(_archPath(arch), fineLine);
    _sun(canvas, _p(size, 0.20, 0.18), size.width * 0.032, goldFill, fineLine);

    final stones = <Offset>[
      _p(size, 0.17, 0.87),
      _p(size, 0.30, 0.74),
      _p(size, 0.42, 0.62),
      _p(size, 0.53, 0.51),
    ];
    for (var index = 0; index < stones.length; index++) {
      final stone = stones[index];
      final width = size.width * (0.16 - index * 0.012);
      final rect = Rect.fromCenter(
        center: stone,
        width: width,
        height: size.height * 0.055,
      );
      canvas.drawOval(rect, index.isEven ? sageFill : softSage);
      canvas.drawOval(rect, fineLine);
    }

    final trail = Path()
      ..moveTo(size.width * 0.13, size.height * 0.93)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.82,
        size.width * 0.38,
        size.height * 0.68,
        size.width * 0.49,
        size.height * 0.57,
      );
    _dottedPath(canvas, trail, goldFill);

    _sprig(
      canvas,
      size,
      start: _p(size, 0.08, 0.93),
      control1: _p(size, 0.12, 0.75),
      control2: _p(size, 0.08, 0.54),
      end: _p(size, 0.19, 0.39),
      leaves: 4,
      leafLength: size.width * 0.060,
      fill: clayFill,
      vein: vein,
      line: fineLine,
    );
    _sprig(
      canvas,
      size,
      start: _p(size, 0.91, 0.92),
      control1: _p(size, 0.86, 0.81),
      control2: _p(size, 0.91, 0.68),
      end: _p(size, 0.84, 0.59),
      leaves: 3,
      leafLength: size.width * 0.055,
      fill: sageFill,
      vein: vein,
      line: fineLine,
      flip: true,
    );
  }

  void _companion(
    Canvas canvas,
    Size size,
    Paint paper,
    Paint softSage,
    Paint sageFill,
    Paint forestFill,
    Paint fineLine,
    Paint vein,
    Paint goldFill,
  ) {
    _sun(canvas, _p(size, 0.80, 0.17), size.width * 0.028, goldFill, fineLine);

    final leftBubble = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.10,
        size.height * 0.18,
        size.width * 0.48,
        size.height * 0.35,
      ),
      Radius.circular(size.width * 0.10),
    );
    canvas.drawRRect(leftBubble, softSage);
    canvas.drawRRect(leftBubble, fineLine);
    final leftTail = Path()
      ..moveTo(size.width * 0.24, size.height * 0.52)
      ..lineTo(size.width * 0.20, size.height * 0.62)
      ..lineTo(size.width * 0.34, size.height * 0.53)
      ..close();
    canvas.drawPath(leftTail, softSage);
    canvas.drawPath(leftTail, fineLine);

    for (var index = 0; index < 3; index++) {
      canvas.drawCircle(
        Offset(size.width * (0.22 + index * 0.09), size.height * 0.355),
        size.width * 0.013,
        forestFill,
      );
    }

    final rightBubble = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.40,
        size.height * 0.49,
        size.width * 0.47,
        size.height * 0.33,
      ),
      Radius.circular(size.width * 0.10),
    );
    canvas.drawRRect(rightBubble, paper);
    canvas.drawRRect(rightBubble, fineLine);
    final rightTail = Path()
      ..moveTo(size.width * 0.76, size.height * 0.81)
      ..lineTo(size.width * 0.82, size.height * 0.91)
      ..lineTo(size.width * 0.67, size.height * 0.82)
      ..close();
    canvas.drawPath(rightTail, paper);
    canvas.drawPath(rightTail, fineLine);

    _sprig(
      canvas,
      size,
      start: _p(size, 0.53, 0.76),
      control1: _p(size, 0.58, 0.69),
      control2: _p(size, 0.55, 0.61),
      end: _p(size, 0.65, 0.55),
      leaves: 3,
      leafLength: size.width * 0.055,
      fill: sageFill,
      vein: vein,
      line: fineLine,
    );
    canvas.drawCircle(_p(size, 0.72, 0.70), size.width * 0.013, goldFill);
  }

  void _seeds(Canvas canvas, Size size) {
    final seed = Paint()
      ..color = AppColors.forest.withValues(alpha: 0.26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.006;
    for (final point in <Offset>[
      _p(size, 0.22, 0.19),
      _p(size, 0.82, 0.45),
      _p(size, 0.16, 0.62),
      _p(size, 0.72, 0.78),
    ]) {
      canvas.drawCircle(point, size.width * 0.007, seed);
    }
  }

  void _sun(
    Canvas canvas,
    Offset center,
    double radius,
    Paint fill,
    Paint line,
  ) {
    final glowRect = Rect.fromCircle(center: center, radius: radius * 2.6);
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.gold.withValues(alpha: 0.24),
          AppColors.gold.withValues(alpha: 0),
        ],
      ).createShader(glowRect);
    canvas.drawCircle(center, radius * 2.6, glow);
    canvas.drawCircle(center, radius, fill);
    for (var index = 0; index < 8; index++) {
      final angle = index * math.pi / 4;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * (radius * 1.35),
        center + direction * (radius * 1.65),
        line,
      );
    }
  }

  void _sprig(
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
      final t = 0.16 + 0.70 * (index / (leaves + 1));
      final point = _cubic(start, control1, control2, end, t);
      final ahead = _cubic(start, control1, control2, end, t + 0.012);
      final tangent = ahead - point;
      final baseAngle = math.atan2(tangent.dy, tangent.dx);
      final side = (index.isEven ? 1 : -1) * (flip ? -1 : 1);
      _leaf(
        canvas,
        point,
        leafLength * (0.78 + 0.22 * math.sin(index * 1.7)),
        baseAngle + side * math.pi * 0.56,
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
      height: length * 0.36,
    );
    canvas.drawOval(rect, fill);
    canvas.drawLine(Offset.zero, Offset(length * 0.9, 0), vein);
    canvas.restore();
  }

  void _dottedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      final distance = metric.length;
      var offset = 0.0;
      while (offset < distance) {
        final tangent = metric.getTangentForOffset(offset);
        if (tangent != null) {
          canvas.drawCircle(tangent.position, 1.4, paint);
        }
        offset += 8;
      }
    }
  }

  Offset _p(Size size, double x, double y) {
    return Offset(size.width * x, size.height * y);
  }

  Offset _cubic(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
    final u = 1 - t;
    return p0 * (u * u * u) +
        p1 * (3 * u * u * t) +
        p2 * (3 * u * t * t) +
        p3 * (t * t * t);
  }

  Path _archPath(Rect rect) {
    final radius = rect.width / 2;
    return Path()
      ..moveTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top + radius)
      ..arcToPoint(
        Offset(rect.right, rect.top + radius),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..lineTo(rect.right, rect.bottom)
      ..close();
  }

  @override
  bool shouldRepaint(covariant _BotanicalPainter oldDelegate) {
    return oldDelegate.scene != scene;
  }
}

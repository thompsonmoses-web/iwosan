import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Locally painted illustration motifs used alongside the supplied assets.
///
/// The seedling keeps its one-shot feel by handing over to a still final frame
/// after its short four-second growth loop; reduced-motion users only ever see
/// that still.

/// A wide painted dawn for the Home page: a low sun, a translucent arch and
/// soft cloud banks in the same lavender, peach and gold language as the
/// welcome portal. It replaces the old olive-photo banner without adding an
/// image asset or a runtime animation.
class SunriseBanner extends StatelessWidget {
  const SunriseBanner({super.key, this.height = 104, this.semanticLabel});

  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final image = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.forestDeep.withValues(alpha: 0.09),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: const CustomPaint(painter: _DawnBannerPainter()),
        ),
      ),
    );

    if (semanticLabel != null) {
      return Semantics(image: true, label: semanticLabel, child: image);
    }
    return ExcludeSemantics(child: image);
  }
}

class _DawnBannerPainter extends CustomPainter {
  const _DawnBannerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()..shader = AppGradients.dawn.createShader(rect),
    );

    final sunCenter = Offset(size.width * 0.73, size.height * 0.34);
    final sunRadius = size.height * 0.30;
    final sunRect = Rect.fromCircle(center: sunCenter, radius: sunRadius);
    canvas.drawCircle(
      sunCenter,
      sunRadius * 2.1,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                AppColors.glowGold.withValues(alpha: 0.35),
                AppColors.glowGold.withValues(alpha: 0.10),
                AppColors.glowGold.withValues(alpha: 0),
              ],
              stops: const [0, 0.38, 1],
            ).createShader(
              Rect.fromCircle(center: sunCenter, radius: sunRadius * 2.1),
            ),
    );
    canvas.drawCircle(
      sunCenter,
      sunRadius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.28, -0.30),
          colors: [Color(0xFFFFF5DE), Color(0xFFF7CDA4)],
        ).createShader(sunRect),
    );

    _cloud(
      canvas,
      center: Offset(size.width * 0.22, size.height * 0.68),
      width: size.width * 0.48,
      height: size.height * 0.48,
      color: Colors.white.withValues(alpha: 0.54),
    );
    _cloud(
      canvas,
      center: Offset(size.width * 0.58, size.height * 0.84),
      width: size.width * 0.58,
      height: size.height * 0.40,
      color: AppColors.glowClay.withValues(alpha: 0.34),
    );
    _cloud(
      canvas,
      center: Offset(size.width * 0.94, size.height * 0.64),
      width: size.width * 0.42,
      height: size.height * 0.34,
      color: AppColors.glowSage.withValues(alpha: 0.24),
    );

    // A quiet arch anchors the left side of the composition.
    final arch = Rect.fromLTWH(
      size.width * 0.045,
      size.height * 0.14,
      size.height * 0.62,
      size.height * 1.15,
    );
    final radius = arch.width / 2;
    final path = Path()
      ..moveTo(arch.left, arch.bottom)
      ..lineTo(arch.left, arch.top + radius)
      ..arcTo(
        Rect.fromCircle(
          center: Offset(arch.center.dx, arch.top + radius),
          radius: radius,
        ),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(arch.right, arch.bottom);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.54),
    );

    final starRandom = math.Random(23);
    final starPaint = Paint();
    for (var index = 0; index < 14; index++) {
      starPaint.color = AppColors.gold.withValues(
        alpha: 0.14 + starRandom.nextDouble() * 0.22,
      );
      canvas.drawCircle(
        Offset(
          starRandom.nextDouble() * size.width,
          starRandom.nextDouble() * size.height * 0.46,
        ),
        0.7 + starRandom.nextDouble() * 1.2,
        starPaint,
      );
    }
  }

  void _cloud(
    Canvas canvas, {
    required Offset center,
    required double width,
    required double height,
    required Color color,
  }) {
    for (final offset in const [
      Offset(-0.26, 0.02),
      Offset(0.02, -0.04),
      Offset(0.30, 0.06),
    ]) {
      final rect = Rect.fromCenter(
        center: Offset(
          center.dx + width * offset.dx,
          center.dy + height * offset.dy,
        ),
        width: width * 0.52,
        height: height * 0.70,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
              .createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DawnBannerPainter oldDelegate) => false;
}

/// The seedling growth animation. It plays once through the nine supplied
/// frames, then rests on the final frame so it does not become another ambient
/// loop. A soft frame makes the supplied illustration feel like part of the
/// welcome composition rather than a loose image.
class SeedlingGrowth extends StatefulWidget {
  const SeedlingGrowth({
    super.key,
    this.width = 220,
    this.animate = true,
    this.fullBleed = false,
  });

  final double width;
  final bool animate;
  final bool fullBleed;

  @override
  State<SeedlingGrowth> createState() => _SeedlingGrowthState();
}

class _SeedlingGrowthState extends State<SeedlingGrowth> {
  static const _growthDuration = Duration(milliseconds: 4150);

  Timer? _timer;
  bool _started = false;
  bool _settled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      if (AppMotion.reduced(context) && !_settled) {
        _timer?.cancel();
        _settled = true;
      }
      return;
    }
    _started = true;
    if (!widget.animate || AppMotion.reduced(context)) {
      _settled = true;
      return;
    }
    _timer = Timer(_growthDuration, () {
      if (mounted) setState(() => _settled = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.width * 0.881;
    final asset = _settled
        ? 'assets/images/seedling_growth_final.png'
        : 'assets/images/seedling_growth.gif';
    if (widget.fullBleed) {
      return ExcludeSemantics(
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          alignment: const Alignment(0, 0.12),
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
        ),
      );
    }
    final image = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.paper.withValues(alpha: 0.72)),
        boxShadow: [
          BoxShadow(
            color: AppColors.forestDeep.withValues(alpha: 0.08),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          width: widget.width,
          height: height,
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
          ),
        ),
      ),
    );

    return ExcludeSemantics(child: image);
  }
}

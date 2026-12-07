import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// The breathing orb from the approved screen pack: a deep-green glow with
/// slow drifting leaves. The loop is deliberately gentle and only runs while
/// motion is allowed.
class BreathingOrb extends StatefulWidget {
  const BreathingOrb({
    super.key,
    required this.running,
    required this.complete,
    required this.reduceMotion,
    required this.scale,
    required this.scaleDuration,
    required this.phaseLabel,
    required this.count,
  });

  final bool running;
  final bool complete;
  final bool reduceMotion;
  final double scale;
  final Duration scaleDuration;
  final String phaseLabel;
  final String count;

  @override
  State<BreathingOrb> createState() => _BreathingOrbState();
}

class _BreathingOrbState extends State<BreathingOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reduceMotion) _drift.repeat();
  }

  @override
  void didUpdateWidget(covariant BreathingOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion && _drift.isAnimating) {
      _drift.stop();
    } else if (!widget.reduceMotion && !_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 286,
      height: 246,
      child: AnimatedBuilder(
        animation: _drift,
        builder: (context, _) {
          final t = _drift.value * math.pi * 2;
          return Stack(
            alignment: Alignment.center,
            children: [
              // A native sage-and-gold breathing ring, tuned from the owner's
              // glowing-ring reference. It follows the breathing scale at a
              // gentler amplitude and stays crisp on every screen density.
              AnimatedScale(
                scale: widget.reduceMotion ? 1 : 0.97 + 0.03 * widget.scale,
                duration: widget.reduceMotion
                    ? Duration.zero
                    : widget.scaleDuration,
                curve: Curves.easeInOut,
                child: const SizedBox(
                  width: 286,
                  height: 286,
                  child: CustomPaint(painter: _BreathingRingPainter()),
                ),
              ),
              // Thin orbit ring
              Container(
                width: 196,
                height: 196,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.sage.withValues(alpha: 0.22),
                  ),
                ),
              ),
              // Drifting leaves, positioned around the rim
              ...[
                (angle: 0.3, radius: 112.0, size: 13.0, speed: 0.18),
                (angle: 1.5, radius: 120.0, size: 10.0, speed: -0.13),
                (angle: 2.7, radius: 108.0, size: 15.0, speed: 0.16),
                (angle: 3.8, radius: 122.0, size: 9.0, speed: -0.11),
                (angle: 4.9, radius: 114.0, size: 12.0, speed: 0.14),
                (angle: 5.7, radius: 118.0, size: 8.0, speed: -0.17),
              ].map((leaf) {
                final a = leaf.angle + t * leaf.speed;
                final wobble = 5 * math.sin(t * 1.7 + leaf.angle);
                return Transform.translate(
                  offset: Offset(
                    math.cos(a) * (leaf.radius + wobble),
                    math.sin(a) * (leaf.radius * 0.82 + wobble),
                  ),
                  child: Transform.rotate(
                    angle: a + math.pi / 2 + 0.4 * math.sin(t + leaf.angle),
                    child: _Leaf(
                      size: leaf.size,
                      color: leaf.size > 12
                          ? AppColors.sage
                          : AppColors.sageLight,
                      opacity:
                          0.48 + 0.22 * math.sin(t * 1.3 + leaf.angle).abs(),
                    ),
                  ),
                );
              }),
              // The orb itself
              AnimatedScale(
                scale: widget.reduceMotion ? 1 : widget.scale,
                duration: widget.reduceMotion
                    ? Duration.zero
                    : widget.scaleDuration,
                curve: Curves.easeInOut,
                child: Container(
                  width: 154,
                  height: 154,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      center: Alignment(-0.34, -0.40),
                      radius: 0.95,
                      colors: [
                        Color(0xFF4C8A6A),
                        Color(0xFF2E6A50),
                        AppColors.forest,
                        AppColors.forestDeep,
                      ],
                      stops: [0.0, 0.38, 0.74, 1.0],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.forestDeep.withValues(alpha: 0.26),
                        blurRadius: 42,
                        offset: const Offset(0, 18),
                      ),
                      BoxShadow(
                        color: AppColors.forest.withValues(alpha: 0.18),
                        blurRadius: 70,
                        offset: const Offset(0, 26),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Soft top-left sheen
                      Positioned(
                        top: 22,
                        left: 34,
                        child: Container(
                          width: 48,
                          height: 28,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(40),
                            gradient: RadialGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.16),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.complete
                                ? 'Done'
                                : widget.running
                                ? widget.phaseLabel
                                : 'Ready',
                            style: AppTheme.sans(
                              12.5,
                              weight: FontWeight.w700,
                              color: AppColors.paper.withValues(alpha: 0.82),
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.count,
                            style: AppTheme.display(
                              42,
                              color: AppColors.paper,
                              height: 1,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A soft sage-and-gold ring around the breathing orb, inspired by the owner's
/// glowing-ring reference but painted natively so it stays crisp and on-palette.
class _BreathingRingPainter extends CustomPainter {
  const _BreathingRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * 0.39;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.sage.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13),
    );

    final ringShader = SweepGradient(
      transform: const GradientRotation(-math.pi / 2),
      colors: [
        AppColors.forest.withValues(alpha: 0.68),
        AppColors.sage,
        AppColors.gold.withValues(alpha: 0.88),
        AppColors.sage,
        AppColors.forest.withValues(alpha: 0.68),
      ],
      stops: const [0.0, 0.27, 0.5, 0.73, 1.0],
    ).createShader(rect);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ringShader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      center,
      radius - 10,
      Paint()
        ..color = AppColors.sageLight.withValues(alpha: 0.48)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final dot = Paint()..color = AppColors.gold.withValues(alpha: 0.72);
    for (final angle in const [-1.1, 0.45, 2.65]) {
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      canvas.drawCircle(point, 2.1, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _BreathingRingPainter oldDelegate) => false;
}

class _Leaf extends StatelessWidget {
  const _Leaf({required this.size, required this.color, required this.opacity});

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Container(
        width: size,
        height: size * 1.7,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(size),
            bottomRight: Radius.circular(size),
            topRight: Radius.circular(size * 0.18),
            bottomLeft: Radius.circular(size * 0.18),
          ),
        ),
      ),
    );
  }
}

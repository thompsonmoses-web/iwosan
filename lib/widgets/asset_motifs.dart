import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Owner-supplied illustration assets for the welcome and breathing surfaces.
///
/// These sit alongside the native [CustomPainter] motifs. The seedling keeps
/// its one-shot feel by handing over to a still final frame after its short
/// four-second growth loop; reduced-motion users only ever see that still.

/// A wide, softly cropped sunrise for the top of Home. The image carries the
/// olive branches, sun and hills; the card frame keeps it from feeling like a
/// loose photo.
class SunriseBanner extends StatelessWidget {
  const SunriseBanner({super.key, this.height = 104, this.semanticLabel});

  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final image = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.forestDeep.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: Image.asset(
            'assets/images/sunrise_olive.png',
            fit: BoxFit.cover,
            alignment: const Alignment(0, 0.16),
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );

    if (semanticLabel != null) {
      return Semantics(image: true, label: semanticLabel, child: image);
    }
    return ExcludeSemantics(child: image);
  }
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

import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// A one-shot entrance for new content. Existing children keep their state, so
/// this is safe to use inside lists that append rather than rebuild.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.offset = const Offset(0, 0.025),
    this.duration = AppMotion.standard,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Offset offset;
  final Duration duration;
  final Duration delay;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  Timer? _delayTimer;
  bool _scheduled = false;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(parent: _controller, curve: AppMotion.ease);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    _scheduled = true;
    _reduced = AppMotion.reduced(context);
    if (_reduced) {
      _controller.value = 1;
      return;
    }

    void start() {
      if (mounted) _controller.forward();
    }

    if (widget.delay == Duration.zero) {
      start();
    } else {
      _delayTimer = Timer(widget.delay, start);
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduced) return widget.child;

    return AnimatedBuilder(
      animation: _animation,
      child: widget.child,
      builder: (context, child) {
        final value = _animation.value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              widget.offset.dx * (1 - value),
              widget.offset.dy * (1 - value),
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// A small, animated typing cue for the local companion.
class TypingDots extends StatefulWidget {
  const TypingDots({super.key, this.color = AppColors.forestDeep});

  final Color color;

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < 3; index++) ...[
            if (index > 0) const SizedBox(width: 3),
            _dot(0.55),
          ],
        ],
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < 3; index++) ...[
              if (index > 0) const SizedBox(width: 3),
              _dot(_pulse(index)),
            ],
          ],
        );
      },
    );
  }

  double _pulse(int index) {
    final phase = (_controller.value + index * 0.18) % 1.0;
    return 1 - (phase * 2 - 1).abs();
  }

  Widget _dot(double pulse) {
    return Transform.translate(
      offset: Offset(0, -2 * pulse),
      child: Opacity(
        opacity: 0.28 + 0.72 * pulse,
        child: Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

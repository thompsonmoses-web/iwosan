import 'package:flutter/material.dart';

import '../core/theme.dart';

class SoftCard extends StatefulWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color = AppColors.paper,
    this.gradient,
    this.borderColor = AppColors.line,
    this.radius = 22,
    this.onTap,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Gradient? gradient;
  final Color borderColor;
  final double radius;
  final VoidCallback? onTap;
  final bool shadow;

  @override
  State<SoftCard> createState() => _SoftCardState();
}

class _SoftCardState extends State<SoftCard> {
  bool _hovered = false;
  bool _pressed = false;

  bool get _interactive => widget.onTap != null;

  void _setHovered(bool value) {
    if (!_interactive || _hovered == value) return;
    setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (!_interactive || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final lifted = _interactive && _hovered;
    final border = lifted && widget.borderColor != Colors.transparent
        ? Color.lerp(widget.borderColor, AppColors.sage, 0.32)!
        : widget.borderColor;

    final surfaceGradient =
        widget.gradient ??
        (ThemeData.estimateBrightnessForColor(widget.color) == Brightness.light
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(widget.color, Colors.white, 0.20)!,
                  widget.color,
                  Color.lerp(widget.color, AppColors.cream, 0.12)!,
                ],
                stops: const [0.0, 0.55, 1.0],
              )
            : null);

    final decoration = BoxDecoration(
      color: surfaceGradient == null ? widget.color : null,
      gradient: surfaceGradient,
      borderRadius: BorderRadius.circular(widget.radius),
      border: Border.all(color: border),
      boxShadow: widget.shadow
          ? [
              BoxShadow(
                color: AppColors.forestDeep.withValues(
                  alpha: lifted ? 0.06 : 0.035,
                ),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
              BoxShadow(
                color: AppColors.forestDeep.withValues(
                  alpha: lifted ? 0.11 : 0.06,
                ),
                blurRadius: lifted ? 38 : 28,
                offset: Offset(0, lifted ? 18 : 13),
              ),
              BoxShadow(
                color: AppColors.gold.withValues(alpha: lifted ? 0.035 : 0.02),
                blurRadius: lifted ? 46 : 38,
                offset: Offset(0, lifted ? 20 : 16),
              ),
            ]
          : null,
    );

    final content = ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius - 1),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 18,
            right: 18,
            height: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0),
                    Colors.white.withValues(alpha: 0.55),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Padding(padding: widget.padding, child: widget.child),
        ],
      ),
    );
    final card = AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.standard),
      curve: AppMotion.ease,
      decoration: decoration,
      child: _interactive
          ? Material(
              type: MaterialType.transparency,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(widget.radius),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.onTap,
                onHighlightChanged: _setPressed,
                splashColor: AppColors.sage.withValues(alpha: 0.13),
                highlightColor: AppColors.sage.withValues(alpha: 0.06),
                hoverColor: Colors.transparent,
                child: content,
              ),
            )
          : content,
    );

    if (!_interactive) return card;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _setHovered(true),
      onExit: (_) {
        _setHovered(false);
        _setPressed(false);
      },
      child: AnimatedScale(
        scale: _pressed
            ? 0.994
            : lifted
            ? 1.002
            : 1,
        duration: AppMotion.of(context, AppMotion.quick),
        curve: AppMotion.ease,
        child: card,
      ),
    );
  }
}

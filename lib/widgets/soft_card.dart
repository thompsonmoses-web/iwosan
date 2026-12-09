import 'package:flutter/material.dart';

import '../core/theme.dart';

class SoftCard extends StatefulWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = AppColors.glass,
    this.gradient,
    this.borderColor = AppColors.line,
    this.radius = 22,
    this.onTap,
    this.shadow = false,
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

    final decoration = BoxDecoration(
      color: widget.gradient == null ? widget.color : null,
      gradient: widget.gradient,
      borderRadius: BorderRadius.circular(widget.radius),
      border: Border.all(color: border),
      boxShadow: [
        BoxShadow(
          color: AppColors.forestDeep.withValues(
            alpha: lifted
                ? 0.10
                : widget.shadow
                ? 0.075
                : 0.045,
          ),
          blurRadius: lifted
              ? 30
              : widget.shadow
              ? 24
              : 18,
          offset: Offset(
            0,
            lifted
                ? 14
                : widget.shadow
                ? 11
                : 8,
          ),
        ),
      ],
    );

    final content = Padding(padding: widget.padding, child: widget.child);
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
          : Material(type: MaterialType.transparency, child: content),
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

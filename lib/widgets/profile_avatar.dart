import 'package:flutter/material.dart';

import '../core/theme.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.initial,
    this.size = 44,
    this.background = AppColors.forest,
    this.foreground = AppColors.paper,
    this.showRing = false,
  });

  final String initial;
  final double size;
  final Color background;
  final Color foreground;
  final bool showRing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            background,
            Color.lerp(background, AppColors.forestDeep, 0.30)!,
          ],
        ),
        shape: BoxShape.circle,
        border: showRing
            ? Border.all(
                color: AppColors.gold.withValues(alpha: 0.55),
                width: 2,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: background.withValues(alpha: 0.20),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        initial,
        style: AppTheme.display(
          size * 0.42,
          color: foreground,
          height: 1,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

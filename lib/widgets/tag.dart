import 'package:flutter/material.dart';

import '../core/theme.dart';

class Tag extends StatelessWidget {
  const Tag({
    super.key,
    required this.text,
    this.color = AppColors.clay,
    this.background = AppColors.claySoft,
    this.icon,
  });

  final String text;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Wrap(
        spacing: icon != null ? 4 : 0,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (icon != null) Icon(icon, size: 10, color: color),
          Text(
            text.toUpperCase(),
            style: AppTheme.sans(
              8.5,
              weight: FontWeight.w800,
              color: color,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../core/theme.dart';

class SafetyNote extends StatelessWidget {
  const SafetyNote({
    super.key,
    required this.text,
    this.icon = Icons.shield_outlined,
    this.compact = false,
    this.color = AppColors.sageSoft,
    this.iconColor = AppColors.forest,
  });

  final String text;
  final IconData icon;
  final bool compact;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 14,
        vertical: compact ? 10 : 13,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: compact ? 15 : 17, color: iconColor),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: Text(
              text,
              style: AppTheme.sans(
                compact ? 11.5 : 12.5,
                color: AppColors.forestDeep,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

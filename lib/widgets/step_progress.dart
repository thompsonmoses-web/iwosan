import 'package:flutter/material.dart';

import '../core/theme.dart';

class StepProgress extends StatelessWidget {
  const StepProgress({
    super.key,
    required this.step,
    required this.total,
    this.trackColor = AppColors.line,
  });

  final int step;
  final int total;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < total; index++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.standard),
              curve: AppMotion.ease,
              height: 3,
              decoration: BoxDecoration(
                color: index < step
                    ? AppColors.forest
                    : index == step
                    ? AppColors.forest.withValues(alpha: 0.42)
                    : trackColor,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          if (index != total - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

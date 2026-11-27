import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/daily_loop.dart';
import '../../widgets/daily_loop_cards.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';

Future<void> showMoodTrendSheet(
  BuildContext context,
  List<DailyCheckIn> checkIns,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 720),
    builder: (context) {
      var days = 7;
      return StatefulBuilder(
        builder: (context, setState) {
          final entries = checkInsInLastDays(checkIns, days);
          final average = averageMood(entries);
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'YOUR MOOD, GENTLY',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Close',
                        icon: const Icon(Icons.close_rounded, size: 19),
                      ),
                    ],
                  ),
                  Text(
                    'A picture,\nnot a verdict.',
                    style: AppTheme.display(
                      32,
                      height: 1.05,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'These are your own check-ins. There is no clinical score '
                    'here, and a missing day is not a failure.',
                    style: AppTheme.sans(
                      13,
                      color: AppColors.body,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final range in const [7, 30])
                        _RangePill(
                          label: '$range days',
                          selected: days == range,
                          onTap: () => setState(() => days = range),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SoftCard(
                    color: AppColors.cream,
                    borderColor: AppColors.line,
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Last $days days',
                                style: AppTheme.sans(
                                  12.5,
                                  weight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            Text(
                              entries.isEmpty
                                  ? 'No check-ins yet'
                                  : '${entries.length} day${entries.length == 1 ? '' : 's'} noticed',
                              style: AppTheme.sans(
                                10.5,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        MoodBars(checkIns: entries, days: days),
                        if (average != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Average mood ${average.toStringAsFixed(1)} of 5',
                            style: AppTheme.sans(
                              11.5,
                              weight: FontWeight.w700,
                              color: AppColors.forestDeep,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    trendInsight(entries),
                    style: AppTheme.sans(
                      13,
                      color: AppColors.body,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SafetyNote(
                    text:
                        'In this build your check-ins stay on this device. They '
                        'are included in your private export and removed when '
                        'you delete your data.',
                    icon: Icons.shield_outlined,
                    compact: true,
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _RangePill extends StatelessWidget {
  const _RangePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.quick),
            curve: AppMotion.ease,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? AppColors.forest : AppColors.paper,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: selected ? AppColors.forest : AppColors.line,
              ),
            ),
            child: Text(
              label,
              style: AppTheme.sans(
                12,
                weight: FontWeight.w700,
                color: selected ? AppColors.paper : AppColors.forest,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

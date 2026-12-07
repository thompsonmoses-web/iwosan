import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';

class IntakeStepHeader extends StatelessWidget {
  const IntakeStepHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(eyebrow),
        const SizedBox(height: 10),
        Text(
          title,
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 610),
          child: Text(
            subtitle,
            style: AppTheme.sans(14, color: AppColors.body, height: 1.6),
          ),
        ),
      ],
    );
  }
}

class IntakeStepActions extends StatelessWidget {
  const IntakeStepActions({
    super.key,
    required this.label,
    required this.onPressed,
    this.onBack,
    this.busy = false,
    this.icon = Icons.arrow_forward_rounded,
    this.note,
  });

  final String label;
  final VoidCallback? onPressed;
  final VoidCallback? onBack;
  final bool busy;
  final IconData icon;
  final Widget? note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (note != null) ...[note!, const SizedBox(height: 16)],
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 440;
            final back = onBack == null
                ? null
                : OutlinedButton(
                    onPressed: busy ? null : onBack,
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(compact ? double.infinity : 54, 54),
                      foregroundColor: AppColors.forest,
                      side: const BorderSide(color: AppColors.line),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: compact
                        ? const Text('Back')
                        : const Icon(Icons.arrow_back_rounded, size: 18),
                  );

            final next = FilledButton(
              onPressed: busy ? null : onPressed,
              child: busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.paper,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(label, textAlign: TextAlign.center),
                        ),
                        const SizedBox(width: 8),
                        Icon(icon, size: 18),
                      ],
                    ),
            );

            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  next,
                  if (back != null) ...[const SizedBox(height: 8), back],
                ],
              );
            }

            return Row(
              children: [
                if (back != null) ...[back, const SizedBox(width: 10)],
                Expanded(child: next),
              ],
            );
          },
        ),
      ],
    );
  }
}

class IntakeChoiceCard extends StatelessWidget {
  const IntakeChoiceCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.description,
    this.icon,
    this.tag,
    this.danger = false,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final String? tag;
  final bool selected;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = danger ? AppColors.danger : AppColors.forest;
    final fill = selected
        ? (danger ? AppColors.dangerSoft : AppColors.sageSoft)
        : AppColors.paper;
    final borderColor = selected
        ? accent
        : danger
        ? AppColors.danger.withValues(alpha: 0.28)
        : AppColors.line;

    return Semantics(
      button: true,
      selected: selected,
      label: description == null ? title : '$title. $description',
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: selected ? 1.6 : 1),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 14, 12, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (icon != null) ...[
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: danger
                            ? AppColors.dangerSoft
                            : selected
                            ? accent.withValues(alpha: 0.12)
                            : AppColors.sageSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        size: 18,
                        color: danger
                            ? AppColors.danger
                            : selected
                            ? accent
                            : AppColors.body,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: AppTheme.sans(
                                  13.5,
                                  weight: FontWeight.w700,
                                  color: danger
                                      ? AppColors.danger
                                      : AppColors.ink,
                                ),
                              ),
                            ),
                            if (tag != null) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.claySoft,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  tag!.toUpperCase(),
                                  style: AppTheme.sans(
                                    8,
                                    weight: FontWeight.w800,
                                    color: AppColors.clay,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (description != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            description!,
                            style: AppTheme.sans(
                              11.5,
                              color: AppColors.body,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 20,
                    height: 20,
                    margin: const EdgeInsets.only(top: 1),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? accent : Colors.transparent,
                      border: Border.all(
                        color: selected ? accent : AppColors.muted,
                        width: 1.4,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: AppColors.paper,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class IntakePill extends StatelessWidget {
  const IntakePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? AppColors.forest : AppColors.paper,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: selected ? AppColors.forest : AppColors.line,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  const Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: AppColors.paper,
                  ),
                  const SizedBox(width: 6),
                ] else if (icon != null) ...[
                  Icon(icon, size: 14, color: AppColors.body),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: AppTheme.sans(
                      12.5,
                      weight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: selected ? AppColors.paper : AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ScaleQuestion extends StatelessWidget {
  const ScaleQuestion({
    super.key,
    required this.number,
    required this.question,
    required this.value,
    required this.onChanged,
    this.note,
    this.noteAction,
  });

  static const optionLabels = [
    'Not at all',
    'Several days',
    'Half the days',
    'Nearly daily',
  ];

  final int number;
  final String question;
  final int? value;
  final ValueChanged<int> onChanged;
  final Widget? note;
  final Widget? noteAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: value == null ? AppColors.sageSoft : AppColors.forest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$number',
                  style: AppTheme.sans(
                    10,
                    weight: FontWeight.w800,
                    color: value == null ? AppColors.forest : AppColors.paper,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  question,
                  style: AppTheme.sans(
                    13,
                    weight: FontWeight.w600,
                    color: AppColors.ink,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns = constraints.maxWidth < 520;
              final width = twoColumns
                  ? (constraints.maxWidth - 6) / 2
                  : (constraints.maxWidth - 18) / 4;
              return Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var index = 0; index < optionLabels.length; index++)
                    SizedBox(
                      width: width,
                      child: _ScaleOption(
                        label: optionLabels[index],
                        selected: value == index,
                        onTap: () => onChanged(index),
                        semanticsLabel:
                            'Question $number: $question. '
                            '${optionLabels[index]}',
                      ),
                    ),
                ],
              );
            },
          ),
          if (note != null) ...[const SizedBox(height: 10), note!],
          if (noteAction != null) ...[
            const SizedBox(height: 4),
            Align(alignment: Alignment.centerLeft, child: noteAction),
          ],
        ],
      ),
    );
  }
}

class _ScaleOption extends StatelessWidget {
  const _ScaleOption({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.semanticsLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.quick),
            curve: AppMotion.ease,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.forest : AppColors.sageSoft,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? AppColors.forest
                    : AppColors.sage.withValues(alpha: 0.22),
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTheme.sans(
                10.5,
                weight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.paper : AppColors.forestDeep,
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class IntakeNote extends StatelessWidget {
  const IntakeNote({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.tone = IntakeNoteTone.neutral,
  });

  final String text;
  final IconData icon;
  final IntakeNoteTone tone;

  @override
  Widget build(BuildContext context) {
    if (tone == IntakeNoteTone.support) {
      return SafetyNote(text: text, icon: icon);
    }
    final danger = tone == IntakeNoteTone.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: danger ? AppColors.dangerSoft : AppColors.sageSoft,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 15,
            color: danger ? AppColors.danger : AppColors.forest,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: AppTheme.sans(
                11.5,
                color: danger ? AppColors.danger : AppColors.forestDeep,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum IntakeNoteTone { neutral, support, danger }

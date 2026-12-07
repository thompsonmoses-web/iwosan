import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/consent_record.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import 'consent_document_sheet.dart';

class ConsentStep extends StatelessWidget {
  const ConsentStep({
    super.key,
    required this.selected,
    required this.onToggle,
    required this.onContinue,
    this.busy = false,
  });

  final Set<ConsentType> selected;
  final ValueChanged<ConsentType> onToggle;
  final VoidCallback onContinue;
  final bool busy;

  bool get _ready => ConsentType.values
      .where((type) => type.isRequired)
      .every(selected.contains);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Your agreements'),
        const SizedBox(height: 14),
        Text(
          'A few clear\nagreements.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 16),
        Text(
          'You’re in control of what you share. These are the promises we make '
          'before you start — written to be read, not skimmed past.',
          style: AppTheme.sans(15, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 24),
        for (final type in ConsentType.values) ...[
          _ConsentTile(
            type: type,
            selected: selected.contains(type),
            onToggle: () => onToggle(type),
          ),
          if (type != ConsentType.values.last) const SizedBox(height: 10),
        ],
        const SizedBox(height: 20),
        const SafetyNote(
          text:
              'You can withdraw any consent later in You → Privacy. '
              'Research is always optional and off by default.',
          icon: Icons.tune_rounded,
        ),
        const SizedBox(height: 24),
        GradientButton(
          label: 'Create my private space',
          onPressed: _ready && !busy ? onContinue : null,
          loading: busy,
          icon: Icons.arrow_forward_rounded,
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            'You’re confirming that you are 18 or older.',
            style: AppTheme.sans(11.5, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}

class _ConsentTile extends StatelessWidget {
  const _ConsentTile({
    required this.type,
    required this.selected,
    required this.onToggle,
  });

  final ConsentType type;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.quick),
      curve: AppMotion.ease,
      decoration: BoxDecoration(
        color: selected ? AppColors.forestSoft : AppColors.paper,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? AppColors.forest : AppColors.line,
          width: selected ? 1.2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 10, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: selected,
                  onChanged: (_) => onToggle(),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              type.title,
                              style: AppTheme.sans(
                                13.5,
                                weight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _Tag(required: type.isRequired),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        type.summary,
                        style: AppTheme.sans(
                          12,
                          color: AppColors.body,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 2),
                TextButton(
                  onPressed: () => showConsentDocument(context, type),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(42, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Read'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.required});

  final bool required;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: required ? AppColors.claySoft : AppColors.sageSoft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        required ? 'Required' : 'Optional',
        style: AppTheme.sans(
          9.5,
          weight: FontWeight.w700,
          color: required ? AppColors.clay : AppColors.forest,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

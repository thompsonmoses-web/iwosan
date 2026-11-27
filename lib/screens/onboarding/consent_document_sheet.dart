import 'package:flutter/material.dart';

import '../../core/app_info.dart';
import '../../core/theme.dart';
import '../../models/consent_record.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';

Future<void> showConsentDocument(BuildContext context, ConsentType type) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.paper,
    builder: (context) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 28),
            children: [
              SectionLabel('Consent · v${AppInfo.consentVersion}'),
              const SizedBox(height: 12),
              Text(type.title, style: AppTheme.display(30, height: 1.05)),
              const SizedBox(height: 10),
              Text(
                type.summary,
                style: AppTheme.sans(14, color: AppColors.body, height: 1.55),
              ),
              const SizedBox(height: 20),
              for (final section in _sectionsFor(type)) ...[
                _ConsentSection(title: section.$1, body: section.$2),
                const SizedBox(height: 18),
              ],
              if (type == ConsentType.privacy ||
                  type == ConsentType.research) ...[
                const SafetyNote(
                  text:
                      'This foundation build stores your profile on this '
                      'device only. Nothing leaves the device.',
                  icon: Icons.devices_outlined,
                ),
                const SizedBox(height: 18),
              ],
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    },
  );
}

class _ConsentSection extends StatelessWidget {
  const _ConsentSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.sans(
            13.5,
            weight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          body,
          style: AppTheme.sans(13, color: AppColors.body, height: 1.6),
        ),
      ],
    );
  }
}

List<(String, String)> _sectionsFor(ConsentType type) {
  return switch (type) {
    ConsentType.terms => const [
      (
        'Who can use Ìwòsàn',
        'You must be 18 or older. The product is a self-guided wellness '
            'companion, not a replacement for professional care.',
      ),
      (
        'What you agree to',
        'Use the space honestly and respectfully. Do not use it to harm '
            'yourself or anyone else, and do not attempt to break its safety '
            'boundaries.',
      ),
      (
        'What we promise',
        'Plain language, strong privacy defaults, and a clear way to leave. '
            'We will not sell your data or make clinical claims we cannot '
            'support.',
      ),
      (
        'Ending access',
        'You can delete your profile and local data at any time from the '
            'You tab.',
      ),
    ],
    ConsentType.privacy => const [
      (
        'What we collect',
        'A pseudonym, your consent choices, and the answers you choose to '
            'share. Your real name is never required.',
      ),
      (
        'How it is used',
        'To build your Wellness Map, personalise your path, and keep the '
            'safety surfaces working. Analytics and research are off by '
            'default.',
      ),
      (
        'Storage and security',
        'In this build, everything stays in local storage on your device. '
            'The production design adds encryption in transit and at rest, '
            'field-level journal encryption, and Nigerian data residency.',
      ),
      (
        'Your controls',
        'You can withdraw consent, export your data, or delete your profile '
            'from the You tab. Deletion is immediate in this build.',
      ),
    ],
    ConsentType.wellness => const [
      (
        'What Ìwòsàn is',
        'A structured wellness companion with self-guided tools, a bounded '
            'AI companion, peer support and human escalation.',
      ),
      (
        'What it is not',
        'It is not a therapist, a diagnosis engine, a crisis service, or a '
            'source of medication or legal advice. It does not replace '
            'emergency care.',
      ),
      (
        'If you are in danger',
        'Call 112 or go to the nearest emergency department. The crisis '
            'screen is always available and does not depend on AI.',
      ),
      (
        'Your outcomes',
        'Wellness scores are a way to notice change, not a label. Only a '
            'qualified clinician can diagnose a mental health condition.',
      ),
    ],
    ConsentType.research => const [
      (
        'Optional and off by default',
        'Research consent is never required to use Ìwòsàn. The product '
            'works the same either way.',
      ),
      (
        'What would be shared',
        'De-identified wellness scores, track, and broad outcome patterns. '
            'Never your pseudonym, journals, chat text, or crisis history.',
      ),
      (
        'Withdrawal',
        'You can withdraw at any time. Data already included in an '
            'aggregated report cannot be removed, but no new data would be '
            'used.',
      ),
    ],
  };
}

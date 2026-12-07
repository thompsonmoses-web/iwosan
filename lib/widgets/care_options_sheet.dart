import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'safety_note.dart';
import 'soft_card.dart';
import 'tag.dart';

/// A visual, explicitly gated human-care surface.
///
/// This is deliberately not a booking flow. Video therapy is a clinical service
/// and cannot be opened until the partner, vendor, consent and safety gates in
/// `VIDEO_THERAPY_SPEC.md` are signed.
Future<void> showCareOptionsSheet(
  BuildContext context, {
  required VoidCallback onOpenSupport,
  required VoidCallback onOpenTherapistSpace,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CareOptionsSheet(
      onOpenSupport: onOpenSupport,
      onOpenTherapistSpace: onOpenTherapistSpace,
    ),
  );
}

class _CareOptionsSheet extends StatelessWidget {
  const _CareOptionsSheet({
    required this.onOpenSupport,
    required this.onOpenTherapistSpace,
  });

  final VoidCallback onOpenSupport;
  final VoidCallback onOpenTherapistSpace;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Container(
      constraints: BoxConstraints(maxHeight: height * 0.92),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.sageSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_border_rounded,
                      size: 17,
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Care options',
                      style: AppTheme.sans(
                        13,
                        weight: FontWeight.w700,
                        color: AppColors.ink,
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
              const SizedBox(height: 18),
              Text(
                'Practice is the daily work.\nCare is the human layer.',
                style: AppTheme.display(28, height: 1.05, letterSpacing: -0.7),
              ),
              const SizedBox(height: 10),
              Text(
                'Ìwòsàn can hold a small practice without pretending to be a '
                'therapist. When human care is needed, it should be clear what '
                'is available now and what is still being built.',
                style: AppTheme.sans(13, color: AppColors.body, height: 1.6),
              ),
              const SizedBox(height: 20),
              SoftCard(
                color: AppColors.sageSoft,
                borderColor: AppColors.sageLight,
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Icon(
                          Icons.support_agent_rounded,
                          size: 18,
                          color: AppColors.forest,
                        ),
                        Text(
                          'Talk now',
                          style: AppTheme.sans(
                            13,
                            weight: FontWeight.w700,
                            color: AppColors.forestDeep,
                          ),
                        ),
                        const Tag(
                          text: 'Available',
                          color: AppColors.forest,
                          background: AppColors.paper,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Free, confidential Nigerian helplines. If you are in '
                      'immediate danger, call 112.',
                      style: AppTheme.sans(
                        12,
                        color: AppColors.body,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: onOpenSupport,
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Open support'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SoftCard(
                color: AppColors.cream,
                borderColor: AppColors.line,
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Icon(
                          Icons.groups_2_outlined,
                          size: 19,
                          color: AppColors.forest,
                        ),
                        Text(
                          'Guided circles',
                          style: AppTheme.sans(
                            13,
                            weight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const Tag(
                          text: 'Pilot design · not live',
                          color: AppColors.forest,
                          background: AppColors.sageSoft,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'A small, scheduled group chat with peers and a licensed '
                      'clinician facilitator. Not an open 24/7 room.',
                      style: AppTheme.sans(
                        12,
                        color: AppColors.body,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _CarePoint(
                      text:
                          '8–12 adults, pseudonymous, topic-locked and '
                          'time-bound.',
                    ),
                    const _CarePoint(
                      text:
                          'Share a concern, offer support, ask a question. '
                          'Off-topic messages are held or returned.',
                    ),
                    const _CarePoint(
                      text:
                          'No DMs, personal contact details, images or links '
                          'in the first version.',
                    ),
                    const _CarePoint(
                      text:
                          'A facilitator can pause the room; a crisis button '
                          'is always visible.',
                    ),
                    const _CarePoint(
                      text:
                          'The room closes after the session. No public '
                          'transcript by default.',
                    ),
                    const _CarePoint(
                      text:
                          'Ends with one small practice, not a feed to keep '
                          'scrolling.',
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
                      decoration: BoxDecoration(
                        color: AppColors.paper,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Text(
                        'Not open in this build. There is no group chat, live '
                        'facilitator, matching, moderation queue or booking. '
                        'The restrictions and pilot gates are in '
                        'HUMAN_CARE_SPEC.md.',
                        style: AppTheme.sans(
                          11,
                          color: AppColors.body,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SoftCard(
                color: AppColors.sageSoft,
                borderColor: AppColors.sageLight,
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Icon(
                          Icons.people_alt_outlined,
                          size: 19,
                          color: AppColors.forest,
                        ),
                        Text(
                          'Therapist space',
                          style: AppTheme.sans(
                            13,
                            weight: FontWeight.w700,
                            color: AppColors.forestDeep,
                          ),
                        ),
                        const Tag(
                          text: 'Pilot design · not live',
                          color: AppColors.forest,
                          background: AppColors.paper,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'A place to see therapists by focus, language and faith '
                      'lens, then request an intro when the pilot opens. Not a '
                      'live directory or booking flow.',
                      style: AppTheme.sans(
                        12,
                        color: AppColors.body,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _CarePoint(
                      text:
                          'Sample profiles show how the space will feel. No '
                          'real therapist is listed yet.',
                    ),
                    const _CarePoint(
                      text:
                          'Licence checks, a clinical partner and a staffed '
                          'safety route come before any introduction.',
                    ),
                    const SizedBox(height: 8),
                    FilledButton.tonalIcon(
                      onPressed: onOpenTherapistSpace,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: const Text('Preview the space'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SoftCard(
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Icon(
                          Icons.video_call_outlined,
                          size: 19,
                          color: AppColors.clay,
                        ),
                        Text(
                          'Video therapy',
                          style: AppTheme.sans(
                            13,
                            weight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const Tag(
                          text: 'Pilot design · not live',
                          color: AppColors.clay,
                          background: AppColors.claySoft,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'A scheduled, private video session with a verified, '
                      'licensed therapist. Not an AI therapist, and not an '
                      'emergency service.',
                      style: AppTheme.sans(
                        12,
                        color: AppColors.body,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _CarePoint(
                      text:
                          'A verified therapist, matched on language, faith '
                          'lens and availability.',
                    ),
                    const _CarePoint(
                      text:
                          'Consent, privacy and a clear emergency route before '
                          'booking.',
                    ),
                    const _CarePoint(
                      text:
                          'A secure video room, a private waiting room and a '
                          'low-bandwidth audio fallback.',
                    ),
                    const _CarePoint(
                      text:
                          'A safety plan and follow-up, without pressure to '
                          'rebook.',
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Text(
                        'Not open in this build. There is no booking, matching, '
                        'video room or session record. We will only open it when '
                        'a licensed therapist can actually answer and the safety '
                        'net is staffed.',
                        style: AppTheme.sans(
                          11,
                          color: AppColors.body,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const SafetyNote(
                text:
                    'If today does not feel safe, please use Talk now. This '
                    'care preview can wait; your safety cannot.',
                icon: Icons.favorite_border_rounded,
                compact: true,
              ),
              const SizedBox(height: 12),
              Text(
                'The guided-circle restrictions, moderation model and therapist '
                'guidance scope are in HUMAN_CARE_SPEC.md. Video therapy gates '
                'are in VIDEO_THERAPY_SPEC.md.',
                style: AppTheme.sans(10.5, color: AppColors.muted, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CarePoint extends StatelessWidget {
  const _CarePoint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Icon(Icons.circle, size: 5, color: AppColors.forest),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTheme.sans(11.5, color: AppColors.body, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

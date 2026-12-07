import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/tag.dart';
import '../../widgets/warm_background.dart';
import '../crisis/crisis_screen.dart';
import 'therapist_join_screen.dart';

/// A visual space for the future therapist directory.
///
/// This is deliberately not a booking or matching flow. The profiles are
/// illustrative, and no real therapist is listed until the clinical, licensing
/// and safety gates in `HUMAN_CARE_SPEC.md` and `VIDEO_THERAPY_SPEC.md` are
/// signed off.
class TherapistSpaceScreen extends StatefulWidget {
  const TherapistSpaceScreen({super.key});

  @override
  State<TherapistSpaceScreen> createState() => _TherapistSpaceScreenState();
}

class _TherapistSpaceScreenState extends State<TherapistSpaceScreen> {
  static const _filters = [
    'All',
    'Anxiety',
    'Low mood',
    'Sleep',
    'Burnout',
    'Grief',
    'Relationships',
    'Not sure',
  ];

  String _filter = 'All';

  List<_SampleTherapist> get _visibleTherapists {
    if (_filter == 'All' || _filter == 'Not sure') {
      return _sampleTherapists;
    }
    return _sampleTherapists
        .where((therapist) => therapist.focus.contains(_filter))
        .toList();
  }

  void _openSupport() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
  }

  void _openSampleProfile(_SampleTherapist therapist) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SampleProfileSheet(
        therapist: therapist,
        onOpenSupport: _openSupport,
      ),
    );
  }

  void _openTherapistJoin() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TherapistJoinScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 420;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: WarmBackground(
        child: SafeArea(
          child: AppPage(
            maxWidth: 880,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (largeText)
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Back',
                        icon: const Icon(Icons.arrow_back_rounded, size: 20),
                      )
                    else
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_rounded, size: 16),
                        label: const Text('Back'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 38),
                          textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                        ),
                      ),
                    const SizedBox(width: 2),
                    if (narrow && largeText)
                      const BrandMark(size: 28)
                    else
                      BrandLockup(
                        markSize: narrow ? 28 : 32,
                        wordmarkSize: narrow ? 16 : 19,
                      ),
                    const Spacer(),
                    if (narrow || largeText)
                      IconButton(
                        onPressed: _openSupport,
                        tooltip: 'Support',
                        icon: const Icon(
                          Icons.favorite_border_rounded,
                          size: 18,
                          color: AppColors.clay,
                        ),
                      )
                    else
                      TextButton.icon(
                        onPressed: _openSupport,
                        icon: const Icon(
                          Icons.favorite_border_rounded,
                          size: 14,
                        ),
                        label: const Text('Support'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.clay,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 38),
                          textStyle: AppTheme.sans(
                            11.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                const SectionLabel('Care · therapist space'),
                const SizedBox(height: 10),
                Text(
                  'Meet a therapist.',
                  style: AppTheme.display(
                    32,
                    height: 1.05,
                    letterSpacing: -0.9,
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Text(
                    'A calm place to see who is available, what they work '
                    'with, and how an introduction will work when the pilot '
                    'opens. This is the space, not a live marketplace.',
                    style: AppTheme.sans(
                      14,
                      color: AppColors.body,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SoftCard(
                  color: AppColors.claySoft,
                  borderColor: AppColors.clay.withValues(alpha: 0.22),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Tag(
                        text: 'Pilot design · not live',
                        color: AppColors.clay,
                        background: AppColors.paper,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No therapist is bookable in this build. The profiles '
                        'below are illustrative, not real people. Real listings '
                        'need licence verification, a clinical partner and a '
                        'staffed safety route first.',
                        style: AppTheme.sans(
                          12,
                          color: AppColors.body,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionLabel('Browse by focus'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final filter in _filters)
                      FilterChip(
                        label: Text(filter),
                        selected: _filter == filter,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _filter = filter),
                        backgroundColor: AppColors.paper,
                        selectedColor: AppColors.sageSoft,
                        side: BorderSide(
                          color: _filter == filter
                              ? AppColors.forest.withValues(alpha: 0.35)
                              : AppColors.line,
                        ),
                        labelStyle: AppTheme.sans(
                          11.5,
                          weight: FontWeight.w600,
                          color: _filter == filter
                              ? AppColors.forestDeep
                              : AppColors.body,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                if (_visibleTherapists.isEmpty)
                  SoftCard(
                    color: AppColors.paper,
                    padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
                    child: Text(
                      'No sample profile for this focus yet. The real directory '
                      'will show therapists who have been verified for it.',
                      style: AppTheme.sans(
                        12,
                        color: AppColors.body,
                        height: 1.5,
                      ),
                    ),
                  )
                else
                  for (final therapist in _visibleTherapists) ...[
                    _TherapistCard(
                      therapist: therapist,
                      onOpen: () => _openSampleProfile(therapist),
                    ),
                    const SizedBox(height: 12),
                  ],
                const SizedBox(height: 4),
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
                            Icons.badge_outlined,
                            size: 19,
                            color: AppColors.forest,
                          ),
                          Text(
                            'For therapists',
                            style: AppTheme.sans(
                              13,
                              weight: FontWeight.w700,
                              color: AppColors.forestDeep,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'A place to be found by people who need your language, '
                        'faith lens and focus. Applications open only after the '
                        'pilot is licensed, supervised and staffed.',
                        style: AppTheme.sans(
                          12,
                          color: AppColors.body,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _openTherapistJoin,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.forest,
                          side: BorderSide(
                            color: AppColors.forest.withValues(alpha: 0.3),
                          ),
                          textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                        ),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                        label: const Text('Join the pilot'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SafetyNote(
                  text:
                      'If today does not feel safe, use Talk now. This therapist '
                      'space can wait; your safety cannot.',
                  icon: Icons.favorite_border_rounded,
                  compact: true,
                ),
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  onPressed: _openSupport,
                  icon: const Icon(Icons.support_agent_rounded, size: 17),
                  label: const Text('Talk now'),
                ),
                const SizedBox(height: 18),
                Text(
                  'Sample profiles are illustrative. No real therapist is '
                  'listed or bookable in this build.',
                  style: AppTheme.sans(
                    10.5,
                    color: AppColors.muted,
                    height: 1.5,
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

class _TherapistCard extends StatelessWidget {
  const _TherapistCard({required this.therapist, required this.onOpen});

  final _SampleTherapist therapist;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onOpen,
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  therapist.initials,
                  style: AppTheme.sans(
                    12,
                    weight: FontWeight.w800,
                    color: AppColors.forest,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          therapist.name,
                          style: AppTheme.sans(
                            14,
                            weight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const Tag(
                          text: 'Sample profile',
                          color: AppColors.clay,
                          background: AppColors.claySoft,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${therapist.role} · ${therapist.location}',
                      style: AppTheme.sans(
                        11.5,
                        color: AppColors.body,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final focus in therapist.focus)
                Tag(
                  text: focus,
                  color: AppColors.forest,
                  background: AppColors.sageSoft,
                ),
              Tag(
                text: therapist.languages,
                color: AppColors.ink,
                background: AppColors.cream,
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            therapist.approach,
            style: AppTheme.sans(12, color: AppColors.body, height: 1.5),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  'View sample profile',
                  style: AppTheme.sans(
                    11.5,
                    weight: FontWeight.w600,
                    color: AppColors.forest,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 15,
                color: AppColors.forest,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SampleProfileSheet extends StatelessWidget {
  const _SampleProfileSheet({
    required this.therapist,
    required this.onOpenSupport,
  });

  final _SampleTherapist therapist;
  final VoidCallback onOpenSupport;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Container(
      constraints: BoxConstraints(maxHeight: height * 0.9),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Sample profile',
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
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.sageSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      therapist.initials,
                      style: AppTheme.sans(
                        14,
                        weight: FontWeight.w800,
                        color: AppColors.forest,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          therapist.name,
                          style: AppTheme.sans(
                            18,
                            weight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${therapist.role} · ${therapist.location}',
                          style: AppTheme.sans(
                            12,
                            color: AppColors.body,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 5,
                runSpacing: 5,
                children: [
                  for (final focus in therapist.focus)
                    Tag(
                      text: focus,
                      color: AppColors.forest,
                      background: AppColors.sageSoft,
                    ),
                  Tag(
                    text: therapist.languages,
                    color: AppColors.ink,
                    background: AppColors.cream,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const SectionLabel('How they work'),
              const SizedBox(height: 7),
              Text(
                therapist.approach,
                style: AppTheme.sans(13, color: AppColors.body, height: 1.6),
              ),
              const SizedBox(height: 16),
              SoftCard(
                color: AppColors.cream,
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                child: Text(
                  'This is an illustrative profile, not a real therapist. When '
                  'the pilot opens, you will see licence verification, '
                  'availability, price and consent before any introduction.',
                  style: AppTheme.sans(
                    11.5,
                    color: AppColors.body,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const FilledButton(
                onPressed: null,
                child: Text('Request an intro'),
              ),
              const SizedBox(height: 7),
              Text(
                'The request button is disabled until a licensed therapist can '
                'actually answer and the safety route is staffed.',
                style: AppTheme.sans(10.5, color: AppColors.muted, height: 1.5),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  onOpenSupport();
                },
                icon: const Icon(Icons.support_agent_rounded, size: 16),
                label: const Text('Talk now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SampleTherapist {
  const _SampleTherapist({
    required this.initials,
    required this.name,
    required this.role,
    required this.location,
    required this.focus,
    required this.languages,
    required this.approach,
  });

  final String initials;
  final String name;
  final String role;
  final String location;
  final List<String> focus;
  final String languages;
  final String approach;
}

const _sampleTherapists = [
  _SampleTherapist(
    initials: 'TA',
    name: 'Sample therapist A',
    role: 'Clinical psychologist',
    location: 'Lagos · online',
    focus: ['Anxiety', 'Burnout', 'Sleep'],
    languages: 'English · Pidgin',
    approach: 'CBT, grounding and sleep routines for a mind that will not switch off.',
  ),
  _SampleTherapist(
    initials: 'TB',
    name: 'Sample therapist B',
    role: 'Counselling psychologist',
    location: 'Abuja · online',
    focus: ['Low mood', 'Grief', 'Relationships'],
    languages: 'English · Igbo',
    approach:
        'Person-centred talk, grief work and gentle routines for heavy days.',
  ),
  _SampleTherapist(
    initials: 'TC',
    name: 'Sample therapist C',
    role: 'Clinical psychologist',
    location: 'Port Harcourt · online',
    focus: ['Sleep', 'Anxiety'],
    languages: 'English · Pidgin',
    approach: 'Sleep-focused CBT and calming practice for nights that do not restore.',
  ),
];

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/intake.dart';
import '../../state/app_scope.dart';
import '../../widgets/brand.dart';
import '../../widgets/motion.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/warm_background.dart';
import 'post_intake_video_screen.dart';

/// The approved design pack asks people to confirm a starting track after the
/// Wellness Map. The recommendation comes from intake, but the choice is always
/// theirs and can be changed later.
class TrackChoiceScreen extends StatefulWidget {
  const TrackChoiceScreen({super.key, this.justCompleted = false});

  /// When true, confirming returns to the app shell with the new path ready.
  final bool justCompleted;

  @override
  State<TrackChoiceScreen> createState() => _TrackChoiceScreenState();
}

class _TrackChoiceScreenState extends State<TrackChoiceScreen> {
  Track? _selected;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final intake = AppScope.of(context).intake;
    _selected ??= intake?.track ?? intake?.recommendedTrack;
  }

  Future<void> _confirm() async {
    final selected = _selected;
    if (selected == null || _saving) return;
    setState(() => _saving = true);
    await AppScope.of(context).selectTrack(selected);
    if (!mounted) return;
    if (widget.justCompleted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const PostIntakeVideoScreen()),
      );
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final intake = AppScope.of(context).intake;
    if (intake == null) {
      return const Scaffold(
        backgroundColor: AppColors.cream,
        body: SizedBox.shrink(),
      );
    }

    final recommended = intake.recommendedTrack;
    final selected = _selected ?? intake.track;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: WarmBackground(
        child: SafeArea(
          child: AppPage(
            maxWidth: 680,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BrandLockup(markSize: 32, wordmarkSize: 19),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: const Text('Close'),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                FadeSlideIn(
                  delay: AppMotion.stagger(0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionLabel('Your starting rhythm'),
                      const SizedBox(height: 12),
                      Text(
                        'Choose your\ntrack.',
                        style: AppTheme.display(
                          32,
                          height: 1.05,
                          letterSpacing: -0.9,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Your intake points to ${recommended.label.toLowerCase()}. '
                        'Pick the shape that fits this season. It changes the '
                        'examples and small practices, not your private answers.',
                        style: AppTheme.sans(
                          14,
                          color: AppColors.body,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                for (var index = 0; index < Track.values.length; index++) ...[
                  FadeSlideIn(
                    delay: AppMotion.stagger(index + 1),
                    child: _TrackCard(
                      track: Track.values[index],
                      selected: selected == Track.values[index],
                      recommended: recommended == Track.values[index],
                      onTap: _saving
                          ? null
                          : () =>
                                setState(() => _selected = Track.values[index]),
                    ),
                  ),
                  if (index != Track.values.length - 1)
                    const SizedBox(height: 10),
                ],
                const SizedBox(height: 22),
                FadeSlideIn(
                  delay: AppMotion.stagger(4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FilledButton(
                        onPressed: _saving ? null : _confirm,
                        child: Text(
                          _saving
                              ? 'Saving…'
                              : widget.justCompleted
                              ? 'Start my four-week path'
                              : 'Save my track',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton(
                          onPressed: _saving
                              ? null
                              : () {
                                  setState(() => _selected = recommended);
                                },
                          child: Text(
                            'Keep the recommended ${recommended.shortLabel.toLowerCase()} track',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const SafetyNote(
                  text:
                      'You can switch tracks later from your Wellness Map. '
                      'Switching is logged privately so the path can stay '
                      'consistent, and nothing is held against you.',
                  icon: Icons.alt_route_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.track,
    required this.selected,
    required this.recommended,
    required this.onTap,
  });

  final Track track;
  final bool selected;
  final bool recommended;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${track.label}${recommended ? ', recommended' : ''}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: SoftCard(
            color: selected ? AppColors.sageSoft : AppColors.paper,
            borderColor: selected ? AppColors.forest : AppColors.line,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.forest : AppColors.cream,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    _iconFor(track),
                    size: 20,
                    color: selected ? AppColors.paper : AppColors.forest,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              track.label,
                              style: AppTheme.sans(
                                14,
                                weight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          if (recommended)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.paper,
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: AppColors.sage.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Text(
                                'Recommended',
                                style: AppTheme.sans(
                                  9.5,
                                  weight: FontWeight.w700,
                                  color: AppColors.forest,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        track.description,
                        style: AppTheme.sans(
                          12,
                          color: AppColors.body,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                AnimatedContainer(
                  duration: AppMotion.of(context, AppMotion.standard),
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? AppColors.forest : Colors.transparent,
                    border: Border.all(
                      color: selected ? AppColors.forest : AppColors.line,
                      width: 1.5,
                    ),
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: AppColors.paper,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconFor(Track track) => switch (track) {
    Track.student => Icons.school_outlined,
    Track.professional => Icons.work_outline_rounded,
    Track.parent => Icons.family_restroom_rounded,
  };
}

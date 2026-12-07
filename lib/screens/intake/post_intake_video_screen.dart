import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/warm_background.dart';
import '../crisis/crisis_screen.dart';

/// An optional, non-clinical settle moment after the first Wellness Map.
///
/// The person chooses from a small library of public-health videos. Nothing
/// autoplays, nothing is tracked, and the videos open on YouTube in a new tab
/// or the YouTube app. The screen is deliberately skippable.
class PostIntakeVideoScreen extends StatelessWidget {
  const PostIntakeVideoScreen({super.key});

  static const _videos = <_SettleVideo>[
    _SettleVideo(
      title: 'Mindful breathing',
      description:
          'A two-minute guided breathing exercise to help your body settle.',
      source: 'NHS Every Mind Matters',
      duration: '2 min',
      url: 'https://www.youtube.com/watch?v=wfDTp2GogaQ',
      icon: Icons.air_rounded,
    ),
    _SettleVideo(
      title: 'Anxiety: things you can do',
      description:
          'Short, practical ideas for moments when anxiety feels loud.',
      source: 'NHS Every Mind Matters',
      duration: 'Short watch',
      url: 'https://www.youtube.com/watch?v=4OIYDkA20vY',
      icon: Icons.waves_rounded,
    ),
    _SettleVideo(
      title: 'Sleep: things you can do',
      description:
          'Simple wind-down ideas for nights when sleep feels far away.',
      source: 'NHS Every Mind Matters',
      duration: 'Short watch',
      url: 'https://www.youtube.com/watch?v=Rynz11JaB8c',
      icon: Icons.nightlight_round,
    ),
  ];

  void _openSupport(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
  }

  Future<void> _openVideo(BuildContext context, _SettleVideo video) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(video.url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not open the video. Search “${video.title}” by '
            'Every Mind Matters on YouTube.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _continueToSpace(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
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
            maxWidth: 760,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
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
                        onPressed: () => _openSupport(context),
                        tooltip: 'Support',
                        icon: const Icon(
                          Icons.favorite_border_rounded,
                          size: 18,
                          color: AppColors.clay,
                        ),
                      )
                    else
                      TextButton.icon(
                        onPressed: () => _openSupport(context),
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
                const SizedBox(height: 26),
                const SectionLabel('After your intake'),
                const SizedBox(height: 10),
                Text(
                  'A moment\nto settle.',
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
                    'Your map is saved. Before you step into your space, '
                    'choose a short video if it would help. This is optional; '
                    'you can continue without watching one.',
                    style: AppTheme.sans(
                      14,
                      color: AppColors.body,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                for (final video in _videos) ...[
                  _VideoCard(
                    video: video,
                    onWatch: () => _openVideo(context, video),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 6),
                const SafetyNote(
                  text:
                      'These are supportive self-help videos from NHS Every '
                      'Mind Matters — not a diagnosis, therapy, or emergency '
                      'service. English audio; turn on captions in YouTube '
                      'where available.',
                  icon: Icons.info_outline_rounded,
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => _continueToSpace(context),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('Continue to my space'),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'You can skip the video and continue now.',
                    style: AppTheme.sans(11.5, color: AppColors.muted),
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettleVideo {
  const _SettleVideo({
    required this.title,
    required this.description,
    required this.source,
    required this.duration,
    required this.url,
    required this.icon,
  });

  final String title;
  final String description;
  final String source;
  final String duration;
  final String url;
  final IconData icon;
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.video, required this.onWatch});

  final _SettleVideo video;
  final VoidCallback onWatch;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(video.icon, size: 20, color: AppColors.forest),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      style: AppTheme.sans(
                        14.5,
                        weight: FontWeight.w700,
                        color: AppColors.ink,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${video.source}  ·  ${video.duration}',
                      style: AppTheme.sans(
                        10.5,
                        weight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            video.description,
            style: AppTheme.sans(12, color: AppColors.body, height: 1.45),
          ),
          const SizedBox(height: 2),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onWatch,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.forest,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                minimumSize: const Size(0, 34),
                textStyle: AppTheme.sans(11.5, weight: FontWeight.w700),
              ),
              icon: const Icon(Icons.play_circle_outline_rounded, size: 17),
              label: const Text('Watch on YouTube'),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_info.dart';
import '../../core/theme.dart';
import '../../widgets/asset_motifs.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/motion.dart';
import '../../widgets/page.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/warm_background.dart';

class WelcomeStep extends StatelessWidget {
  const WelcomeStep({
    super.key,
    required this.onStart,
    required this.onTherapist,
    required this.onClientSignIn,
  });

  final VoidCallback onStart;
  final VoidCallback onTherapist;
  final VoidCallback onClientSignIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        FadeSlideIn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('A private care space'),
              const SizedBox(height: 12),
              Text(
                'Welcome',
                style: AppTheme.display(22, height: 1.2, letterSpacing: -0.3),
              ),
              const SizedBox(height: 26),
              Text(
                AppInfo.name,
                style: AppTheme.brand(
                  50,
                  color: AppColors.forest,
                  height: 0.98,
                  letterSpacing: -1.2,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                AppInfo.tagline,
                style: AppTheme.sans(
                  17,
                  weight: FontWeight.w500,
                  color: AppColors.forest,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 34),
        FadeSlideIn(
          delay: AppMotion.stagger(1),
          child: SoftCard(
            color: AppColors.sageSoft,
            borderColor: AppColors.sageLight,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Care for clients and therapists.',
                  style: AppTheme.sans(
                    15,
                    weight: FontWeight.w700,
                    height: 1.35,
                    color: AppColors.forest,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Self-guided tools for what you’re carrying, with a path '
                  'toward verified therapist support when you need more. The '
                  'separate therapist account entry is built. Live sessions '
                  'are not enabled in this review build.',
                  style: AppTheme.sans(13, height: 1.5, color: AppColors.body),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 26),
        FadeSlideIn(
          delay: AppMotion.stagger(2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('For clients'),
              const SizedBox(height: 10),
              GradientButton(label: 'Get started', onPressed: onStart),
              const SizedBox(height: 4),
              Center(
                child: TextButton.icon(
                  onPressed: onClientSignIn,
                  icon: const Icon(Icons.login_rounded, size: 16),
                  label: const Text('Client sign in'),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cream.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.line.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Text(
                    'No sign-up  ·  No real name  ·  Leave anytime',
                    textAlign: TextAlign.center,
                    style: AppTheme.sans(
                      11.5,
                      weight: FontWeight.w600,
                      color: AppColors.forest,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FadeSlideIn(
          delay: AppMotion.stagger(3),
          child: SoftCard(
            onTap: onTherapist,
            color: AppColors.cream.withValues(alpha: 0.92),
            borderColor: AppColors.line,
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.forestSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.badge_outlined,
                    color: AppColors.forest,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'For therapists',
                        style: AppTheme.sans(
                          10,
                          weight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: AppColors.body,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'I’m a therapist',
                        style: AppTheme.sans(
                          14.5,
                          weight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Preview the therapist space and pilot. The separate '
                        'therapist sign-in is built; live sessions are not '
                        'enabled.',
                        style: AppTheme.sans(
                          11.5,
                          color: AppColors.body,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.forest,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

/// The brain artwork as a full-screen welcome backdrop.
///
/// The image is the owner-supplied mental-health motif: a two-tone brain with
/// orbit lines. A single, slow breath-like settle gives it life without adding
/// another ambient loop. Reduced-motion users see the still frame immediately.
/// If the image is ever missing, the old seedling artwork is the fallback.
class WelcomeBackdrop extends StatefulWidget {
  const WelcomeBackdrop({super.key});

  @override
  State<WelcomeBackdrop> createState() => _WelcomeBackdropState();
}

class _WelcomeBackdropState extends State<WelcomeBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _ready = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      if (AppMotion.reduced(context)) _controller.value = 1;
      return;
    }
    _started = true;
    _prepare();
  }

  Future<void> _prepare() async {
    try {
      await precacheImage(
        const AssetImage('assets/images/brain_welcome.png'),
        context,
      );
    } catch (_) {
      // The image widget has its own fallback if the asset cannot load.
    }
    if (!mounted) return;
    setState(() => _ready = true);
    if (AppMotion.reduced(context)) {
      _controller.value = 1;
    } else if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.screen),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final pulse = math.sin(math.pi * _controller.value);
            return Stack(
              fit: StackFit.expand,
              children: [
                Transform.translate(
                  offset: Offset(0, -6 * pulse),
                  child: Transform.scale(
                    scale: 1 + 0.024 * pulse,
                    child: child,
                  ),
                ),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.04),
                        radius: 0.62,
                        colors: [
                          AppColors.gold.withValues(alpha: 0.16 * pulse),
                          AppColors.gold.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          child: AnimatedOpacity(
            opacity: _ready ? 1 : 0,
            duration: AppMotion.of(context, const Duration(milliseconds: 500)),
            curve: Curves.easeOut,
            child: Image.asset(
              'assets/images/brain_welcome.png',
              key: const ValueKey('welcome-brain-background'),
              fit: BoxFit.cover,
              alignment: Alignment.center,
              filterQuality: FilterQuality.medium,
              errorBuilder: (context, error, stackTrace) =>
                  const SeedlingGrowth(fullBleed: true),
            ),
          ),
        ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.cream.withValues(alpha: 0.88),
                  AppColors.cream.withValues(alpha: 0.58),
                  AppColors.cream.withValues(alpha: 0.42),
                  AppColors.cream.withValues(alpha: 0.86),
                ],
                stops: const [0, 0.24, 0.58, 1],
              ),
            ),
          ),
        ),
        const BotanicalVines(strength: 2.8),
      ],
    );
  }
}

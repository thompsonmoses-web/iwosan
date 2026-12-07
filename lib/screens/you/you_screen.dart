import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_info.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/consent_record.dart';
import '../../models/daily_loop.dart';
import '../../models/user_profile.dart';
import '../../state/app_scope.dart';
import '../../widgets/care_options_sheet.dart';
import '../../widgets/motion.dart';
import '../../widgets/page.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/quick_exit.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/tag.dart';
import '../auth/account_screen.dart';
import '../auth/auth_screen.dart';
import '../care/therapist_space_screen.dart';
import '../crisis/crisis_screen.dart';
import '../intake/wellness_map_screen.dart';
import '../onboarding/consent_document_sheet.dart';
import 'privacy_safety_screen.dart';

class YouScreen extends StatelessWidget {
  const YouScreen({super.key});

  Future<void> _withdraw(BuildContext context, ConsentType type) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Withdraw ${type.title.toLowerCase()}?'),
        content: const Text(
          'This records a withdrawal with a timestamp. Your profile and data '
          'stay unless you delete them separately. Some safety features may '
          'not work without this consent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await AppScope.of(context).withdrawConsent(type);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${type.title} withdrawn')));
    }
  }

  Future<void> _grant(BuildContext context, ConsentType type) async {
    await AppScope.of(context).grantConsent(type);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${type.title} granted')));
    }
  }

  void _openCareOptions(BuildContext context) {
    showCareOptionsSheet(
      context,
      onOpenSupport: () {
        Navigator.of(context).pop();
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
      },
      onOpenTherapistSpace: () {
        Navigator.of(context).pop();
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const TherapistSpaceScreen()),
        );
      },
    );
  }

  Future<void> _exportData(BuildContext context) async {
    final data = AppScope.of(context).exportData();
    if (data == null) return;
    final pretty = const JsonEncoder.withIndent('  ').convert(data);
    await Clipboard.setData(ClipboardData(text: pretty));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A JSON copy of your local profile and wellness data is on your '
            'clipboard.',
          ),
        ),
      );
    }
  }

  Future<void> _deleteData(BuildContext context) async {
    final state = AppScope.of(context);
    final signedIn = state.isSignedIn;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete your local data?'),
        content: Text(
          signedIn
              ? 'This removes your local pseudonym, consent records, profile '
                    'and Wellness Map immediately. It does not delete the '
                    'account or its email. Account deletion is not enabled in '
                    'this build.'
              : 'This removes your pseudonym, consent records, local profile and '
                    'Wellness Map immediately. In the production build, '
                    'server-side deletion completes within 30 days with a '
                    'confirmation.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep my data'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await AppScope.of(context).resetDemo();
  }

  void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Ìwòsàn'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppInfo.tagline, style: AppTheme.display(22, height: 1.1)),
            const SizedBox(height: 12),
            Text(
              'A private, culturally-rooted wellness companion for Nigerian '
              'adults. Built around small practices, human escalation and strong '
              'privacy defaults.',
              style: AppTheme.sans(13, color: AppColors.body, height: 1.55),
            ),
            const SizedBox(height: 14),
            const SafetyNote(
              text:
                  'Not a therapist, diagnosis engine, or emergency service. '
                  'If you are in immediate danger, call 112.',
              icon: Icons.info_outline_rounded,
              compact: true,
            ),
            const SizedBox(height: 14),
            Text(
              'Version ${AppInfo.version}  ·  ${AppInfo.buildLabel}',
              style: AppTheme.sans(11, color: AppColors.muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final profile = state.profile;
    if (profile == null) {
      return const SizedBox.shrink();
    }
    final intake = state.intake;
    final wellbeing = intake == null
        ? null
        : wellbeingSnapshot(
            intake: intake,
            reviews: state.weeklyReviews,
            checkIns: state.checkIns,
          );

    return AppPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeSlideIn(
            delay: AppMotion.stagger(0),
            child: PageHeader(
              eyebrow: 'Your space',
              title: 'You',
              subtitle: 'Your private profile, controls and support.',
            ),
          ),
          const SizedBox(height: 26),
          FadeSlideIn(
            delay: AppMotion.stagger(1),
            child: SoftCard(
              padding: const EdgeInsets.all(22),
              child: Row(
                children: [
                  ProfileAvatar(initial: profile.initial, size: 62),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.pseudonym,
                          style: AppTheme.display(
                            28,
                            height: 1.05,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Tag(
                              text: state.isTherapistApplicant
                                  ? 'Therapist applicant'
                                  : state.isSignedIn
                                  ? 'Account'
                                  : 'Anonymous',
                              color: AppColors.forest,
                              background: AppColors.sageSoft,
                              icon: state.isSignedIn
                                  ? Icons.account_circle_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            Text(
                              'Member since ${formatDate(profile.createdAt)}',
                              style: AppTheme.sans(
                                10.5,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: AppMotion.stagger(1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Account'),
                const SizedBox(height: 10),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ActionRow(
                        icon: state.isSignedIn
                            ? Icons.account_circle_outlined
                            : state.authAvailable
                            ? Icons.login_rounded
                            : Icons.lock_clock_rounded,
                        title: state.isSignedIn
                            ? (state.accountEmail ?? 'Signed in')
                            : state.authAvailable
                            ? 'Sign in or create a client account'
                            : 'Account access is not configured',
                        subtitle: state.isSignedIn
                            ? 'A real account is linked on this device. '
                                  'Wellness data stays local in this build.'
                            : state.authAvailable
                            ? 'Optional. Use the client entry, or the separate '
                                  'therapist entry for verification.'
                            : 'The account screens are built, but this review '
                                  'build does not collect an email or password.',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => state.isSignedIn
                                  ? const AccountScreen()
                                  : const AuthScreen(
                                      audience: AuthAudience.client,
                                    ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 58),
                      _ActionRow(
                        icon: Icons.badge_outlined,
                        title: 'Therapist access',
                        subtitle:
                            'Separate sign-in and verification. No client data '
                            'or sessions are shown until approval.',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AuthScreen(
                                audience: AuthAudience.therapist,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (wellbeing != null) ...[
            const SizedBox(height: 20),
            FadeSlideIn(
              delay: AppMotion.stagger(2),
              child: _WellbeingCard(snapshot: wellbeing),
            ),
          ],
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: AppMotion.stagger(2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Privacy & consent'),
                const SizedBox(height: 10),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
                  child: Column(
                    children: [
                      for (final type in ConsentType.values) ...[
                        _ConsentRow(
                          type: type,
                          profile: profile,
                          onView: () => showConsentDocument(context, type),
                          onWithdraw: () => _withdraw(context, type),
                          onGrant: () => _grant(context, type),
                        ),
                        if (type != ConsentType.values.last)
                          const Divider(height: 1, indent: 46),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: AppMotion.stagger(3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Human care'),
                const SizedBox(height: 10),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: _ActionRow(
                    icon: Icons.video_call_outlined,
                    title: 'Care options',
                    subtitle:
                        'Talk now, the therapist space, and what video therapy '
                        'will include. The human-care pilot is not live in this '
                        'build.',
                    onTap: () => _openCareOptions(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: AppMotion.stagger(3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Safety controls'),
                const SizedBox(height: 10),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: _ActionRow(
                    icon: Icons.shield_outlined,
                    title: 'Privacy & safety',
                    subtitle:
                        'Session lock, reminders, emergency contact, quick '
                        'exit and sharing controls.',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PrivacySafetyScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          if (state.intake != null) ...[
            const SizedBox(height: 20),
            FadeSlideIn(
              delay: AppMotion.stagger(4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionLabel('Your wellness data'),
                  const SizedBox(height: 10),
                  SoftCard(
                    padding: EdgeInsets.zero,
                    child: _ActionRow(
                      icon: Icons.map_outlined,
                      title: 'Wellness Map',
                      subtitle:
                          'Your aims, support band and the starting path built '
                          'from your answers.',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const WellnessMapScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: AppMotion.stagger(4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Data controls'),
                const SizedBox(height: 10),
                SoftCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _ActionRow(
                        icon: Icons.download_outlined,
                        title: 'Export my data',
                        subtitle:
                            'Copy a JSON summary of your local profile, journal and '
                            'wellness data.',
                        onTap: () => _exportData(context),
                      ),
                      const Divider(height: 1, indent: 58),
                      _ActionRow(
                        icon: Icons.delete_outline_rounded,
                        title: 'Delete my data',
                        subtitle: 'Remove this device’s profile, notes and wellness data.',
                        color: AppColors.danger,
                        onTap: () => _deleteData(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: AppMotion.stagger(5),
            child: SoftCard(
              color: AppColors.claySoft,
              borderColor: AppColors.clay.withValues(alpha: 0.2),
              padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
              child: Row(
                children: [
                  const Icon(
                    Icons.exit_to_app_rounded,
                    size: 20,
                    color: AppColors.clay,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick exit',
                          style: AppTheme.sans(
                            13,
                            weight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          'Leaves the app and clears the screen immediately.',
                          style: AppTheme.sans(
                            11,
                            color: AppColors.body,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => quickExit(context),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.clay,
                    ),
                    child: const Text('Leave'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: AppMotion.stagger(6),
            child: SoftCard(
              padding: EdgeInsets.zero,
              child: _ActionRow(
                icon: Icons.support_agent_rounded,
                title: 'Crisis resources',
                subtitle:
                    'Free, confidential Nigerian helplines. Always available.',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CrisisScreen(),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: AppMotion.stagger(7),
            child: SoftCard(
              padding: EdgeInsets.zero,
              child: _ActionRow(
                icon: Icons.info_outline_rounded,
                title: 'About Ìwòsàn',
                subtitle:
                    'Version ${AppInfo.version} · Not a diagnosis or emergency service.',
                onTap: () => _showAbout(context),
              ),
            ),
          ),
          const SizedBox(height: 26),
          FadeSlideIn(
            delay: AppMotion.stagger(8),
            child: Column(
              children: [
                Center(
                  child: Text(
                    'Made for Nigerian adults. Your real name is never required.',
                    textAlign: TextAlign.center,
                    style: AppTheme.sans(10.5, color: AppColors.muted),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    AppInfo.buildLabel,
                    style: AppTheme.sans(
                      9.5,
                      color: AppColors.muted.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WellbeingCard extends StatelessWidget {
  const _WellbeingCard({required this.snapshot});

  final WellbeingSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final delta = snapshot.delta;
    final message = !snapshot.hasReview
        ? 'Complete a weekly review to see a reliable comparison with intake.'
        : snapshot.reliableImprovement
        ? 'This meets the reliable-improvement threshold from your intake.'
        : delta >= 3
        ? 'The last stretch looks a little steadier than intake.'
        : delta <= -3
        ? 'The last stretch looks heavier than intake. Support is allowed before it gets worse.'
        : 'About the same as intake. Steady is still useful information.';

    return SoftCard(
      color: AppColors.sageSoft,
      borderColor: AppColors.sage.withValues(alpha: 0.18),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SectionLabel('Your wellbeing')),
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: AppColors.sage.withValues(alpha: 0.24),
                    ),
                  ),
                  child: Text(
                    'PRIVATE',
                    style: AppTheme.sans(
                      8.5,
                      weight: FontWeight.w800,
                      color: AppColors.forest,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final largeText =
                  MediaQuery.textScalerOf(context).scale(1) > 1.4 ||
                  constraints.maxWidth < 230;
              final score = MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.4,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${snapshot.current}',
                      style: AppTheme.display(
                        42,
                        height: 0.95,
                        color: AppColors.forestDeep,
                        letterSpacing: -1.2,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '/ 100',
                        style: AppTheme.sans(
                          11,
                          weight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              );
              final baseline = Text(
                'Baseline ${snapshot.baseline}',
                style: AppTheme.sans(10.5, color: AppColors.muted),
              );
              if (largeText) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [score, const SizedBox(height: 2), baseline],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: score),
                  baseline,
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: (snapshot.current / 100).clamp(0.0, 1.0),
            ),
            duration: AppMotion.of(context, AppMotion.slow),
            curve: AppMotion.ease,
            builder: (context, value, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 7,
                  backgroundColor: AppColors.paper.withValues(alpha: 0.8),
                  valueColor: const AlwaysStoppedAnimation(AppColors.forest),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: AppTheme.sans(12, color: AppColors.body, height: 1.5),
          ),
          if (snapshot.reliableChange) ...[
            const SizedBox(height: 4),
            Text(
              'A change of this size is treated as reliable in the weekly '
              'check-in, not as a diagnosis.',
              style: AppTheme.sans(10.5, color: AppColors.muted, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConsentRow extends StatelessWidget {
  const _ConsentRow({
    required this.type,
    required this.profile,
    required this.onView,
    required this.onWithdraw,
    required this.onGrant,
  });

  final ConsentType type;
  final UserProfile profile;
  final VoidCallback onView;
  final VoidCallback onWithdraw;
  final VoidCallback onGrant;

  @override
  Widget build(BuildContext context) {
    final records = profile.consents
        .where((record) => record.type == type)
        .toList();
    final active = records.where((record) => record.active).toList();
    final latest = records.isEmpty ? null : records.last;
    final isActive = active.isNotEmpty;
    final status = isActive
        ? 'Active${latest == null ? '' : ' · ${formatDate(latest.grantedAt)}'}'
        : latest == null
        ? 'Not granted'
        : 'Withdrawn';

    final icon = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isActive ? AppColors.sageSoft : AppColors.cream,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(
        isActive ? Icons.check_rounded : Icons.remove_circle_outline_rounded,
        size: 17,
        color: isActive ? AppColors.forest : AppColors.muted,
      ),
    );

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 7,
          runSpacing: 3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              type.title,
              style: AppTheme.sans(
                12.5,
                weight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            if (!type.isRequired)
              const Tag(
                text: 'Optional',
                color: AppColors.forest,
                background: AppColors.sageSoft,
              ),
          ],
        ),
        Text(
          status,
          style: AppTheme.sans(
            10.5,
            color: isActive ? AppColors.success : AppColors.muted,
          ),
        ),
      ],
    );

    final view = TextButton(
      onPressed: onView,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: const Text('View'),
    );
    final toggle = TextButton(
      onPressed: isActive ? onWithdraw : onGrant,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        foregroundColor: isActive ? AppColors.clay : AppColors.forest,
      ),
      child: Text(isActive ? 'Withdraw' : 'Grant'),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 300;
        return Padding(
          padding: EdgeInsets.symmetric(vertical: compact ? 12 : 10),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        icon,
                        const SizedBox(width: 10),
                        Expanded(child: titleBlock),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 2,
                        children: [view, toggle],
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    icon,
                    const SizedBox(width: 10),
                    Expanded(child: titleBlock),
                    view,
                    toggle,
                  ],
                ),
        );
      },
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color = AppColors.forest,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 18, 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.sans(
                        13,
                        weight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTheme.sans(
                        11,
                        color: AppColors.body,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

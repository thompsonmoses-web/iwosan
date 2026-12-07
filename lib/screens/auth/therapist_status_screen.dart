import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/auth_service.dart';
import '../../models/account.dart';
import '../../state/app_scope.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/tag.dart';
import 'auth_chrome.dart';
import 'auth_screen.dart';
import 'change_password_screen.dart';
import 'therapist_application_screen.dart';

/// The only therapist surface that real accounts can reach.
///
/// It shows application state. It deliberately contains no client list,
/// matching, availability, session, payment or clinical-record UI. A verified
/// status here means the verification record is verified; it does not mean the
/// live care service exists.
class TherapistStatusScreen extends StatefulWidget {
  const TherapistStatusScreen({super.key, this.showBack = true});

  final bool showBack;

  @override
  State<TherapistStatusScreen> createState() => _TherapistStatusScreenState();
}

class _TherapistStatusScreenState extends State<TherapistStatusScreen> {
  bool _busy = false;

  Future<void> _refresh() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await AppScope.of(context).refreshTherapistApplication();
    } on AuthServiceException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not refresh the application status.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your local wellness space stays on this device. This therapist '
          'account has no client data in this build.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Stay signed in'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await AppScope.of(context).signOut();
      if (!mounted) return;
      if (widget.showBack) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on AuthServiceException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  void _openApplication() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const TherapistApplicationScreen(),
      ),
    );
  }

  void _openSignIn() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const AuthScreen(audience: AuthAudience.therapist),
      ),
    );
  }

  void _openChangePassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ChangePasswordScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final application = state.therapistApplication;

    return AuthChrome(
      onBack: widget.showBack ? () => Navigator.of(context).pop() : null,
      child: !state.authAvailable
          ? const _Unavailable()
          : !state.isSignedIn
          ? _SignedOut(onSignIn: _openSignIn)
          : application == null
          ? _NoApplication(
              onStart: _openApplication,
              onChangePassword: _openChangePassword,
              onSignOut: _signOut,
            )
          : _StatusContent(
              application: application,
              email: state.accountEmail,
              busy: _busy,
              onRefresh: _refresh,
              onChangePassword: _openChangePassword,
              onSignOut: _signOut,
            ),
    );
  }
}

class _StatusContent extends StatelessWidget {
  const _StatusContent({
    required this.application,
    required this.email,
    required this.busy,
    required this.onRefresh,
    required this.onChangePassword,
    required this.onSignOut,
  });

  final TherapistApplication application;
  final String? email;
  final bool busy;
  final VoidCallback onRefresh;
  final VoidCallback onChangePassword;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final tone = _toneFor(application.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Therapist access'),
        const SizedBox(height: 10),
        Text(switch (application.status) {
          TherapistVerificationStatus.pending => 'Application\nunder review.',
          TherapistVerificationStatus.verified => 'Verified\ntherapist.',
          TherapistVerificationStatus.rejected => 'Application\nnot approved.',
          TherapistVerificationStatus.withdrawn => 'Application\nwithdrawn.',
        }, style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8)),
        const SizedBox(height: 14),
        Text(
          application.statusDetail,
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            Tag(
              text: application.statusLabel,
              color: tone.color,
              background: tone.background,
              icon: tone.icon,
            ),
            const Tag(
              text: 'No client data',
              color: AppColors.muted,
              background: AppColors.sageSoft,
              icon: Icons.visibility_off_outlined,
            ),
            const Tag(
              text: 'Sessions not live',
              color: AppColors.muted,
              background: AppColors.sageSoft,
              icon: Icons.videocam_off_outlined,
            ),
          ],
        ),
        if (email != null && email!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            'Signed in as $email',
            style: AppTheme.sans(11.5, color: AppColors.muted),
          ),
        ],
        const SizedBox(height: 22),
        SoftCard(
          padding: const EdgeInsets.fromLTRB(18, 17, 18, 17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Application summary',
                style: AppTheme.sans(
                  13,
                  weight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              _Detail(label: 'Name', value: application.fullName),
              _Detail(
                label: 'Professional body',
                value: application.professionalBody,
              ),
              _Detail(
                label: 'Registration',
                value: application.registrationNumber.isEmpty
                    ? 'On file'
                    : 'On file (not displayed here)',
              ),
              _Detail(label: 'Practice location', value: application.country),
              _Detail(
                label: 'Languages',
                value: application.languages.isEmpty
                    ? 'Not provided'
                    : application.languages.join(', '),
              ),
              _Detail(
                label: 'Focus',
                value: application.focusAreas.isEmpty
                    ? 'Not provided'
                    : application.focusAreas.join(', '),
              ),
              _Detail(
                label: 'Experience',
                value: application.yearsExperience == null
                    ? 'Not provided'
                    : '${application.yearsExperience} years',
              ),
              _Detail(
                label: 'Consent',
                value: application.consentedAt == null
                    ? 'Recorded'
                    : 'Recorded ${formatDate(application.consentedAt!)}',
                last: application.createdAt == null,
              ),
              if (application.createdAt != null)
                _Detail(
                  label: 'Submitted',
                  value: formatDate(application.createdAt!),
                  last: true,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SafetyNote(
          text:
              'This is not a live clinical workspace. There are no clients, '
              'sessions, payments or clinical records here. A verified status '
              'does not turn on live care.',
          icon: Icons.lock_clock_rounded,
          color: AppColors.amberSoft,
          iconColor: AppColors.amber,
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: busy ? null : onRefresh,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 15),
              ),
              icon: busy
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded, size: 17),
              label: Text(busy ? 'Refreshing' : 'Refresh status'),
            ),
            OutlinedButton.icon(
              onPressed: busy ? null : onChangePassword,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 15),
              ),
              icon: const Icon(Icons.lock_reset_rounded, size: 17),
              label: const Text('Change password'),
            ),
            TextButton.icon(
              onPressed: busy ? null : onSignOut,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.clay,
                minimumSize: const Size(0, 46),
              ),
              icon: const Icon(Icons.logout_rounded, size: 17),
              label: const Text('Sign out'),
            ),
          ],
        ),
      ],
    );
  }
}

class _NoApplication extends StatelessWidget {
  const _NoApplication({
    required this.onStart,
    required this.onChangePassword,
    required this.onSignOut,
  });

  final VoidCallback onStart;
  final VoidCallback onChangePassword;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Therapist access'),
        const SizedBox(height: 10),
        Text(
          'No therapist\napplication yet.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'This account is signed in, but no therapist application is linked. '
          'The app will not pretend you are verified or show a client list.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        GradientButton(
          label: 'Start therapist application',
          onPressed: onStart,
          icon: Icons.assignment_outlined,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            TextButton.icon(
              onPressed: onChangePassword,
              icon: const Icon(Icons.lock_reset_rounded, size: 17),
              label: const Text('Change password'),
            ),
            TextButton(onPressed: onSignOut, child: const Text('Sign out')),
          ],
        ),
      ],
    );
  }
}

class _SignedOut extends StatelessWidget {
  const _SignedOut({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Therapist access'),
        const SizedBox(height: 10),
        Text(
          'Sign in to\ncheck status.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'Use the separate therapist entry. Client sign-in cannot reveal a '
          'therapist application.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        GradientButton(
          label: 'Go to therapist sign-in',
          onPressed: onSignIn,
          icon: Icons.login_rounded,
        ),
      ],
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Therapist access'),
        const SizedBox(height: 10),
        Text(
          'Accounts are not\nconfigured yet.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'There is no account backend in this review build. No application, '
          'verification or client data is available.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value, this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTheme.sans(
              8.5,
              weight: FontWeight.w800,
              color: AppColors.muted,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            style: AppTheme.sans(12.5, color: AppColors.ink, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _Tone {
  const _Tone(this.color, this.background, this.icon);

  final Color color;
  final Color background;
  final IconData icon;
}

_Tone _toneFor(TherapistVerificationStatus status) {
  return switch (status) {
    TherapistVerificationStatus.pending => const _Tone(
      AppColors.amber,
      AppColors.amberSoft,
      Icons.hourglass_top_rounded,
    ),
    TherapistVerificationStatus.verified => const _Tone(
      AppColors.success,
      AppColors.sageSoft,
      Icons.verified_outlined,
    ),
    TherapistVerificationStatus.rejected => const _Tone(
      AppColors.danger,
      AppColors.dangerSoft,
      Icons.cancel_outlined,
    ),
    TherapistVerificationStatus.withdrawn => const _Tone(
      AppColors.muted,
      AppColors.sageSoft,
      Icons.undo_rounded,
    ),
  };
}

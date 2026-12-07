import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/auth_service.dart';
import '../../state/app_scope.dart';
import '../../state/app_state.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/tag.dart';
import 'auth_chrome.dart';
import 'auth_screen.dart';
import 'change_password_screen.dart';
import 'therapist_status_screen.dart';

/// A small account summary for a signed-in client.
///
/// This is deliberately not a health record. Cloud wellness sync is not enabled
/// in this build, so the screen says plainly that local data stays on-device.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool _busy = false;

  void _openChangePassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ChangePasswordScreen()),
    );
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your local wellness space stays on this device. Signing out does '
          'not upload or delete it.',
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

    setState(() => _busy = true);
    try {
      await AppScope.of(context).signOut();
      if (mounted) Navigator.of(context).pop();
    } on AuthServiceException catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return AuthChrome(
      onBack: () => Navigator.of(context).pop(),
      child: !state.isSignedIn
          ? _SignedOut(
              onSignIn: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const AuthScreen(audience: AuthAudience.client),
                  ),
                );
              },
            )
          : _buildAccount(state),
    );
  }

  Widget _buildAccount(AppState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Your account'),
        const SizedBox(height: 10),
        Text(
          'Access, kept\nseparate.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'This account proves access. Your pseudonym, Wellness Map and journal '
          'stay in this device’s local space in this build; they are not '
          'uploaded by this screen.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        SoftCard(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Signed-in email',
                style: AppTheme.sans(
                  10.5,
                  weight: FontWeight.w700,
                  color: AppColors.muted,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 3),
              SelectableText(
                state.accountEmail ?? 'No email on this account',
                style: AppTheme.sans(
                  14,
                  weight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  Tag(
                    text: state.accountRoleLabel,
                    color: AppColors.forest,
                    background: AppColors.sageSoft,
                    icon: Icons.account_circle_outlined,
                  ),
                  if (state.isVerifiedTherapist)
                    const Tag(
                      text: 'Verified therapist',
                      color: AppColors.success,
                      background: AppColors.sageSoft,
                      icon: Icons.verified_outlined,
                    ),
                ],
              ),
            ],
          ),
        ),
        if (state.isTherapistApplicant) ...[
          const SizedBox(height: 16),
          GradientButton(
            label: 'View therapist application',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const TherapistStatusScreen(),
                ),
              );
            },
            icon: Icons.fact_check_outlined,
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _openChangePassword,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 46),
              padding: const EdgeInsets.symmetric(horizontal: 15),
            ),
            icon: const Icon(Icons.lock_reset_rounded, size: 17),
            label: const Text('Change password'),
          ),
        ),
        const SizedBox(height: 18),
        const SafetyNote(
          text:
              'Account deletion is not enabled in this build. Deleting local '
              'data on the You screen does not delete the account.',
          icon: Icons.info_outline_rounded,
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: _busy ? null : _signOut,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.clay,
            minimumSize: const Size(0, 46),
          ),
          icon: const Icon(Icons.logout_rounded, size: 17),
          label: Text(_busy ? 'Signing out…' : 'Sign out'),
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
        const SectionLabel('Your account'),
        const SizedBox(height: 10),
        Text(
          'You are\nsigned out.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'Sign in to the client account for this device. The local-first '
          'space still works without an account.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        GradientButton(
          label: 'Go to client sign-in',
          onPressed: onSignIn,
          icon: Icons.login_rounded,
        ),
      ],
    );
  }
}

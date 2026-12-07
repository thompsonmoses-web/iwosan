import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/auth_service.dart';
import '../../state/app_scope.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import 'auth_chrome.dart';

/// Changes the password for the signed-in account.
///
/// This screen does not know whether the session came from a normal sign-in or
/// a recovery link. Supabase applies the update to the current session; the
/// caller is responsible for only opening this screen on a device the person
/// controls.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _busy = false;
  bool _done = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _passwordValidator(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Enter a new password.';
    if (password.length < 8) return 'Use at least 8 characters.';
    return null;
  }

  String? _confirmValidator(String? value) {
    if (value != _passwordController.text) return 'Passwords do not match.';
    return null;
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _busy = true);
    try {
      await AppScope.of(context).updatePassword(_passwordController.text);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _done = true;
      });
    } on AuthServiceException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Could not update the password. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AuthChrome(
      onBack: () => Navigator.of(context).pop(),
      child: !state.authAvailable
          ? const _Unavailable()
          : !state.isSignedIn
          ? const _SignedOut()
          : _done
          ? _Done(onBack: () => Navigator.of(context).pop())
          : _buildForm(state.accountEmail),
    );
  }

  Widget _buildForm(String? email) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Account security'),
        const SizedBox(height: 10),
        Text(
          'Set a new\npassword.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'Use at least 8 characters. This changes the password for the '
          'signed-in account only. Your local wellness data stays on this '
          'device.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        if (email != null && email.isNotEmpty) ...[
          const SizedBox(height: 16),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
            child: Text(
              'Signed in as $email',
              style: AppTheme.sans(
                12.5,
                weight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _passwordController,
                  enabled: !_busy,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: InputDecoration(
                    labelText: 'New password',
                    hintText: 'At least 8 characters',
                    prefixIcon: const Icon(Icons.lock_reset_rounded, size: 18),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                      ),
                    ),
                  ),
                  validator: _passwordValidator,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirmController,
                  enabled: !_busy,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: const InputDecoration(
                    labelText: 'Confirm new password',
                    prefixIcon: Icon(Icons.lock_outline_rounded, size: 18),
                  ),
                  validator: _confirmValidator,
                  onFieldSubmitted: (_) => _submit(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  _ErrorCard(text: _error!),
                ],
                const SizedBox(height: 20),
                GradientButton(
                  label: 'Update password',
                  onPressed: _busy ? null : _submit,
                  loading: _busy,
                  icon: Icons.check_rounded,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const SafetyNote(
          text:
              'Only change the password on a device you control. If you did '
              'not sign in, sign out and use the reset link from a trusted '
              'device.',
          icon: Icons.shield_outlined,
        ),
        const SizedBox(height: 12),
        Text(
          'Not for emergencies. If you are in immediate danger, call 112.',
          style: AppTheme.sans(11, color: AppColors.muted, height: 1.5),
        ),
      ],
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Account security'),
        const SizedBox(height: 10),
        Text(
          'Password\nupdated.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'Use the new password the next time you sign in. Your local wellness '
          'data has not been uploaded or deleted.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        SoftCard(
          color: AppColors.sageSoft,
          borderColor: AppColors.forest.withValues(alpha: 0.18),
          padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
          child: Text(
            'If you did not make this change, sign out and use the reset link '
            'from a trusted device. This build does not sign out other '
            'sessions automatically.',
            style: AppTheme.sans(12.5, color: AppColors.body, height: 1.55),
          ),
        ),
        const SizedBox(height: 18),
        GradientButton(
          label: 'Back to account',
          onPressed: onBack,
          icon: Icons.arrow_back_rounded,
        ),
      ],
    );
  }
}

class _SignedOut extends StatelessWidget {
  const _SignedOut();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Account security'),
        const SizedBox(height: 10),
        Text(
          'Sign in\nfirst.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'A password can only be changed while the account is signed in. '
          'Sign in, then open Account and choose Change password.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 18),
        GradientButton(
          label: 'Back',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icons.arrow_back_rounded,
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
        const SectionLabel('Account security'),
        const SizedBox(height: 10),
        Text(
          'Accounts are not\nconfigured yet.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'Password changes need the secure account backend. This review build '
          'does not collect or change a password.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 18),
        GradientButton(
          label: 'Back to the review build',
          onPressed: () => Navigator.of(context).pop(),
          icon: Icons.arrow_back_rounded,
        ),
      ],
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 17,
            color: AppColors.danger,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: AppTheme.sans(12, color: AppColors.ink, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

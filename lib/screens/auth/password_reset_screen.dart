import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/auth_service.dart';
import '../../state/app_scope.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import 'auth_chrome.dart';

/// Requests a reset link without revealing whether an account exists.
///
/// The reset link returns through Supabase's recovery flow. This screen does not
/// claim that the password has been changed; the signed-in account screen owns
/// that step.
class PasswordResetScreen extends StatefulWidget {
  const PasswordResetScreen({super.key});

  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _emailValidator(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address.';
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!valid) return 'Enter a valid email address.';
    return null;
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _busy = true);
    try {
      await AppScope.of(context)
          .requestPasswordReset(_emailController.text.trim());
      if (!mounted) return;
      setState(() {
        _busy = false;
        _sent = true;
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
        _error = 'Could not send the reset email. Try again.';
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
          : _sent
          ? _Sent(onBack: () => Navigator.of(context).pop())
          : _buildForm(),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Account access'),
        const SizedBox(height: 10),
        Text(
          'Reset your\npassword.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'Enter the email linked to your account. If an account exists, we '
          'will send one reset link. This screen does not confirm whether an '
          'account exists.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 22),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _emailController,
                  enabled: !_busy,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'you@example.com',
                    prefixIcon: Icon(Icons.alternate_email_rounded, size: 18),
                  ),
                  validator: _emailValidator,
                  onFieldSubmitted: (_) => _submit(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  _ErrorCard(text: _error!),
                ],
                const SizedBox(height: 20),
                GradientButton(
                  label: 'Send reset link',
                  onPressed: _busy ? null : _submit,
                  loading: _busy,
                  icon: Icons.mark_email_unread_outlined,
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: _busy ? null : () => Navigator.of(context).pop(),
                    child: const Text('Back to sign in'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const SafetyNote(
          text:
              'The reset link signs you in on this device. Then open You → '
              'Account and choose Change password. Therapist accounts use the '
              'Change password button on the therapist status screen.',
          icon: Icons.lock_reset_rounded,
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

class _Sent extends StatelessWidget {
  const _Sent({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Account access'),
        const SizedBox(height: 10),
        Text(
          'Check your\nemail.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'If an account exists for that email, a reset link is on its way. '
          'The link signs you in; it does not choose a new password for you.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        SoftCard(
          color: AppColors.sageSoft,
          borderColor: AppColors.forest.withValues(alpha: 0.18),
          padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
          child: Text(
            'Open the link on a device you control, then use Change password. '
            'If nothing arrives, check the address, the spam folder and the '
            'connection. Do not send the link to anyone.',
            style: AppTheme.sans(12.5, color: AppColors.body, height: 1.55),
          ),
        ),
        const SizedBox(height: 18),
        GradientButton(
          label: 'Back to sign in',
          onPressed: onBack,
          icon: Icons.arrow_back_rounded,
        ),
        const SizedBox(height: 14),
        const SafetyNote(
          text:
              'No account is created by this request. Treat the reset link like '
              'a password and do not forward it.',
          icon: Icons.info_outline_rounded,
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
        const SectionLabel('Account access'),
        const SizedBox(height: 10),
        Text(
          'Accounts are not\nconfigured yet.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'Password reset needs the secure account backend. This review build '
          'does not collect an email address or send a reset message.',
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

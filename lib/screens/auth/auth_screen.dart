import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/auth_service.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/tag.dart';
import '../../state/app_scope.dart';
import 'auth_chrome.dart';
import 'password_reset_screen.dart';
import 'therapist_application_screen.dart';
import 'therapist_status_screen.dart';

enum AuthAudience { client, therapist }

/// Email/password entry for the two separate account roles.
///
/// The screen never creates a therapist role. Therapist sign-up only creates an
/// account; the application and verification are a separate server-side flow.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.audience});

  final AuthAudience audience;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _create = false;
  bool _busy = false;
  bool _obscurePassword = true;
  bool _adultConfirmed = false;
  String? _error;
  String? _info;

  bool get _isTherapist => widget.audience == AuthAudience.therapist;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _emailValidator(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address.';
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!valid) return 'Enter a valid email address.';
    return null;
  }

  String? _passwordValidator(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Enter your password.';
    if (_create && password.length < 8) {
      return 'Use at least 8 characters.';
    }
    return null;
  }

  String? _confirmValidator(String? value) {
    if (!_create) return null;
    if (value != _passwordController.text) return 'Passwords do not match.';
    return null;
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _info = null;
    });

    if (!_formKey.currentState!.validate()) return;
    if (_create && !_adultConfirmed) {
      setState(() {
        _error = 'Confirm that you are 18 or older before creating an account.';
      });
      return;
    }

    setState(() => _busy = true);
    final state = AppScope.of(context);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      final result = _create
          ? _isTherapist
                ? await state.signUpTherapist(email: email, password: password)
                : await state.signUpClient(email: email, password: password)
          : _isTherapist
          ? await state.signInTherapist(email: email, password: password)
          : await state.signInClient(email: email, password: password);

      if (!mounted) return;

      if (!result.signedIn) {
        setState(() {
          _busy = false;
          _info =
              result.message ??
              'Check your email to confirm the account, then sign in.';
        });
        return;
      }

      if (_isTherapist) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => _create
                ? const TherapistApplicationScreen()
                : const TherapistStatusScreen(),
          ),
        );
        return;
      }

      if (state.isTherapistAccount) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const TherapistStatusScreen(),
          ),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _create
                ? 'Account created. Continue with your private setup.'
                : 'Signed in to this device.',
          ),
        ),
      );
      Navigator.of(context).pop();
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
        _error = 'Could not complete that account request. Try again.';
      });
    }
  }

  void _toggleMode() {
    setState(() {
      _create = !_create;
      _error = null;
      _info = null;
      _confirmController.clear();
    });
  }

  void _openPasswordReset() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PasswordResetScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return AuthChrome(
      onBack: () => Navigator.of(context).pop(),
      child: !state.authAvailable
          ? _NotConfigured(audience: widget.audience)
          : _buildForm(context, state.isSignedIn),
    );
  }

  Widget _buildForm(BuildContext context, bool alreadySignedIn) {
    final title = _isTherapist
        ? _create
              ? 'Start a therapist\napplication.'
              : 'Therapist\naccess.'
        : _create
        ? 'A real account\nfor this space.'
        : 'Your care space,\nheld privately.';

    final subtitle = _isTherapist
        ? _create
              ? 'Create an account first. Verification is a separate human '
                    'process, and no client list or sessions are shown until '
                    'approval and live-care sign-off.'
              : 'Sign in to check your application. No client list, matching, '
                    'availability or sessions are shown until verification and '
                    'live-care sign-off.'
        : _create
        ? 'Create an email account for this device. Your pseudonym and '
              'wellness data stay local in this build.'
        : 'Sign in to the account linked to this space. Your local wellness '
              'data stays on this device in this build.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(_isTherapist ? 'For therapists' : 'For clients'),
        const SizedBox(height: 10),
        Text(
          title,
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          subtitle,
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            Tag(
              text: _isTherapist ? 'Separate therapist entry' : 'Client entry',
              color: AppColors.forest,
              background: AppColors.sageSoft,
              icon: _isTherapist
                  ? Icons.badge_outlined
                  : Icons.person_outline_rounded,
            ),
            const Tag(
              text: 'Email + password',
              color: AppColors.clay,
              background: AppColors.claySoft,
              icon: Icons.lock_outline_rounded,
            ),
          ],
        ),
        if (alreadySignedIn) ...[
          const SizedBox(height: 16),
          const SafetyNote(
            text:
                'You are already signed in. This form signs in another account '
                'on this device; that is not recommended while local data is '
                'present.',
            icon: Icons.info_outline_rounded,
            color: AppColors.amberSoft,
            iconColor: AppColors.amber,
          ),
        ],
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
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'you@example.com',
                    prefixIcon: Icon(Icons.alternate_email_rounded, size: 18),
                  ),
                  validator: _emailValidator,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  enabled: !_busy,
                  obscureText: _obscurePassword,
                  textInputAction: _create
                      ? TextInputAction.next
                      : TextInputAction.done,
                  autofillHints: [
                    _create
                        ? AutofillHints.newPassword
                        : AutofillHints.password,
                  ],
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: _create ? 'At least 8 characters' : null,
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      tooltip: _obscurePassword
                          ? 'Show password'
                          : 'Hide password',
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                      ),
                    ),
                  ),
                  validator: _passwordValidator,
                  onFieldSubmitted: _create ? null : (_) => _submit(),
                ),
                if (_create) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _confirmController,
                    enabled: !_busy,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    decoration: const InputDecoration(
                      labelText: 'Confirm password',
                      prefixIcon: Icon(Icons.lock_reset_rounded, size: 18),
                    ),
                    validator: _confirmValidator,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: _adultConfirmed,
                        onChanged: _busy
                            ? null
                            : (value) => setState(
                                () => _adultConfirmed = value ?? false,
                              ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 11),
                          child: Text(
                            'I am 18 or older and understand this is not an '
                            'emergency service.',
                            style: AppTheme.sans(
                              12,
                              color: AppColors.body,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  _MessageCard(
                    text: _error!,
                    color: AppColors.dangerSoft,
                    iconColor: AppColors.danger,
                    icon: Icons.error_outline_rounded,
                  ),
                ],
                if (_info != null) ...[
                  const SizedBox(height: 14),
                  _MessageCard(
                    text: _info!,
                    color: AppColors.amberSoft,
                    iconColor: AppColors.amber,
                    icon: Icons.mark_email_unread_outlined,
                  ),
                ],
                const SizedBox(height: 20),
                GradientButton(
                  label: _create ? 'Create account' : 'Sign in',
                  onPressed: _busy ? null : _submit,
                  loading: _busy,
                  icon: _create
                      ? Icons.person_add_alt_1_rounded
                      : Icons.login_rounded,
                ),
                if (!_create) ...[
                  const SizedBox(height: 2),
                  Center(
                    child: TextButton(
                      onPressed: _busy ? null : _openPasswordReset,
                      child: const Text('Forgot password?'),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: _busy ? null : _toggleMode,
                    child: Text(
                      _create
                          ? 'Already have an account? Sign in'
                          : _isTherapist
                          ? 'New therapist? Create an account'
                          : 'New here? Create an account',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const SafetyNote(
          text:
              'Accounts are only for access and role. No client list, matching, '
              'availability or live session is available from this screen.',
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

class _NotConfigured extends StatelessWidget {
  const _NotConfigured({required this.audience});

  final AuthAudience audience;

  @override
  Widget build(BuildContext context) {
    final therapist = audience == AuthAudience.therapist;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(therapist ? 'For therapists' : 'For clients'),
        const SizedBox(height: 10),
        Text(
          'Accounts are not\nconfigured yet.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          therapist
              ? 'The separate therapist entry is built, but this review build '
                    'has no real account backend. No therapist account is '
                    'created, and no client list or sessions exist.'
              : 'The client account entry is built, but this review build has '
                    'no real account backend. No email or password is collected '
                    'and no account is created.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        SoftCard(
          color: AppColors.amberSoft,
          borderColor: AppColors.amber.withValues(alpha: 0.25),
          padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.lock_clock_rounded,
                    size: 20,
                    color: AppColors.amber,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'What is still required',
                      style: AppTheme.sans(
                        13.5,
                        weight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Text(
                'A configured secure backend, signed owner decisions, a DPIA, '
                'row-level security evidence and a human therapist-verification '
                'process. Until then this screen deliberately has no form.',
                style: AppTheme.sans(12.5, color: AppColors.body, height: 1.55),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SafetyNote(
          text:
              'The local-first client space still works without an account. '
              'Nothing on this screen is a live care service.',
          icon: Icons.info_outline_rounded,
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          icon: const Icon(Icons.arrow_back_rounded, size: 17),
          label: const Text('Back to the review build'),
        ),
      ],
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.text,
    required this.color,
    required this.iconColor,
    required this.icon,
  });

  final String text;
  final Color color;
  final Color iconColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: iconColor),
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

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/auth_service.dart';
import '../../models/account.dart';
import '../../state/app_scope.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import 'auth_chrome.dart';
import 'auth_screen.dart';
import 'therapist_status_screen.dart';

/// The authenticated therapist application.
///
/// This form stores application details only. It cannot upload identity or
/// licence documents, and it cannot set a verification status.
class TherapistApplicationScreen extends StatefulWidget {
  const TherapistApplicationScreen({super.key});

  @override
  State<TherapistApplicationScreen> createState() =>
      _TherapistApplicationScreenState();
}

class _TherapistApplicationScreenState
    extends State<TherapistApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _professionalBody = TextEditingController();
  final _registrationNumber = TextEditingController();
  final _country = TextEditingController();
  final _languages = TextEditingController();
  final _focusAreas = TextEditingController();
  final _years = TextEditingController();

  bool _consent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _fullName.dispose();
    _professionalBody.dispose();
    _registrationNumber.dispose();
    _country.dispose();
    _languages.dispose();
    _focusAreas.dispose();
    _years.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if ((value ?? '').trim().isEmpty) return 'Enter $label.';
    return null;
  }

  String? _listRequired(String? value, String label) {
    if (_splitList(value ?? '').isEmpty) return 'Enter at least one $label.';
    return null;
  }

  String? _yearsValidator(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return null;
    final years = int.tryParse(raw);
    if (years == null || years < 0 || years > 70) {
      return 'Enter a number between 0 and 70.';
    }
    return null;
  }

  List<String> _splitList(String value) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    if (!_consent) {
      setState(() {
        _error =
            'Confirm that these details may be stored for verification before '
            'submitting.';
      });
      return;
    }

    setState(() => _busy = true);
    final state = AppScope.of(context);
    final draft = TherapistApplicationDraft(
      fullName: _fullName.text,
      professionalBody: _professionalBody.text,
      registrationNumber: _registrationNumber.text,
      country: _country.text,
      languages: _splitList(_languages.text),
      focusAreas: _splitList(_focusAreas.text),
      yearsExperience: int.tryParse(_years.text.trim()),
    );

    try {
      await state.submitTherapistApplication(draft);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const TherapistStatusScreen()),
      );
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
        _error = 'Could not submit the application. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return AuthChrome(
      onBack: () => Navigator.of(context).pop(),
      child: !state.authAvailable
          ? _NotConfigured(onBack: () => Navigator.of(context).pop())
          : !state.isSignedIn
          ? _SignInFirst(
              onBack: () => Navigator.of(context).pop(),
              onSignIn: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const AuthScreen(audience: AuthAudience.therapist),
                  ),
                );
              },
            )
          : state.therapistApplication != null
          ? _AlreadyApplied(
              onBack: () => Navigator.of(context).pop(),
              onView: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => const TherapistStatusScreen(),
                  ),
                );
              },
            )
          : _buildForm(state.accountEmail),
    );
  }

  Widget _buildForm(String? email) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Therapist verification'),
        const SizedBox(height: 10),
        Text(
          'Your application.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'These details go to the verification team. They do not make you a '
          'verified therapist, create a client list, or enable sessions. '
          'Verification is a human process.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        if (email != null && email.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Signed in as $email',
            style: AppTheme.sans(11.5, color: AppColors.muted),
          ),
        ],
        const SizedBox(height: 20),
        const SafetyNote(
          text:
              'Do not upload or send identity or licence documents here. '
              'Documents are requested only through the secure verification '
              'route after this first step.',
          icon: Icons.no_photography_outlined,
          color: AppColors.amberSoft,
          iconColor: AppColors.amber,
        ),
        const SizedBox(height: 20),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _fullName,
                enabled: !_busy,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                decoration: const InputDecoration(
                  labelText: 'Full name as registered',
                  prefixIcon: Icon(Icons.badge_outlined, size: 18),
                ),
                validator: (value) => _required(value, 'your full name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _professionalBody,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Professional body or licence category',
                  hintText: 'e.g. clinical psychologist',
                  prefixIcon: Icon(Icons.account_balance_outlined, size: 18),
                ),
                validator: (value) =>
                    _required(value, 'your professional body'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _registrationNumber,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Registration or licence number',
                  helperText:
                      'Stored for verification; not shown in a public profile.',
                  prefixIcon: Icon(Icons.numbers_rounded, size: 18),
                ),
                validator: (value) =>
                    _required(value, 'your registration number'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _country,
                enabled: !_busy,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Country and state of practice',
                  prefixIcon: Icon(Icons.place_outlined, size: 18),
                ),
                validator: (value) =>
                    _required(value, 'your practice location'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _languages,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Languages',
                  hintText: 'English, Yoruba, Igbo',
                  helperText: 'Separate with commas.',
                  prefixIcon: Icon(Icons.translate_rounded, size: 18),
                ),
                validator: (value) => _listRequired(value, 'language'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _focusAreas,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Areas of focus',
                  hintText: 'Anxiety, grief, family, sleep',
                  helperText: 'Separate with commas.',
                  prefixIcon: Icon(Icons.spa_outlined, size: 18),
                ),
                validator: (value) => _listRequired(value, 'area of focus'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _years,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Years of experience (optional)',
                  prefixIcon: Icon(Icons.timeline_rounded, size: 18),
                ),
                validator: _yearsValidator,
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _consent,
                    onChanged: _busy
                        ? null
                        : (value) => setState(() => _consent = value ?? false),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 11),
                      child: Text(
                        'I consent to Ìwòsàn storing these application details '
                        'for verification. I understand this is not an approval '
                        'and no client data is available from this application.',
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
              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: AppColors.dangerSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: AppTheme.sans(12, color: AppColors.ink, height: 1.5),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              GradientButton(
                label: 'Submit application',
                onPressed: _busy ? null : _submit,
                loading: _busy,
                icon: Icons.send_outlined,
              ),
              const SizedBox(height: 12),
              const SafetyNote(
                text:
                    'No automatic approval. No client list, matching, '
                    'availability or session is created by this application.',
                icon: Icons.lock_clock_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotConfigured extends StatelessWidget {
  const _NotConfigured({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Therapist verification'),
        const SizedBox(height: 10),
        Text(
          'Applications are not\nconfigured yet.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'This review build has no account backend, so it cannot store a '
          'therapist application. No application is created.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded, size: 17),
          label: const Text('Back'),
        ),
      ],
    );
  }
}

class _SignInFirst extends StatelessWidget {
  const _SignInFirst({required this.onBack, required this.onSignIn});

  final VoidCallback onBack;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Therapist verification'),
        const SizedBox(height: 10),
        Text(
          'Sign in first.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'A therapist application needs a real account so only you and the '
          'verification team can see it. Use the separate therapist entry.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        GradientButton(
          label: 'Go to therapist sign-in',
          onPressed: onSignIn,
          icon: Icons.login_rounded,
        ),
        const SizedBox(height: 8),
        TextButton(onPressed: onBack, child: const Text('Back')),
      ],
    );
  }
}

class _AlreadyApplied extends StatelessWidget {
  const _AlreadyApplied({required this.onBack, required this.onView});

  final VoidCallback onBack;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Therapist verification'),
        const SizedBox(height: 10),
        Text(
          'Application on file.',
          style: AppTheme.display(30, height: 1.08, letterSpacing: -0.8),
        ),
        const SizedBox(height: 14),
        Text(
          'This account already has a therapist application. Open the status '
          'screen to see the recorded state. The app cannot approve it.',
          style: AppTheme.sans(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 20),
        GradientButton(
          label: 'View application status',
          onPressed: onView,
          icon: Icons.fact_check_outlined,
        ),
        const SizedBox(height: 8),
        TextButton(onPressed: onBack, child: const Text('Back')),
      ],
    );
  }
}

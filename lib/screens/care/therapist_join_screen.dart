import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';
import '../../state/app_scope.dart';
import '../../widgets/brand.dart';
import '../../widgets/page.dart';
import '../../widgets/safety_note.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/tag.dart';
import '../../widgets/warm_background.dart';
import '../auth/auth_screen.dart';
import '../crisis/crisis_screen.dart';

/// The public therapist entry page.
///
/// The page can be opened without creating an individual profile. An
/// application is possible only when either the gated account backend is
/// configured and enabled, or an external destination is supplied at build
/// time:
///
/// `--dart-define=THERAPIST_APPLICATION_URL=https://...`
/// or
/// `--dart-define=THERAPIST_APPLICATION_EMAIL=therapists@example.com`
///
/// Without an account backend or destination the button stays disabled. The app
/// never pretends an application was received.
const _applicationUrl = String.fromEnvironment('THERAPIST_APPLICATION_URL');
const _applicationEmail = String.fromEnvironment('THERAPIST_APPLICATION_EMAIL');

class TherapistJoinScreen extends StatelessWidget {
  const TherapistJoinScreen({
    super.key,
    this.applicationUrl = _applicationUrl,
    this.applicationEmail = _applicationEmail,
  });

  final String applicationUrl;
  final String applicationEmail;

  Uri? _applicationUri() {
    final url = applicationUrl.trim();
    if (url.isNotEmpty) {
      final parsed = Uri.tryParse(url);
      if (parsed != null &&
          (parsed.scheme == 'https' || parsed.scheme == 'http')) {
        return parsed;
      }
    }

    final email = applicationEmail.trim();
    if (email.contains('@') && !email.contains(' ')) {
      return Uri(
        scheme: 'mailto',
        path: email,
        queryParameters: {
          'subject': 'Ìwòsàn therapist pilot — application enquiry',
          'body':
              'Hello Ìwòsàn team,\n\n'
              'I am a licensed therapist interested in the pilot.\n\n'
              'Name:\n'
              'Professional body / registration category:\n'
              'Country / state of practice:\n'
              'Languages:\n'
              'Areas of focus:\n'
              'Availability:\n\n'
              'Please send me the secure application and document-upload link. '
              'I understand this is an enquiry, not an approval, and I will '
              'not send identity or licence documents by ordinary email.\n',
        },
      );
    }
    return null;
  }

  Future<void> _openApplication(BuildContext context) async {
    final uri = _applicationUri();
    if (uri == null) return;

    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open the application route. Try again later.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openSupport(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CrisisScreen()));
  }

  void _openTherapistAuth(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AuthScreen(audience: AuthAudience.therapist),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 420;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final hasRoute = _applicationUri() != null;
    final authAvailable = AppScope.maybeOf(context)?.authAvailable ?? false;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: WarmBackground(
        child: SafeArea(
          child: AppPage(
            maxWidth: 780,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (largeText)
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Back',
                        icon: const Icon(Icons.arrow_back_rounded, size: 20),
                      )
                    else
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_rounded, size: 16),
                        label: const Text('Back'),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 38),
                          textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                        ),
                      ),
                    const SizedBox(width: 2),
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
                const SizedBox(height: 24),
                const SectionLabel('For therapists'),
                const SizedBox(height: 10),
                Text(
                  'Join the therapist pilot.',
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
                    'A small, verified pilot — not an open marketplace. We are '
                    'looking for licensed therapists who can hold a safe, '
                    'culturally rooted space for people in Nigeria.',
                    style: AppTheme.sans(
                      14,
                      color: AppColors.body,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    Tag(
                      text: 'Closed pilot',
                      color: AppColors.forest,
                      background: AppColors.sageSoft,
                    ),
                    Tag(
                      text: 'Verification required',
                      color: AppColors.clay,
                      background: AppColors.claySoft,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SoftCard(
                  color: AppColors.cream.withValues(alpha: 0.92),
                  borderColor: AppColors.line,
                  padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Already have a therapist account?',
                        style: AppTheme.sans(
                          13.5,
                          weight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sign in to check your application status. This is a '
                        'separate entry from client sign-in. No client list or '
                        'sessions are shown until verification and live-care '
                        'sign-off.',
                        style: AppTheme.sans(
                          12,
                          color: AppColors.body,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _openTherapistAuth(context),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          icon: const Icon(Icons.login_rounded, size: 17),
                          label: const Text('Therapist sign in'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SoftCard(
                  color: AppColors.sageSoft,
                  borderColor: AppColors.sageLight,
                  padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Why this space exists',
                        style: AppTheme.sans(
                          13,
                          weight: FontWeight.w700,
                          color: AppColors.forestDeep,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'People should be able to find a real, verified '
                        'therapist without an open directory that anyone can '
                        'join. This space is built around verification, '
                        'language, faith lens and a staffed safety route.',
                        style: AppTheme.sans(
                          12,
                          color: AppColors.body,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionLabel('How joining works'),
                const SizedBox(height: 10),
                const _JoinStep(
                  number: '1',
                  title: 'Send a short enquiry',
                  body:
                      'Tell us your profession, registration category, '
                      'languages, focus and availability. No documents yet.',
                ),
                const _JoinStep(
                  number: '2',
                  title: 'Verification',
                  body:
                      'The clinical partner checks your licence, identity, '
                      'indemnity insurance and references through a secure '
                      'route.',
                ),
                const _JoinStep(
                  number: '3',
                  title: 'Interview and agreement',
                  body:
                      'Scope of practice, supervision, safeguarding, emergency '
                      'escalation, confidentiality and data protection.',
                ),
                const _JoinStep(
                  number: '4',
                  title: 'Profile and onboarding',
                  body:
                      'A verified profile, a test call and a safety drill. Only '
                      'then do you appear in the therapist space.',
                ),
                const SizedBox(height: 20),
                const SectionLabel('What you will need'),
                const SizedBox(height: 10),
                const _Requirement(
                  text:
                      'A current licence or registration with the relevant '
                      'Nigerian professional body.',
                ),
                const _Requirement(
                  text:
                      'Government identity and indemnity insurance for the '
                      'pilot.',
                ),
                const _Requirement(
                  text:
                      'Two professional references and a supervision '
                      'arrangement.',
                ),
                const _Requirement(
                  text:
                      'A commitment to the crisis protocol, no recording by '
                      'default and no off-platform contact.',
                ),
                const SizedBox(height: 20),
                SoftCard(
                  padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authAvailable
                            ? 'Apply through a therapist account'
                            : hasRoute
                            ? 'Start your application'
                            : 'Applications are not open yet',
                        style: AppTheme.sans(
                          14,
                          weight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        authAvailable
                            ? 'Create or sign in to a therapist account, then '
                                  'submit the first application details. No '
                                  'documents are requested here, and no client '
                                  'list or sessions are created.'
                            : hasRoute
                            ? 'The first step is a short enquiry. Identity and '
                                  'licence documents are requested only through '
                                  'the verified route, not ordinary email.'
                            : 'The public entry is ready. Applications open '
                                  'when the pilot has a named clinical partner '
                                  'and a secure verification route.',
                        style: AppTheme.sans(
                          12,
                          color: AppColors.body,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: authAvailable
                            ? () => _openTherapistAuth(context)
                            : hasRoute
                            ? () => _openApplication(context)
                            : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          textStyle: AppTheme.sans(12, weight: FontWeight.w700),
                        ),
                        icon: Icon(
                          authAvailable
                              ? Icons.assignment_outlined
                              : hasRoute
                              ? Icons.open_in_new_rounded
                              : Icons.lock_clock_rounded,
                          size: 17,
                        ),
                        label: Text(
                          authAvailable
                              ? 'Start therapist application'
                              : hasRoute
                              ? 'Start application'
                              : 'Applications not open yet',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No self-serve listing. No payment to join. No '
                        'guarantee of clients.',
                        style: AppTheme.sans(
                          10.5,
                          color: AppColors.muted,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const SafetyNote(
                  text:
                      'This page is for therapists. If you need urgent support '
                      'for yourself, use Talk now.',
                  icon: Icons.favorite_border_rounded,
                  compact: true,
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => _openSupport(context),
                  icon: const Icon(Icons.support_agent_rounded, size: 16),
                  label: const Text('Talk now'),
                ),
                const SizedBox(height: 18),
                Text(
                  'The therapist space and video sessions are not live. This '
                  'page is information and an application entry; the clinical '
                  'service opens only after a named clinical partner and a '
                  'verified care route are in place.',
                  style: AppTheme.sans(
                    10.5,
                    color: AppColors.muted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _JoinStep extends StatelessWidget {
  const _JoinStep({
    required this.number,
    required this.title,
    required this.body,
  });

  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.forest,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              number,
              style: AppTheme.sans(
                11,
                weight: FontWeight.w800,
                color: AppColors.paper,
              ),
            ),
          ),
          const SizedBox(width: 10),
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
                  body,
                  style: AppTheme.sans(12, color: AppColors.body, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Requirement extends StatelessWidget {
  const _Requirement({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(
              Icons.check_circle_outline_rounded,
              size: 16,
              color: AppColors.forest,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTheme.sans(12, color: AppColors.body, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

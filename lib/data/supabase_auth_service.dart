import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_config.dart';
import '../models/account.dart';
import 'auth_service.dart';
import 'supabase_bootstrap.dart';

/// Supabase email/password auth plus the therapist-application table.
///
/// Security boundaries:
/// - No service-role key exists in the client.
/// - Account creation never grants a therapist role.
/// - Application inserts are constrained to `status = 'pending'` by RLS.
/// - A verified therapist is still not given client data or live sessions by
///   this build; those require separate, signed operational controls.
class SupabaseAuthService implements AuthService {
  const SupabaseAuthService();

  @override
  bool get isAvailable => SupabaseConfig.isAuthConfigured;

  @override
  Stream<AuthSessionEvent> get authEvents async* {
    if (!isAvailable) return;
    final client = await _client();
    yield* client.auth.onAuthStateChange.map((state) {
      final user = state.session?.user;
      final identity = user == null || user.isAnonymous
          ? null
          : _identity(user);
      final type = switch (state.event) {
        AuthChangeEvent.signedOut => AuthSessionEventType.signedOut,
        AuthChangeEvent.userUpdated => AuthSessionEventType.userUpdated,
        AuthChangeEvent.passwordRecovery =>
          AuthSessionEventType.passwordRecovery,
        _ => AuthSessionEventType.sessionChanged,
      };
      return AuthSessionEvent(type, identity: identity);
    });
  }

  Future<SupabaseClient> _client() async {
    if (!isAvailable) {
      throw const AuthServiceException(
        'Account access is not configured in this build.',
      );
    }

    try {
      final client = await SupabaseBootstrap.initialize();
      if (client == null) {
        throw const AuthServiceException(
          'Account access is not configured in this build.',
        );
      }
      return client;
    } on AuthServiceException {
      rethrow;
    } catch (_) {
      throw const AuthServiceException(
        'Account access could not start. Check the connection and try again.',
      );
    }
  }

  @override
  Future<AuthIdentity?> currentIdentity() async {
    if (!isAvailable) return null;
    final client = await _client();
    final user = client.auth.currentUser;
    if (user == null || user.isAnonymous) return null;
    return _identity(user);
  }

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final client = await _client();
    try {
      final response = await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (response.session == null || user == null) {
        throw const AuthServiceException(
          'Sign-in did not return a session. Confirm your email and try again.',
        );
      }
      return AuthResult.signedIn(_identity(user));
    } on AuthServiceException {
      rethrow;
    } on AuthException catch (error) {
      throw AuthServiceException(_friendlyAuthMessage(error));
    } catch (_) {
      throw const AuthServiceException(
        'Could not sign in. Check the connection and try again.',
      );
    }
  }

  @override
  Future<AuthResult> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  }) async {
    final client = await _client();
    final redirect = SupabaseConfig.authRedirectUrl.trim();
    try {
      final response = await client.auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: redirect.isEmpty ? null : redirect,
        data: metadata,
      );
      final user = response.user;
      if (response.session == null || user == null) {
        return const AuthResult.needsEmailConfirmation(
          message:
              'Check your email to confirm the account, then sign in. Nothing '
              'is verified automatically.',
        );
      }
      return AuthResult.signedIn(_identity(user));
    } on AuthException catch (error) {
      throw AuthServiceException(_friendlyAuthMessage(error));
    } catch (_) {
      throw const AuthServiceException(
        'Could not create the account. Check the connection and try again.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    if (!isAvailable) return;
    final client = await _client();
    if (client.auth.currentSession == null) return;
    try {
      await client.auth.signOut();
    } on AuthException catch (error) {
      throw AuthServiceException(_friendlyAuthMessage(error));
    } catch (_) {
      throw const AuthServiceException(
        'Could not sign out. Check the connection and try again.',
      );
    }
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    final client = await _client();
    final redirect = SupabaseConfig.authRedirectUrl.trim();
    try {
      await client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: redirect.isEmpty ? null : redirect,
      );
    } on AuthException catch (error) {
      throw AuthServiceException(_friendlyAuthMessage(error));
    } catch (_) {
      throw const AuthServiceException(
        'Could not send the reset email. Check the connection and try again.',
      );
    }
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    final client = await _client();
    final user = client.auth.currentUser;
    if (user == null || user.isAnonymous) {
      throw const AuthServiceException(
        'Sign in again before changing the password.',
      );
    }

    try {
      await client.auth.updateUser(UserAttributes(password: newPassword));
    } on AuthException catch (error) {
      throw AuthServiceException(_friendlyAuthMessage(error));
    } catch (_) {
      throw const AuthServiceException(
        'Could not update the password. Check the connection and try again.',
      );
    }
  }

  @override
  Future<TherapistApplication?> fetchTherapistApplication() async {
    final client = await _client();
    final user = client.auth.currentUser;
    if (user == null || user.isAnonymous) {
      throw const AuthServiceException(
        'Sign in before checking a therapist application.',
      );
    }

    try {
      final row = await client
          .from('therapist_applications')
          .select(
            'id, user_id, status, full_name, professional_body, '
            'registration_number, country, languages, focus_areas, '
            'consent_version, consented_at, years_experience, created_at, '
            'updated_at, reviewed_at',
          )
          .eq('user_id', user.id)
          .maybeSingle();
      if (row == null) return null;
      return TherapistApplication.fromRow(row);
    } on PostgrestException catch (error) {
      throw AuthServiceException(_friendlyPostgrestMessage(error));
    } catch (_) {
      throw const AuthServiceException(
        'Could not load the therapist application. Try again.',
      );
    }
  }

  @override
  Future<TherapistApplication> submitTherapistApplication(
    TherapistApplicationDraft draft,
  ) async {
    final client = await _client();
    final user = client.auth.currentUser;
    if (user == null || user.isAnonymous) {
      throw const AuthServiceException(
        'Sign in before submitting a therapist application.',
      );
    }

    try {
      await client.from('therapist_applications').insert({
        'user_id': user.id,
        ...draft.toRow(),
      });
      final application = await fetchTherapistApplication();
      if (application == null) {
        throw const AuthServiceException(
          'The application was saved, but could not be read back. Refresh the '
          'status before trying again.',
        );
      }
      return application;
    } on AuthServiceException {
      rethrow;
    } on PostgrestException catch (error) {
      throw AuthServiceException(_friendlyPostgrestMessage(error));
    } catch (_) {
      throw const AuthServiceException(
        'Could not submit the therapist application. Try again.',
      );
    }
  }

  AuthIdentity _identity(User user) {
    return AuthIdentity(
      id: user.id,
      email: user.email,
      isAnonymous: user.isAnonymous,
      audience: AccountAudience.fromStorage(
        user.userMetadata?['account_audience'],
      ),
    );
  }

  String _friendlyAuthMessage(AuthException error) {
    final message = error.message.toLowerCase();
    if (message.contains('invalid login credentials')) {
      return 'Email or password is incorrect.';
    }
    if (message.contains('email not confirmed')) {
      return 'Confirm your email before signing in.';
    }
    if (message.contains('user already registered') ||
        message.contains('already been registered')) {
      return 'An account with this email already exists. Sign in instead.';
    }
    if (message.contains('password should be') ||
        message.contains('weak password')) {
      return 'Use a password of at least 8 characters.';
    }
    if (message.contains('different from the old password') ||
        message.contains('same password')) {
      return 'Choose a password that is different from the current one.';
    }
    if (message.contains('jwt expired') ||
        message.contains('session') ||
        message.contains('not authenticated')) {
      return 'Your session has expired. Sign in again.';
    }
    if (message.contains('rate limit') ||
        message.contains('too many requests')) {
      return 'Too many attempts. Wait a moment, then try again.';
    }
    if (message.contains('signups not allowed') ||
        message.contains('email signups are disabled')) {
      return 'Email account creation is not enabled for this build.';
    }
    return 'The account request could not be completed. Try again.';
  }

  String _friendlyPostgrestMessage(PostgrestException error) {
    if (error.code == '42P01') {
      return 'Therapist applications are not configured on the server yet.';
    }
    if (error.code == '23505') {
      return 'A therapist application already exists for this account.';
    }
    if (error.code == '42501') {
      return 'The server refused this application request. Check the account '
          'and row-level security policies.';
    }
    return 'The therapist application request could not be completed.';
  }
}

import '../models/account.dart';

/// A session event that affects the app's signed-in view.
///
/// The app does not use this stream to grant roles or create accounts. It only
/// clears a stale session or refreshes the email shown after a server-side
/// change.
enum AuthSessionEventType {
  signedOut,
  userUpdated,
  passwordRecovery,
  sessionChanged,
}

class AuthSessionEvent {
  const AuthSessionEvent(this.type, {this.identity});

  const AuthSessionEvent.signedOut()
    : type = AuthSessionEventType.signedOut,
      identity = null;

  final AuthSessionEventType type;
  final AuthIdentity? identity;
}

/// The account operations the app needs.
///
/// Keeping this interface small makes the role rules testable without a live
/// backend. The Supabase implementation is the only production implementation;
/// tests use an explicit fake and never point at a real project.
abstract class AuthService {
  bool get isAvailable;

  Stream<AuthSessionEvent> get authEvents;

  Future<AuthIdentity?> currentIdentity();

  Future<AuthResult> signIn({required String email, required String password});

  Future<AuthResult> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  });

  Future<void> signOut();

  /// Sends a reset link if the address belongs to an account. The caller must
  /// show the same response whether or not an account exists.
  Future<void> requestPasswordReset({required String email});

  /// Changes the password for the currently signed-in account.
  Future<void> updatePassword({required String newPassword});

  Future<TherapistApplication?> fetchTherapistApplication();

  Future<TherapistApplication> submitTherapistApplication(
    TherapistApplicationDraft draft,
  );
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

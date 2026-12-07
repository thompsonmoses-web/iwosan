import '../models/account.dart';

/// The account operations the app needs.
///
/// Keeping this interface small makes the role rules testable without a live
/// backend. The Supabase implementation is the only production implementation;
/// tests use an explicit fake and never point at a real project.
abstract class AuthService {
  bool get isAvailable;

  Future<AuthIdentity?> currentIdentity();

  Future<AuthResult> signIn({required String email, required String password});

  Future<AuthResult> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  });

  Future<void> signOut();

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

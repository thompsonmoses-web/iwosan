/// Supabase project configuration.
///
/// The URL and anon key are public client credentials. They are injected at
/// build time with `--dart-define` and never committed:
///
///   flutter build web \
///     --dart-define=SUPABASE_URL=https://PROJECT_REF.supabase.co \
///     --dart-define=SUPABASE_ANON_KEY=publishable-key \
///     --dart-define=AUTH_ENABLED=true
///
/// `AUTH_ENABLED` is deliberately a second switch. Supplying a project URL is
/// not enough to turn real accounts on: the owner decisions and privacy gates
/// must be signed first. Never use the `service_role` key in the Flutter client.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const bool authEnabled = bool.fromEnvironment('AUTH_ENABLED');
  static const String authRedirectUrl = String.fromEnvironment(
    'AUTH_REDIRECT_URL',
  );

  static bool get isConfigured =>
      url.trim().isNotEmpty && anonKey.trim().isNotEmpty;

  /// Real email/password accounts and therapist applications only become
  /// reachable when both the backend and the explicit auth switch are present.
  static bool get isAuthConfigured => isConfigured && authEnabled;
}

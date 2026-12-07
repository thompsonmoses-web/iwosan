/// Supabase project configuration.
///
/// The URL and anon key are public client credentials. They are injected at
/// build time with `--dart-define` and never committed:
///
///   flutter build web \
///     --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co \
///     --dart-define=SUPABASE_ANON_KEY=<anon-key>
///
/// Never use the `service_role` key in the Flutter client.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured =>
      url.trim().isNotEmpty && anonKey.trim().isNotEmpty;
}

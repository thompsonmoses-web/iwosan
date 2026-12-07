import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_config.dart';
import 'supabase_repository.dart';

/// Initializes the Supabase client once and, for the local-first cloud path,
/// ensures an installation has an anonymous session.
///
/// Account auth uses [initialize] directly and does not create an anonymous
/// user. The anonymous path remains only for the optional cloud-sync scaffold;
/// it is not a login and the app never presents it as one.
class SupabaseBootstrap {
  const SupabaseBootstrap._();

  static Future<SupabaseClient?>? _initialization;
  static Future<SupabaseRepository?>? _connection;

  /// Starts Supabase without creating a user or session.
  static Future<SupabaseClient?> initialize() {
    if (!SupabaseConfig.isConfigured) return Future.value(null);
    return _initialization ??= _initialize();
  }

  static Future<SupabaseClient?> _initialize() async {
    await Supabase.initialize(
      url: SupabaseConfig.url.trim(),
      publishableKey: SupabaseConfig.anonKey.trim(),
      debug: kDebugMode,
    );
    return Supabase.instance.client;
  }

  /// Returns the optional cloud repository, creating an anonymous session only
  /// when there is no session at all. Existing real-account sessions are kept.
  static Future<SupabaseRepository?> connect() {
    if (!SupabaseConfig.isConfigured) return Future.value(null);
    return _connection ??= _connect();
  }

  static Future<SupabaseRepository?> _connect() async {
    final client = await initialize();
    if (client == null) return null;

    final auth = client.auth;
    if (auth.currentSession == null) {
      await auth.signInAnonymously();
    }
    if (auth.currentUser == null) {
      throw StateError('Supabase anonymous sign-in did not return a user.');
    }
    return SupabaseRepository(client);
  }
}

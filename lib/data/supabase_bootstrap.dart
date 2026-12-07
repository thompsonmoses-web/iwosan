import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_config.dart';
import 'supabase_repository.dart';

/// Initializes Supabase and ensures the person has an anonymous session.
///
/// The app deliberately uses anonymous auth: there is no email, phone number or
/// public profile. Supabase still gives every installation a stable `auth.uid()`
/// so row-level security can scope each row to its owner.
class SupabaseBootstrap {
  const SupabaseBootstrap._();

  static Future<SupabaseRepository?>? _connection;

  static Future<SupabaseRepository?> connect() {
    if (!SupabaseConfig.isConfigured) return Future.value(null);
    return _connection ??= _connect();
  }

  static Future<SupabaseRepository?> _connect() async {
    await Supabase.initialize(
      url: SupabaseConfig.url.trim(),
      anonKey: SupabaseConfig.anonKey.trim(),
      debug: kDebugMode,
    );

    final client = Supabase.instance.client;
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

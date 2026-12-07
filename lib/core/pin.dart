import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// A deliberately small PIN helper for the local-first demo.
///
/// The PIN is never stored. A random salt and a SHA-256 digest are kept in
/// local storage so a casual inspection of the device does not reveal it.
/// Production should move this check behind the authenticated backend and
/// rate-limit attempts there.
String newPinSalt() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  return base64UrlEncode(bytes);
}

String hashPin(String pin, String salt) {
  return sha256.convert(utf8.encode('$salt:$pin')).toString();
}

bool isValidPin(String pin) => RegExp(r'^\d{4}$').hasMatch(pin);

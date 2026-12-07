/// Account and therapist-application models.
///
/// Authentication proves who the person is. A therapist application is kept
/// separate from that proof: creating an account never makes someone a verified
/// therapist. The app reads the application status from the server and never
/// trusts client-supplied role metadata.
enum TherapistVerificationStatus {
  pending,
  verified,
  rejected,
  withdrawn;

  static TherapistVerificationStatus fromStorage(Object? value) {
    return switch (value) {
      'verified' => TherapistVerificationStatus.verified,
      'rejected' => TherapistVerificationStatus.rejected,
      'withdrawn' => TherapistVerificationStatus.withdrawn,
      _ => TherapistVerificationStatus.pending,
    };
  }

  String get storageKey => name;
}

/// The entry point the person chose.
///
/// This only keeps the therapist entry separate from the client space. It is
/// not an authorisation decision. Verification still comes from the server-side
/// therapist application.
enum AccountAudience {
  client,
  therapist;

  static AccountAudience fromStorage(Object? value) {
    return value == 'therapist'
        ? AccountAudience.therapist
        : AccountAudience.client;
  }

  String get storageKey => name;
}

class AuthIdentity {
  const AuthIdentity({
    required this.id,
    this.email,
    this.isAnonymous = false,
    this.audience = AccountAudience.client,
  });

  final String id;
  final String? email;
  final bool isAnonymous;
  final AccountAudience audience;

  bool get isTherapistEntry => audience == AccountAudience.therapist;

  String get displayEmail {
    final value = email?.trim();
    return value == null || value.isEmpty ? 'No email on this account' : value;
  }
}

class AuthResult {
  const AuthResult.signedIn(AuthIdentity this.identity)
    : signedIn = true,
      message = null;

  const AuthResult.needsEmailConfirmation({this.message})
    : signedIn = false,
      identity = null;

  final bool signedIn;
  final AuthIdentity? identity;
  final String? message;
}

class TherapistApplicationDraft {
  const TherapistApplicationDraft({
    required this.fullName,
    required this.professionalBody,
    required this.registrationNumber,
    required this.country,
    required this.languages,
    required this.focusAreas,
    this.yearsExperience,
  });

  final String fullName;
  final String professionalBody;
  final String registrationNumber;
  final String country;
  final List<String> languages;
  final List<String> focusAreas;
  final int? yearsExperience;

  Map<String, dynamic> toRow() {
    return {
      'full_name': fullName.trim(),
      'professional_body': professionalBody.trim(),
      'registration_number': registrationNumber.trim(),
      'country': country.trim(),
      'languages': _cleanList(languages),
      'focus_areas': _cleanList(focusAreas),
      'years_experience': yearsExperience,
      'status': TherapistVerificationStatus.pending.storageKey,
    };
  }
}

class TherapistApplication {
  const TherapistApplication({
    required this.id,
    required this.userId,
    required this.status,
    required this.fullName,
    required this.professionalBody,
    required this.registrationNumber,
    required this.country,
    required this.languages,
    required this.focusAreas,
    this.consentVersion = 'therapist-application-v1',
    this.consentedAt,
    this.yearsExperience,
    this.createdAt,
    this.updatedAt,
    this.reviewedAt,
  });

  final String id;
  final String userId;
  final TherapistVerificationStatus status;
  final String fullName;
  final String professionalBody;
  final String registrationNumber;
  final String country;
  final List<String> languages;
  final List<String> focusAreas;
  final String consentVersion;
  final DateTime? consentedAt;
  final int? yearsExperience;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? reviewedAt;

  bool get isPending => status == TherapistVerificationStatus.pending;
  bool get isVerified => status == TherapistVerificationStatus.verified;
  bool get isRejected => status == TherapistVerificationStatus.rejected;
  bool get isWithdrawn => status == TherapistVerificationStatus.withdrawn;

  String get statusLabel => switch (status) {
    TherapistVerificationStatus.pending => 'Pending verification',
    TherapistVerificationStatus.verified => 'Verified',
    TherapistVerificationStatus.rejected => 'Not approved',
    TherapistVerificationStatus.withdrawn => 'Withdrawn',
  };

  String get statusDetail => switch (status) {
    TherapistVerificationStatus.pending =>
      'Your details are with the verification team. No client list, matching, '
          'availability or sessions are available while this is pending.',
    TherapistVerificationStatus.verified =>
      'Your therapist account is verified. The live therapist workspace, '
          'client list, booking and sessions are not enabled in this build.',
    TherapistVerificationStatus.rejected =>
      'This application was not approved. Verification is a human decision; '
          'the app never approves an application automatically.',
    TherapistVerificationStatus.withdrawn =>
      'This application was withdrawn. No client data or sessions are '
          'available from a withdrawn application.',
  };

  factory TherapistApplication.fromRow(Map<String, dynamic> row) {
    return TherapistApplication(
      id: (row['id'] as String?) ?? '',
      userId: (row['user_id'] as String?) ?? '',
      status: TherapistVerificationStatus.fromStorage(row['status']),
      fullName: (row['full_name'] as String?) ?? '',
      professionalBody: (row['professional_body'] as String?) ?? '',
      registrationNumber: (row['registration_number'] as String?) ?? '',
      country: (row['country'] as String?) ?? '',
      languages: _stringList(row['languages']),
      focusAreas: _stringList(row['focus_areas']),
      consentVersion:
          (row['consent_version'] as String?) ?? 'therapist-application-v1',
      consentedAt: _dateOrNull(row['consented_at']),
      yearsExperience: _intOrNull(row['years_experience']),
      createdAt: _dateOrNull(row['created_at']),
      updatedAt: _dateOrNull(row['updated_at']),
      reviewedAt: _dateOrNull(row['reviewed_at']),
    );
  }
}

List<String> _stringList(Object? value) {
  if (value is List) {
    return value
        .whereType<String>()
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
  return const [];
}

List<String> _cleanList(Iterable<String> values) {
  final seen = <String>{};
  final cleaned = <String>[];
  for (final value in values) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) continue;
    final key = trimmed.toLowerCase();
    if (seen.add(key)) cleaned.add(trimmed);
  }
  return cleaned;
}

int? _intOrNull(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

DateTime? _dateOrNull(Object? value) {
  if (value is String) return DateTime.tryParse(value);
  return null;
}

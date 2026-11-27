import 'consent_record.dart';

class UserProfile {
  const UserProfile({
    required this.pseudonym,
    required this.createdAt,
    required this.consents,
    this.ageVerified = true,
    this.onboardingComplete = true,
  });

  final String pseudonym;
  final DateTime createdAt;
  final List<ConsentRecord> consents;
  final bool ageVerified;
  final bool onboardingComplete;

  bool hasActiveConsent(ConsentType type) {
    return consents.any((record) => record.type == type && record.active);
  }

  bool get hasRequiredConsents {
    return ConsentType.values
        .where((type) => type.isRequired)
        .every(hasActiveConsent);
  }

  String get initial {
    final trimmed = pseudonym.trim();
    return trimmed.isEmpty ? 'You' : trimmed.substring(0, 1).toUpperCase();
  }

  UserProfile copyWith({
    String? pseudonym,
    List<ConsentRecord>? consents,
    bool? ageVerified,
    bool? onboardingComplete,
  }) {
    return UserProfile(
      pseudonym: pseudonym ?? this.pseudonym,
      createdAt: createdAt,
      consents: consents ?? this.consents,
      ageVerified: ageVerified ?? this.ageVerified,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }

  Map<String, dynamic> toJson() => {
    'pseudonym': pseudonym,
    'createdAt': createdAt.toIso8601String(),
    'consents': consents.map((record) => record.toJson()).toList(),
    'ageVerified': ageVerified,
    'onboardingComplete': onboardingComplete,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawConsents = json['consents'] as List<dynamic>? ?? const [];
    return UserProfile(
      pseudonym: json['pseudonym'] as String? ?? 'Friend',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      consents: rawConsents
          .whereType<Map<String, dynamic>>()
          .map(ConsentRecord.fromJson)
          .toList(),
      ageVerified: json['ageVerified'] as bool? ?? false,
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
    );
  }
}

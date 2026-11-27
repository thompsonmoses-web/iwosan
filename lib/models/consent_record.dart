/// The consent surfaces required before an anonymous account can be created.
enum ConsentType { terms, privacy, wellness, research }

extension ConsentTypeDetails on ConsentType {
  String get storageKey => switch (this) {
    ConsentType.terms => 'terms',
    ConsentType.privacy => 'privacy',
    ConsentType.wellness => 'wellness',
    ConsentType.research => 'research',
  };

  String get title => switch (this) {
    ConsentType.terms => 'Terms of use',
    ConsentType.privacy => 'Privacy notice',
    ConsentType.wellness => 'Wellness disclaimer',
    ConsentType.research => 'Optional research',
  };

  String get summary => switch (this) {
    ConsentType.terms =>
      'The basic rules for using Ìwòsàn, including the 18+ age requirement.',
    ConsentType.privacy =>
      'How your data is handled, stored and deleted — in plain language.',
    ConsentType.wellness =>
      'Ìwòsàn is not a therapist, a diagnosis, or an emergency service.',
    ConsentType.research =>
      'Use de-identified data to improve care. Always off by default.',
  };

  bool get isRequired => this != ConsentType.research;
}

class ConsentRecord {
  const ConsentRecord({
    required this.type,
    required this.version,
    required this.grantedAt,
    this.withdrawnAt,
  });

  final ConsentType type;
  final String version;
  final DateTime grantedAt;
  final DateTime? withdrawnAt;

  bool get active => withdrawnAt == null;

  Map<String, dynamic> toJson() => {
    'type': type.storageKey,
    'version': version,
    'grantedAt': grantedAt.toIso8601String(),
    'withdrawnAt': withdrawnAt?.toIso8601String(),
  };

  factory ConsentRecord.fromJson(Map<String, dynamic> json) {
    return ConsentRecord(
      type: ConsentType.values.firstWhere(
        (type) => type.storageKey == json['type'],
        orElse: () => ConsentType.terms,
      ),
      version: json['version'] as String? ?? '1.0',
      grantedAt:
          DateTime.tryParse(json['grantedAt'] as String? ?? '') ??
          DateTime.now(),
      withdrawnAt: DateTime.tryParse(json['withdrawnAt'] as String? ?? ''),
    );
  }
}

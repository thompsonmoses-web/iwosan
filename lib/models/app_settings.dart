enum QuickExitDestination { neutralWeather, blankPage, closeApp }

extension QuickExitDestinationDetails on QuickExitDestination {
  String get label => switch (this) {
    QuickExitDestination.neutralWeather => 'Weather screen',
    QuickExitDestination.blankPage => 'Blank screen',
    QuickExitDestination.closeApp => 'Close the app',
  };

  String get description => switch (this) {
    QuickExitDestination.neutralWeather =>
      'Shows a quiet, unrelated weather screen.',
    QuickExitDestination.blankPage =>
      'Shows a plain screen with no personal content.',
    QuickExitDestination.closeApp =>
      'Leaves the app on mobile. On web, a blank screen is shown.',
  };
}

/// Local-first preferences for the safety and privacy controls in the PRD.
///
/// Nothing here is shared with a third party. The PIN is stored as a salted
/// digest, and emergency-contact details only leave the device when the person
/// explicitly taps call or message.
class AppSettings {
  const AppSettings({
    this.sessionLockEnabled = false,
    this.pinHash,
    this.pinSalt,
    this.autoLockMinutes = 5,
    this.remindersPaused = false,
    this.checkInReminder = false,
    this.missionReminder = false,
    this.weeklyReviewReminder = false,
    this.quietHoursEnabled = false,
    this.quietStartMinutes = 21 * 60,
    this.quietEndMinutes = 7 * 60,
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.emergencyContactConsent = false,
    this.quickExitDestination = QuickExitDestination.neutralWeather,
    this.analyticsOptIn = false,
    this.guideSharingOptIn = false,
  });

  final bool sessionLockEnabled;
  final String? pinHash;
  final String? pinSalt;
  final int autoLockMinutes;

  final bool remindersPaused;
  final bool checkInReminder;
  final bool missionReminder;
  final bool weeklyReviewReminder;
  final bool quietHoursEnabled;
  final int quietStartMinutes;
  final int quietEndMinutes;

  final String emergencyContactName;
  final String emergencyContactPhone;
  final bool emergencyContactConsent;

  final QuickExitDestination quickExitDestination;
  final bool analyticsOptIn;
  final bool guideSharingOptIn;

  bool get hasPin =>
      pinHash != null &&
      pinHash!.isNotEmpty &&
      pinSalt != null &&
      pinSalt!.isNotEmpty;

  bool get hasEmergencyContact =>
      emergencyContactName.trim().isNotEmpty &&
      emergencyContactPhone.trim().isNotEmpty &&
      emergencyContactConsent;

  bool get hasAnyReminder =>
      checkInReminder || missionReminder || weeklyReviewReminder;

  /// Any local preference or contact detail that should not silently pass to a
  /// different account on the same device.
  bool get hasPersonalData =>
      hasPin ||
      emergencyContactName.trim().isNotEmpty ||
      emergencyContactPhone.trim().isNotEmpty ||
      emergencyContactConsent ||
      remindersPaused ||
      hasAnyReminder ||
      quietHoursEnabled ||
      quickExitDestination != QuickExitDestination.neutralWeather ||
      analyticsOptIn ||
      guideSharingOptIn;

  bool get remindersActive => !remindersPaused && hasAnyReminder;

  /// Quiet hours may wrap around midnight (for example 21:00 to 07:00).
  bool isQuietAt(DateTime time) {
    if (!quietHoursEnabled) return false;
    final minutes = time.hour * 60 + time.minute;
    if (quietStartMinutes == quietEndMinutes) return true;
    if (quietStartMinutes < quietEndMinutes) {
      return minutes >= quietStartMinutes && minutes < quietEndMinutes;
    }
    return minutes >= quietStartMinutes || minutes < quietEndMinutes;
  }

  AppSettings copyWith({
    bool? sessionLockEnabled,
    String? pinHash,
    String? pinSalt,
    bool clearPin = false,
    int? autoLockMinutes,
    bool? remindersPaused,
    bool? checkInReminder,
    bool? missionReminder,
    bool? weeklyReviewReminder,
    bool? quietHoursEnabled,
    int? quietStartMinutes,
    int? quietEndMinutes,
    String? emergencyContactName,
    String? emergencyContactPhone,
    bool? emergencyContactConsent,
    QuickExitDestination? quickExitDestination,
    bool? analyticsOptIn,
    bool? guideSharingOptIn,
  }) {
    return AppSettings(
      sessionLockEnabled: sessionLockEnabled ?? this.sessionLockEnabled,
      pinHash: clearPin ? null : (pinHash ?? this.pinHash),
      pinSalt: clearPin ? null : (pinSalt ?? this.pinSalt),
      autoLockMinutes: (autoLockMinutes ?? this.autoLockMinutes).clamp(1, 30),
      remindersPaused: remindersPaused ?? this.remindersPaused,
      checkInReminder: checkInReminder ?? this.checkInReminder,
      missionReminder: missionReminder ?? this.missionReminder,
      weeklyReviewReminder: weeklyReviewReminder ?? this.weeklyReviewReminder,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietStartMinutes: (quietStartMinutes ?? this.quietStartMinutes).clamp(
        0,
        1439,
      ),
      quietEndMinutes: (quietEndMinutes ?? this.quietEndMinutes).clamp(0, 1439),
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      emergencyContactConsent:
          emergencyContactConsent ?? this.emergencyContactConsent,
      quickExitDestination: quickExitDestination ?? this.quickExitDestination,
      analyticsOptIn: analyticsOptIn ?? this.analyticsOptIn,
      guideSharingOptIn: guideSharingOptIn ?? this.guideSharingOptIn,
    );
  }

  Map<String, dynamic> toJson() => {
    'sessionLockEnabled': sessionLockEnabled,
    'pinHash': pinHash,
    'pinSalt': pinSalt,
    'autoLockMinutes': autoLockMinutes,
    'remindersPaused': remindersPaused,
    'checkInReminder': checkInReminder,
    'missionReminder': missionReminder,
    'weeklyReviewReminder': weeklyReviewReminder,
    'quietHoursEnabled': quietHoursEnabled,
    'quietStartMinutes': quietStartMinutes,
    'quietEndMinutes': quietEndMinutes,
    'emergencyContactName': emergencyContactName,
    'emergencyContactPhone': emergencyContactPhone,
    'emergencyContactConsent': emergencyContactConsent,
    'quickExitDestination': quickExitDestination.name,
    'analyticsOptIn': analyticsOptIn,
    'guideSharingOptIn': guideSharingOptIn,
  };

  /// Export-safe copy: never include the PIN digest or salt.
  Map<String, dynamic> toExportJson() {
    final json = toJson()
      ..remove('pinHash')
      ..remove('pinSalt');
    return json;
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      sessionLockEnabled: json['sessionLockEnabled'] as bool? ?? false,
      pinHash: json['pinHash'] as String?,
      pinSalt: json['pinSalt'] as String?,
      autoLockMinutes: ((json['autoLockMinutes'] as num?)?.toInt() ?? 5).clamp(
        1,
        30,
      ),
      remindersPaused: json['remindersPaused'] as bool? ?? false,
      checkInReminder: json['checkInReminder'] as bool? ?? false,
      missionReminder: json['missionReminder'] as bool? ?? false,
      weeklyReviewReminder: json['weeklyReviewReminder'] as bool? ?? false,
      quietHoursEnabled: json['quietHoursEnabled'] as bool? ?? false,
      quietStartMinutes: (json['quietStartMinutes'] as num?)?.toInt() ?? 1260,
      quietEndMinutes: (json['quietEndMinutes'] as num?)?.toInt() ?? 420,
      emergencyContactName: json['emergencyContactName'] as String? ?? '',
      emergencyContactPhone: json['emergencyContactPhone'] as String? ?? '',
      emergencyContactConsent:
          json['emergencyContactConsent'] as bool? ?? false,
      quickExitDestination: QuickExitDestination.values.firstWhere(
        (value) => value.name == json['quickExitDestination'],
        orElse: () => QuickExitDestination.neutralWeather,
      ),
      analyticsOptIn: json['analyticsOptIn'] as bool? ?? false,
      guideSharingOptIn: json['guideSharingOptIn'] as bool? ?? false,
    );
  }
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_info.dart';
import '../core/pin.dart';
import '../core/supabase_config.dart';
import '../data/supabase_bootstrap.dart';
import '../data/supabase_repository.dart';
import '../models/app_settings.dart';
import '../models/consent_record.dart';
import '../models/daily_loop.dart';
import '../models/intake.dart';
import '../models/journal_entry.dart';
import '../models/user_profile.dart';

enum SyncStatus { local, syncing, synced, offline }

class AppState extends ChangeNotifier {
  AppState._(
    this._prefs,
    this._profile,
    this._intake,
    this._checkIns,
    this._missionRecords,
    this._weeklyReviews,
    this._journalEntries,
    this._settings,
    this._intakeDraft,
    this._events,
  );

  static const storageKey = 'iwosan.profile.v1';
  static const intakeStorageKey = 'iwosan.intake.v1';
  static const checkInStorageKey = 'iwosan.checkins.v1';
  static const missionStorageKey = 'iwosan.missions.v1';
  static const weeklyReviewStorageKey = 'iwosan.reviews.v1';
  static const journalStorageKey = 'iwosan.journal.v1';
  static const settingsStorageKey = 'iwosan.settings.v1';
  static const intakeDraftStorageKey = 'iwosan.intakeDraft.v1';
  static const eventsStorageKey = 'iwosan.events.v1';
  static const pendingSyncStorageKey = 'iwosan.pendingSync.v1';

  final SharedPreferences _prefs;
  UserProfile? _profile;
  IntakeRecord? _intake;
  List<DailyCheckIn> _checkIns;
  Map<String, DayMissionRecord> _missionRecords;
  List<WeeklyReview> _weeklyReviews;
  List<JournalEntry> _journalEntries;
  AppSettings _settings;
  Map<String, dynamic>? _intakeDraft;
  List<Map<String, dynamic>> _events;
  SupabaseRepository? _remote;
  SyncStatus _syncStatus = SyncStatus.local;
  int _localRevision = 0;
  bool _locked = false;

  UserProfile? get profile => _profile;
  IntakeRecord? get intake => _intake;
  bool get hasIntake => _intake != null;
  bool get isOnboarded => _profile?.onboardingComplete ?? false;
  bool get isAnonymous => true;
  AppSettings get settings => _settings;
  Map<String, dynamic>? get intakeDraft => _intakeDraft;
  bool get hasIntakeDraft => _intakeDraft != null && _intakeDraft!.isNotEmpty;
  List<Map<String, dynamic>> get events => List.unmodifiable(_events);
  bool get isLocked => _locked;
  List<DailyCheckIn> get checkIns => List.unmodifiable(_checkIns);
  Map<String, DayMissionRecord> get missionRecords =>
      Map.unmodifiable(_missionRecords);
  List<WeeklyReview> get weeklyReviews => List.unmodifiable(_weeklyReviews);
  List<JournalEntry> get journalEntries => List.unmodifiable(_journalEntries);

  SyncStatus get syncStatus => _syncStatus;
  bool get isCloudConfigured => SupabaseConfig.isConfigured;

  String get syncStatusLabel => switch (_syncStatus) {
    SyncStatus.local => 'Local only',
    SyncStatus.syncing => 'Syncing',
    SyncStatus.synced => 'Private sync',
    SyncStatus.offline => 'Offline',
  };

  String get syncStatusDetail => switch (_syncStatus) {
    SyncStatus.local => 'Saved on this device',
    SyncStatus.syncing => 'Connecting to your private space',
    SyncStatus.synced => 'Protected by your anonymous account',
    SyncStatus.offline => 'Saved here; cloud sync is paused',
  };

  DailyCheckIn? checkInForDay(String dayKey) {
    for (final entry in _checkIns) {
      if (entry.dayKey == dayKey) return entry;
    }
    return null;
  }

  DayMissionRecord? missionRecordForDay(String dayKey) =>
      _missionRecords[dayKey];

  WeeklyReview? weeklyReviewForWeek(int week) {
    for (final review in _weeklyReviews) {
      if (review.week == week) return review;
    }
    return null;
  }

  List<JournalEntry> journalEntriesForDay(String dayKey) {
    return _journalEntries.where((entry) => entry.dayKey == dayKey).toList();
  }

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final profile = _restoreProfile(prefs);
    final intake = _restoreIntake(prefs);
    final checkIns = _restoreCheckIns(prefs);
    final missionRecords = _restoreMissionRecords(prefs);
    final reviews = _restoreWeeklyReviews(prefs);
    final journalEntries = _restoreJournalEntries(prefs);
    final settings = _restoreSettings(prefs);
    final draft = _restoreIntakeDraft(prefs);
    final events = _restoreEvents(prefs);
    final state = AppState._(
      prefs,
      profile,
      intake,
      checkIns,
      missionRecords,
      reviews,
      journalEntries,
      settings,
      draft,
      events,
    );
    // A configured PIN protects the app at launch as well as after backgrounding.
    state._locked = settings.sessionLockEnabled && settings.hasPin;
    return state;
  }

  static UserProfile? _restoreProfile(SharedPreferences prefs) {
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile.fromJson(map);
    } catch (error) {
      debugPrint('Iwosan: could not restore local profile — $error');
      return null;
    }
  }

  static IntakeRecord? _restoreIntake(SharedPreferences prefs) {
    final raw = prefs.getString(intakeStorageKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return IntakeRecord.fromJson(map);
    } catch (error) {
      debugPrint('Iwosan: could not restore local intake — $error');
      return null;
    }
  }

  static List<DailyCheckIn> _restoreCheckIns(SharedPreferences prefs) {
    final raw = prefs.getString(checkInStorageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(DailyCheckIn.fromJson)
          .toList()
        ..sort((a, b) => a.dayKey.compareTo(b.dayKey));
    } catch (error) {
      debugPrint('Iwosan: could not restore local check-ins — $error');
      return [];
    }
  }

  static Map<String, DayMissionRecord> _restoreMissionRecords(
    SharedPreferences prefs,
  ) {
    final raw = prefs.getString(missionStorageKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return {};
      final records = <String, DayMissionRecord>{};
      for (final item in decoded.whereType<Map<String, dynamic>>()) {
        final record = DayMissionRecord.fromJson(item);
        if (record.dayKey.isNotEmpty) records[record.dayKey] = record;
      }
      return records;
    } catch (error) {
      debugPrint('Iwosan: could not restore local missions — $error');
      return {};
    }
  }

  static List<WeeklyReview> _restoreWeeklyReviews(SharedPreferences prefs) {
    final raw = prefs.getString(weeklyReviewStorageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(WeeklyReview.fromJson)
          .toList()
        ..sort((a, b) => a.week.compareTo(b.week));
    } catch (error) {
      debugPrint('Iwosan: could not restore local reviews — $error');
      return [];
    }
  }

  static List<JournalEntry> _restoreJournalEntries(SharedPreferences prefs) {
    final raw = prefs.getString(journalStorageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(JournalEntry.fromJson)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (error) {
      debugPrint('Iwosan: could not restore local journal — $error');
      return [];
    }
  }

  static AppSettings _restoreSettings(SharedPreferences prefs) {
    final raw = prefs.getString(settingsStorageKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return AppSettings.fromJson(map);
    } catch (error) {
      debugPrint('Iwosan: could not restore settings — $error');
      return const AppSettings();
    }
  }

  static Map<String, dynamic>? _restoreIntakeDraft(SharedPreferences prefs) {
    final raw = prefs.getString(intakeDraftStorageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      return map is Map<String, dynamic> ? map : null;
    } catch (error) {
      debugPrint('Iwosan: could not restore intake draft — $error');
      return null;
    }
  }

  static List<Map<String, dynamic>> _restoreEvents(SharedPreferences prefs) {
    final raw = prefs.getString(eventsStorageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (error) {
      debugPrint('Iwosan: could not restore local events — $error');
      return [];
    }
  }

  Future<void> completeOnboarding({
    required String pseudonym,
    required Iterable<ConsentType> granted,
    required bool ageVerified,
  }) async {
    final now = DateTime.now();
    final consents = granted
        .map(
          (type) => ConsentRecord(
            type: type,
            version: AppInfo.consentVersion,
            grantedAt: now,
          ),
        )
        .toList();

    _profile = UserProfile(
      pseudonym: pseudonym.trim(),
      createdAt: now,
      consents: consents,
      ageVerified: ageVerified,
      onboardingComplete: true,
    );
    await _persist();
    await trackEvent('onboarding_completed');
    notifyListeners();
  }

  Future<void> withdrawConsent(ConsentType type) async {
    final current = _profile;
    if (current == null) return;

    final updated = current.consents.map((record) {
      if (record.type == type && record.active) {
        return ConsentRecord(
          type: record.type,
          version: record.version,
          grantedAt: record.grantedAt,
          withdrawnAt: DateTime.now(),
        );
      }
      return record;
    }).toList();

    _profile = current.copyWith(consents: updated);
    await _persist();
    notifyListeners();
  }

  Future<void> grantConsent(ConsentType type) async {
    final current = _profile;
    if (current == null || current.hasActiveConsent(type)) return;

    final updated = [
      ...current.consents,
      ConsentRecord(
        type: type,
        version: AppInfo.consentVersion,
        grantedAt: DateTime.now(),
      ),
    ];

    _profile = current.copyWith(consents: updated);
    await _persist();
    notifyListeners();
  }

  Future<void> saveIntake(IntakeRecord record) async {
    _intake = record;
    await _prefs.setString(intakeStorageKey, jsonEncode(record.toJson()));
    await clearIntakeDraft();
    await trackEvent('intake_completed', {
      'riskBand': record.riskBand.storageKey,
      'track': record.track.storageKey,
      'recommendedTrack': record.recommendedTrack.storageKey,
    });
    notifyListeners();
  }

  Future<void> clearIntake() async {
    await _prefs.remove(intakeStorageKey);
    _intake = null;
    notifyListeners();
  }

  Future<void> selectTrack(Track track) async {
    final current = _intake;
    if (current == null || current.track == track) return;
    final updated = current.copyWith(
      selectedTrack: track,
      trackChangedAt: DateTime.now(),
    );
    _intake = updated;
    await _prefs.setString(intakeStorageKey, jsonEncode(updated.toJson()));
    await trackEvent('track_switched', {
      'from': current.track.storageKey,
      'to': track.storageKey,
    });
    notifyListeners();
  }

  Future<void> updateIntakeGoals(List<String> goals) async {
    final current = _intake;
    if (current == null) return;
    final cleaned = goals
        .map((goal) => goal.trim())
        .where((goal) => goal.isNotEmpty)
        .toSet()
        .take(3)
        .toList();
    final updated = current.copyWith(goals: cleaned);
    _intake = updated;
    await _prefs.setString(intakeStorageKey, jsonEncode(updated.toJson()));
    notifyListeners();
  }

  Future<void> saveIntakeDraft(Map<String, dynamic> draft) async {
    _intakeDraft = Map<String, dynamic>.from(draft);
    await _prefs.setString(intakeDraftStorageKey, jsonEncode(_intakeDraft));
    notifyListeners();
  }

  Future<void> clearIntakeDraft() async {
    if (_intakeDraft == null) return;
    _intakeDraft = null;
    await _prefs.remove(intakeDraftStorageKey);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
    if (!settings.sessionLockEnabled) _locked = false;
    await _prefs.setString(
      settingsStorageKey,
      jsonEncode(settings.toJson()),
    );
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    if (!isValidPin(pin)) {
      throw ArgumentError.value(pin, 'pin', 'Use exactly four digits.');
    }
    final salt = newPinSalt();
    _settings = _settings.copyWith(
      sessionLockEnabled: true,
      pinHash: hashPin(pin, salt),
      pinSalt: salt,
    );
    await _prefs.setString(
      settingsStorageKey,
      jsonEncode(_settings.toJson()),
    );
    notifyListeners();
  }

  Future<void> disableSessionLock() async {
    _settings = _settings.copyWith(
      sessionLockEnabled: false,
      clearPin: true,
    );
    _locked = false;
    await _prefs.setString(
      settingsStorageKey,
      jsonEncode(_settings.toJson()),
    );
    notifyListeners();
  }

  bool verifyPin(String pin) {
    final salt = _settings.pinSalt;
    final digest = _settings.pinHash;
    if (salt == null || digest == null) return false;
    return hashPin(pin, salt) == digest;
  }

  void lockNow() {
    if (!_settings.sessionLockEnabled || !_settings.hasPin) return;
    _locked = true;
    notifyListeners();
  }

  bool unlock(String pin) {
    if (!verifyPin(pin)) return false;
    _locked = false;
    notifyListeners();
    return true;
  }

  /// Records a local product event only when the person has opted in.
  /// No message bodies, journal text, names or contact details are recorded.
  Future<void> trackEvent(
    String name, [
    Map<String, Object?> properties = const {},
  ]) async {
    if (!_settings.analyticsOptIn) return;
    _events = [
      ..._events,
      {
        'name': name,
        'at': DateTime.now().toUtc().toIso8601String(),
        'properties': properties,
      },
    ];
    if (_events.length > 300) {
      _events = _events.sublist(_events.length - 300);
    }
    await _prefs.setString(eventsStorageKey, jsonEncode(_events));
  }

  /// Saves today's check-in, keeping one entry per calendar day.
  Future<void> saveCheckIn(DailyCheckIn record) async {
    final existing = checkInForDay(record.dayKey);
    final now = DateTime.now();
    final stored = DailyCheckIn(
      dayKey: record.dayKey,
      mood: record.mood,
      sleep: record.sleep,
      energy: record.energy,
      trigger: record.trigger,
      win: record.win,
      createdAt: existing?.createdAt ?? record.createdAt,
      updatedAt: now,
    );
    _checkIns = [
      ..._checkIns.where((entry) => entry.dayKey != record.dayKey),
      stored,
    ]..sort((a, b) => a.dayKey.compareTo(b.dayKey));
    await _persistCheckIns();
    await trackEvent('check_in_saved', {'mood': record.mood});
    notifyListeners();
  }

  Future<void> deleteCheckIn(String dayKey) async {
    _checkIns = _checkIns.where((entry) => entry.dayKey != dayKey).toList();
    await _persistCheckIns();
    notifyListeners();
  }

  Future<void> saveMissionRecord(DayMissionRecord record) async {
    _missionRecords = {..._missionRecords, record.dayKey: record};
    await _persistMissionRecords();
    await trackEvent('mission_${record.status.name}', {
      'week': record.week,
    });
    notifyListeners();
  }

  Future<void> removeMissionRecord(String dayKey) async {
    if (!_missionRecords.containsKey(dayKey)) return;
    final next = Map<String, DayMissionRecord>.from(_missionRecords)
      ..remove(dayKey);
    _missionRecords = next;
    await _persistMissionRecords();
    notifyListeners();
  }

  /// Saves one review per path week. A retake replaces the earlier entry.
  Future<void> saveWeeklyReview(WeeklyReview review) async {
    _weeklyReviews = [
      ..._weeklyReviews.where((entry) => entry.week != review.week),
      review,
    ]..sort((a, b) => a.week.compareTo(b.week));
    await _prefs.setString(
      weeklyReviewStorageKey,
      jsonEncode(_weeklyReviews.map((entry) => entry.toJson()).toList()),
    );
    await trackEvent('weekly_review_saved', {
      'week': review.week,
      'riskBand': review.riskBand.storageKey,
    });
    notifyListeners();
  }

  /// Adds a journal note or replaces the one with the same id.
  Future<void> saveJournalEntry(JournalEntry entry) async {
    _journalEntries = [
      ..._journalEntries.where((existing) => existing.id != entry.id),
      entry,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _persistJournal();
    await trackEvent('journal_saved');
    notifyListeners();
  }

  Future<void> deleteJournalEntry(String id) async {
    final next = _journalEntries
        .where((entry) => entry.id != id)
        .toList(growable: false);
    if (next.length == _journalEntries.length) return;
    _journalEntries = next.toList();
    await _persistJournal();
    notifyListeners();
  }

  /// Clears the local demo profile. In production this maps to the
  /// one-click account/data deletion flow with a server-side confirmation.
  Future<void> resetDemo() async {
    await _prefs.remove(storageKey);
    await _prefs.remove(intakeStorageKey);
    await _prefs.remove(checkInStorageKey);
    await _prefs.remove(missionStorageKey);
    await _prefs.remove(weeklyReviewStorageKey);
    await _prefs.remove(journalStorageKey);
    await _prefs.remove(settingsStorageKey);
    await _prefs.remove(intakeDraftStorageKey);
    await _prefs.remove(eventsStorageKey);
    _profile = null;
    _intake = null;
    _checkIns = [];
    _missionRecords = {};
    _weeklyReviews = [];
    _journalEntries = [];
    _settings = const AppSettings();
    _intakeDraft = null;
    _events = [];
    _locked = false;
    notifyListeners();
  }

  Map<String, dynamic>? exportData() {
    final profile = _profile;
    if (profile == null) return null;
    return {
      ...profile.toJson(),
      'intake': _intake?.toJson(),
      'checkIns': _checkIns.map((entry) => entry.toJson()).toList(),
      'missionLog': _missionRecords.values
          .map((entry) => entry.toJson())
          .toList(),
      'weeklyReviews': _weeklyReviews.map((entry) => entry.toJson()).toList(),
      'journalEntries': _journalEntries.map((entry) => entry.toJson()).toList(),
      'settings': _settings.toExportJson(),
      'events': _settings.analyticsOptIn ? _events : const [],
    };
  }

  Future<void> _persistCheckIns() async {
    await _prefs.setString(
      checkInStorageKey,
      jsonEncode(_checkIns.map((entry) => entry.toJson()).toList()),
    );
  }

  Future<void> _persistMissionRecords() async {
    final records = _missionRecords.values.toList()
      ..sort((a, b) => a.dayKey.compareTo(b.dayKey));
    await _prefs.setString(
      missionStorageKey,
      jsonEncode(records.map((entry) => entry.toJson()).toList()),
    );
  }

  Future<void> _persistJournal() async {
    await _prefs.setString(
      journalStorageKey,
      jsonEncode(_journalEntries.map((entry) => entry.toJson()).toList()),
    );
  }

  Future<void> _persist() async {
    final profile = _profile;
    if (profile == null) return;
    await _prefs.setString(storageKey, jsonEncode(profile.toJson()));
  }
}

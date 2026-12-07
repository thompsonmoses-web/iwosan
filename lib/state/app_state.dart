import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_info.dart';
import '../core/pin.dart';
import '../core/supabase_config.dart';
import '../data/auth_service.dart';
import '../data/supabase_auth_service.dart';
import '../models/account.dart';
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
    this._auth,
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
  static const accountOwnerStorageKey = 'iwosan.account.owner.v1';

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
  final AuthService _auth;
  AuthIdentity? _authIdentity;
  TherapistApplication? _therapistApplication;
  StreamSubscription<AuthSessionEvent>? _authSubscription;
  final SyncStatus _syncStatus = SyncStatus.local;
  bool _locked = false;

  UserProfile? get profile => _profile;
  IntakeRecord? get intake => _intake;
  bool get hasIntake => _intake != null;
  bool get isOnboarded => _profile?.onboardingComplete ?? false;
  bool get isAnonymous => !isSignedIn;
  bool get isSignedIn => _authIdentity != null;
  bool get authAvailable => _auth.isAvailable;
  AuthIdentity? get authIdentity => _authIdentity;
  TherapistApplication? get therapistApplication => _therapistApplication;
  bool get isTherapistApplicant => _therapistApplication != null;
  bool get isTherapistAccount =>
      _authIdentity?.isTherapistEntry == true || isTherapistApplicant;
  bool get isVerifiedTherapist =>
      _therapistApplication?.status == TherapistVerificationStatus.verified;
  String? get accountEmail => _authIdentity?.email;
  String get accountRoleLabel => isTherapistApplicant
      ? 'Therapist applicant'
      : isTherapistAccount
      ? 'Therapist account'
      : isSignedIn
      ? 'Client account'
      : 'Guest';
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
    SyncStatus.synced =>
      isSignedIn
          ? 'Protected by your account'
          : 'Protected by your anonymous account',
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

  static Future<AppState> load({AuthService? authService}) async {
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
      authService ?? const SupabaseAuthService(),
    );
    // A configured PIN protects the app at launch as well as after backgrounding.
    state._locked = settings.sessionLockEnabled && settings.hasPin;
    state._listenForAuthChanges();
    await state._restoreAuthSession();
    return state;
  }

  void _listenForAuthChanges() {
    if (!_auth.isAvailable) return;
    _authSubscription = _auth.authEvents.listen(
      _handleAuthEvent,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Iwosan: account session event failed — $error');
      },
    );
  }

  void _handleAuthEvent(AuthSessionEvent event) {
    switch (event.type) {
      case AuthSessionEventType.signedOut:
        if (_authIdentity == null && _therapistApplication == null) return;
        _authIdentity = null;
        _therapistApplication = null;
        notifyListeners();
      case AuthSessionEventType.userUpdated:
        final identity = event.identity;
        if (identity == null) return;
        _authIdentity = identity;
        notifyListeners();
      case AuthSessionEventType.passwordRecovery:
      case AuthSessionEventType.sessionChanged:
        return;
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _restoreAuthSession() async {
    if (!_auth.isAvailable) return;

    try {
      final identity = await _auth.currentIdentity();
      if (identity == null) return;

      final application = await _auth.fetchTherapistApplication();
      if (!identity.isTherapistEntry && application == null) {
        await _bindLocalSpaceToClient(identity.id);
      }

      _authIdentity = identity;
      _therapistApplication = application;
    } on AuthServiceException catch (error) {
      debugPrint('Iwosan: account session was not restored — $error');
      try {
        await _auth.signOut();
      } catch (_) {
        // The stale session is not shown either way.
      }
    } catch (error) {
      debugPrint('Iwosan: could not restore account session — $error');
    }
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

  bool get hasLocalUserData =>
      _profile != null ||
      _intake != null ||
      (_intakeDraft?.isNotEmpty ?? false) ||
      _checkIns.isNotEmpty ||
      _missionRecords.isNotEmpty ||
      _weeklyReviews.isNotEmpty ||
      _journalEntries.isNotEmpty ||
      _events.isNotEmpty ||
      _settings.hasPersonalData;

  Future<AuthResult> signInClient({
    required String email,
    required String password,
  }) async {
    final result = await _auth.signIn(email: email, password: password);
    final identity = result.identity;
    if (!result.signedIn || identity == null) return result;

    final TherapistApplication? application;
    try {
      application = await _auth.fetchTherapistApplication();
    } catch (error) {
      await _auth.signOut();
      rethrow;
    }

    if (!identity.isTherapistEntry && application == null) {
      try {
        await _bindLocalSpaceToClient(identity.id);
      } catch (error) {
        await _auth.signOut();
        rethrow;
      }
    }

    _authIdentity = identity;
    _therapistApplication = application;
    notifyListeners();
    return result;
  }

  Future<AuthResult> signUpClient({
    required String email,
    required String password,
  }) async {
    _guardNewClientAccount();
    final result = await _auth.signUp(
      email: email,
      password: password,
      metadata: const {'account_audience': 'client'},
    );
    final identity = result.identity;
    if (!result.signedIn || identity == null) return result;

    try {
      await _bindLocalSpaceToClient(identity.id);
    } catch (error) {
      await _auth.signOut();
      rethrow;
    }
    _authIdentity = identity;
    _therapistApplication = null;
    notifyListeners();
    return result;
  }

  Future<AuthResult> signInTherapist({
    required String email,
    required String password,
  }) async {
    final result = await _auth.signIn(email: email, password: password);
    final identity = result.identity;
    if (!result.signedIn || identity == null) return result;

    try {
      final application = await _auth.fetchTherapistApplication();
      if (application == null && !identity.isTherapistEntry) {
        throw const AuthServiceException(
          'This account has no therapist application. Use client sign-in, or '
          'create a separate therapist account.',
        );
      }
      _authIdentity = identity;
      _therapistApplication = application;
      notifyListeners();
      return result;
    } catch (error) {
      await _auth.signOut();
      rethrow;
    }
  }

  Future<AuthResult> signUpTherapist({
    required String email,
    required String password,
  }) async {
    final AuthResult result;
    try {
      result = await _auth.signUp(
        email: email,
        password: password,
        metadata: const {'account_audience': 'therapist'},
      );
    } on AuthServiceException catch (error) {
      if (error.message.toLowerCase().contains('already exists')) {
        throw const AuthServiceException(
          'An account with this email already exists. The therapist entry uses '
          'a separate account; use a different email, or sign in if this is '
          'already a therapist account.',
        );
      }
      rethrow;
    }
    final identity = result.identity;
    if (!result.signedIn || identity == null) return result;

    _authIdentity = identity;
    _therapistApplication = null;
    notifyListeners();
    return result;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _authIdentity = null;
    _therapistApplication = null;
    notifyListeners();
  }

  Future<void> requestPasswordReset(String email) async {
    await _auth.requestPasswordReset(email: email);
  }

  Future<void> updatePassword(String newPassword) async {
    if (!isSignedIn) {
      throw const AuthServiceException(
        'Sign in again before changing the password.',
      );
    }
    await _auth.updatePassword(newPassword: newPassword);
  }

  Future<TherapistApplication?> refreshTherapistApplication() async {
    if (!isSignedIn) {
      throw const AuthServiceException(
        'Sign in before checking a therapist application.',
      );
    }
    final application = await _auth.fetchTherapistApplication();
    _therapistApplication = application;
    notifyListeners();
    return application;
  }

  Future<TherapistApplication> submitTherapistApplication(
    TherapistApplicationDraft draft,
  ) async {
    if (!isSignedIn) {
      throw const AuthServiceException(
        'Sign in before submitting a therapist application.',
      );
    }
    final application = await _auth.submitTherapistApplication(draft);
    _therapistApplication = application;
    notifyListeners();
    return application;
  }

  void _guardNewClientAccount() {
    final owner = _prefs.getString(accountOwnerStorageKey);
    if (hasLocalUserData && owner != null) {
      throw const AuthServiceException(
        'This device already holds a private local space for another account. '
        'Delete the local data before creating a different client account.',
      );
    }
  }

  Future<void> _bindLocalSpaceToClient(String accountId) async {
    final owner = _prefs.getString(accountOwnerStorageKey);

    if (hasLocalUserData && owner != null && owner != accountId) {
      throw const AuthServiceException(
        'This device already holds a private local space for another account. '
        'Delete the local data before signing in with a different account.',
      );
    }

    if (owner != accountId) {
      await _prefs.setString(accountOwnerStorageKey, accountId);
    }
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
    await _prefs.setString(settingsStorageKey, jsonEncode(settings.toJson()));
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
    await _prefs.setString(settingsStorageKey, jsonEncode(_settings.toJson()));
    notifyListeners();
  }

  Future<void> disableSessionLock() async {
    _settings = _settings.copyWith(sessionLockEnabled: false, clearPin: true);
    _locked = false;
    await _prefs.setString(settingsStorageKey, jsonEncode(_settings.toJson()));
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
    await trackEvent('mission_${record.status.name}', {'week': record.week});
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
    await _prefs.remove(accountOwnerStorageKey);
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

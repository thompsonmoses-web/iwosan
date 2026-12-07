import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/consent_record.dart';
import '../models/daily_loop.dart';
import '../models/intake.dart';
import '../models/journal_entry.dart';
import '../models/user_profile.dart';

/// A complete snapshot of one person's private wellness data.
///
/// This mirrors the shape of [AppState] without importing Flutter or the local
/// storage layer, so the repository can be tested and reused independently.
class RemoteWellnessSnapshot {
  const RemoteWellnessSnapshot({
    this.profile,
    this.intake,
    this.checkIns = const [],
    this.missionRecords = const [],
    this.weeklyReviews = const [],
    this.journalEntries = const [],
  });

  final UserProfile? profile;
  final IntakeRecord? intake;
  final List<DailyCheckIn> checkIns;
  final List<DayMissionRecord> missionRecords;
  final List<WeeklyReview> weeklyReviews;
  final List<JournalEntry> journalEntries;

  bool get isEmpty => profile == null;
}

/// Thin, explicit mapping between the local models and the Supabase schema.
///
/// All writes are scoped by the authenticated user. Row-level security is the
/// real enforcement point; the `user_id` filters here keep the client honest and
/// make the intent obvious.
class SupabaseRepository {
  SupabaseRepository(this._client);

  final SupabaseClient _client;

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated Supabase user.');
    }
    return user.id;
  }

  Future<RemoteWellnessSnapshot> fetchAll() async {
    final profileRow = await _client
        .from('profiles')
        .select()
        .eq('id', _userId)
        .maybeSingle();

    if (profileRow == null) return const RemoteWellnessSnapshot();

    final intakeRow = await _client
        .from('intakes')
        .select()
        .eq('user_id', _userId)
        .maybeSingle();

    final checkInRows = await _client
        .from('check_ins')
        .select()
        .eq('user_id', _userId)
        .order('day_key');

    final missionRows = await _client
        .from('mission_records')
        .select()
        .eq('user_id', _userId)
        .order('day_key');

    final reviewRows = await _client
        .from('weekly_reviews')
        .select()
        .eq('user_id', _userId)
        .order('week');

    final journalRows = await _client
        .from('journal_entries')
        .select()
        .eq('user_id', _userId)
        .order('created_at', ascending: false);

    return RemoteWellnessSnapshot(
      profile: _profileFromRow(profileRow),
      intake: intakeRow == null ? null : _intakeFromRow(intakeRow),
      checkIns: checkInRows.map(_checkInFromRow).toList(),
      missionRecords: missionRows.map(_missionFromRow).toList(),
      weeklyReviews: reviewRows.map(_reviewFromRow).toList(),
      journalEntries: journalRows.map(_journalFromRow).toList(),
    );
  }

  /// Uploads a local-first snapshot. The profile is written last so a partial
  /// migration is retried on the next launch instead of being considered done.
  Future<void> migrateLocal(RemoteWellnessSnapshot snapshot) async {
    final profile = snapshot.profile;
    if (profile == null) return;

    if (snapshot.journalEntries.isNotEmpty) {
      await _client.from('journal_entries').upsert(
        snapshot.journalEntries.map(_journalRow).toList(),
        onConflict: 'user_id,id',
      );
    }
    if (snapshot.weeklyReviews.isNotEmpty) {
      await _client.from('weekly_reviews').upsert(
        snapshot.weeklyReviews.map(_reviewRow).toList(),
        onConflict: 'user_id,week',
      );
    }
    if (snapshot.missionRecords.isNotEmpty) {
      await _client.from('mission_records').upsert(
        snapshot.missionRecords.map(_missionRow).toList(),
        onConflict: 'user_id,day_key',
      );
    }
    if (snapshot.checkIns.isNotEmpty) {
      await _client.from('check_ins').upsert(
        snapshot.checkIns.map(_checkInRow).toList(),
        onConflict: 'user_id,day_key',
      );
    }
    if (snapshot.intake != null) {
      await _client.from('intakes').upsert(
        _intakeRow(snapshot.intake!),
        onConflict: 'user_id',
      );
    }

    await _client.from('profiles').upsert(
      _profileRow(profile),
      onConflict: 'id',
    );
  }

  Future<void> upsertProfile(UserProfile profile) async {
    await _client.from('profiles').upsert(
      _profileRow(profile),
      onConflict: 'id',
    );
  }

  Future<void> upsertIntake(IntakeRecord intake) async {
    await _client.from('intakes').upsert(
      _intakeRow(intake),
      onConflict: 'user_id',
    );
  }

  Future<void> deleteIntake() async {
    await _client.from('intakes').delete().eq('user_id', _userId);
  }

  Future<void> upsertCheckIn(DailyCheckIn checkIn) async {
    await _client.from('check_ins').upsert(
      _checkInRow(checkIn),
      onConflict: 'user_id,day_key',
    );
  }

  Future<void> deleteCheckIn(String dayKey) async {
    await _client
        .from('check_ins')
        .delete()
        .eq('user_id', _userId)
        .eq('day_key', dayKey);
  }

  Future<void> upsertMissionRecord(DayMissionRecord record) async {
    await _client.from('mission_records').upsert(
      _missionRow(record),
      onConflict: 'user_id,day_key',
    );
  }

  Future<void> deleteMissionRecord(String dayKey) async {
    await _client
        .from('mission_records')
        .delete()
        .eq('user_id', _userId)
        .eq('day_key', dayKey);
  }

  Future<void> upsertWeeklyReview(WeeklyReview review) async {
    await _client.from('weekly_reviews').upsert(
      _reviewRow(review),
      onConflict: 'user_id,week',
    );
  }

  Future<void> upsertJournalEntry(JournalEntry entry) async {
    await _client.from('journal_entries').upsert(
      _journalRow(entry),
      onConflict: 'user_id,id',
    );
  }

  Future<void> deleteJournalEntry(String id) async {
    await _client
        .from('journal_entries')
        .delete()
        .eq('user_id', _userId)
        .eq('id', id);
  }

  Future<void> clearAll() async {
    await _client.rpc('delete_my_data');
  }

  Map<String, dynamic> _profileRow(UserProfile profile) => {
    'id': _userId,
    'pseudonym': profile.pseudonym,
    'created_at': profile.createdAt.toUtc().toIso8601String(),
    'consents': profile.consents.map((record) => record.toJson()).toList(),
    'age_verified': profile.ageVerified,
    'onboarding_complete': profile.onboardingComplete,
  };

  UserProfile _profileFromRow(Map<String, dynamic> row) {
    final rawConsents = row['consents'];
    final consents = <ConsentRecord>[];
    if (rawConsents is List) {
      for (final item in rawConsents) {
        if (item is Map) {
          consents.add(ConsentRecord.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return UserProfile(
      pseudonym: row['pseudonym'] as String? ?? 'Friend',
      createdAt:
          DateTime.tryParse(row['created_at'] as String? ?? '') ??
          DateTime.now(),
      consents: consents,
      ageVerified: row['age_verified'] as bool? ?? false,
      onboardingComplete: row['onboarding_complete'] as bool? ?? false,
    );
  }

  Map<String, dynamic> _intakeRow(IntakeRecord intake) => {
    'user_id': _userId,
    'version': intake.version,
    'life_stage': intake.lifeStage.storageKey,
    'concern': intake.concern.storageKey,
    'duration': intake.duration.storageKey,
    'impact': intake.impact,
    'goals': intake.goals,
    'language': intake.language.storageKey,
    'faith_lens': intake.faithLens.storageKey,
    'time_per_day': intake.timePerDay,
    'support_preference': intake.supportPreference.storageKey,
    'phq9': intake.phq9,
    'gad7': intake.gad7,
    'safety_check': intake.safetyCheck.storageKey,
    'risk_band': intake.riskBand.storageKey,
    'recommended_track': intake.recommendedTrack.storageKey,
    'completed_at': intake.completedAt.toUtc().toIso8601String(),
  };

  IntakeRecord _intakeFromRow(Map<String, dynamic> row) {
    return IntakeRecord.fromJson({
      'version': row['version'],
      'lifeStage': row['life_stage'],
      'concern': row['concern'],
      'duration': row['duration'],
      'impact': row['impact'],
      'goals': row['goals'],
      'language': row['language'],
      'faithLens': row['faith_lens'],
      'timePerDay': row['time_per_day'],
      'supportPreference': row['support_preference'],
      'phq9': row['phq9'],
      'gad7': row['gad7'],
      'safetyCheck': row['safety_check'],
      'riskBand': row['risk_band'],
      'recommendedTrack': row['recommended_track'],
      'completedAt': row['completed_at'],
    });
  }

  Map<String, dynamic> _checkInRow(DailyCheckIn checkIn) => {
    'user_id': _userId,
    'day_key': checkIn.dayKey,
    'mood': checkIn.mood,
    'sleep': checkIn.sleep,
    'energy': checkIn.energy,
    'trigger': checkIn.trigger.storageKey,
    'win': checkIn.win,
    'created_at': checkIn.createdAt.toUtc().toIso8601String(),
    'updated_at': checkIn.updatedAt.toUtc().toIso8601String(),
  };

  DailyCheckIn _checkInFromRow(Map<String, dynamic> row) {
    return DailyCheckIn.fromJson({
      'dayKey': _dayKey(row['day_key']),
      'mood': row['mood'],
      'sleep': row['sleep'],
      'energy': row['energy'],
      'trigger': row['trigger'],
      'win': row['win'],
      'createdAt': row['created_at'],
      'updatedAt': row['updated_at'],
    });
  }

  Map<String, dynamic> _missionRow(DayMissionRecord record) => {
    'user_id': _userId,
    'day_key': record.dayKey,
    'mission_id': record.missionId,
    'base_mission_id': record.baseMissionId,
    'week': record.week,
    'status': record.status.storageKey,
    'updated_at': record.updatedAt.toUtc().toIso8601String(),
  };

  DayMissionRecord _missionFromRow(Map<String, dynamic> row) {
    return DayMissionRecord.fromJson({
      'dayKey': _dayKey(row['day_key']),
      'missionId': row['mission_id'],
      'baseMissionId': row['base_mission_id'],
      'week': row['week'],
      'status': row['status'],
      'updatedAt': row['updated_at'],
    });
  }

  Map<String, dynamic> _reviewRow(WeeklyReview review) => {
    'user_id': _userId,
    'week': review.week,
    'completed_at': review.completedAt.toUtc().toIso8601String(),
    'phq9': review.phq9,
    'gad7': review.gad7,
    'safety_check': review.safetyCheck.storageKey,
    'risk_band': review.riskBand.storageKey,
    'check_in_count': review.checkInCount,
    'missions_done': review.missionsDone,
  };

  WeeklyReview _reviewFromRow(Map<String, dynamic> row) {
    return WeeklyReview.fromJson({
      'week': row['week'],
      'completedAt': row['completed_at'],
      'phq9': row['phq9'],
      'gad7': row['gad7'],
      'safetyCheck': row['safety_check'],
      'riskBand': row['risk_band'],
      'checkInCount': row['check_in_count'],
      'missionsDone': row['missions_done'],
    });
  }

  Map<String, dynamic> _journalRow(JournalEntry entry) => {
    'user_id': _userId,
    'id': entry.id,
    'day_key': entry.dayKey,
    'prompt_id': entry.promptId,
    'prompt_title': entry.promptTitle,
    'prompt_question': entry.promptQuestion,
    'body': entry.body,
    'created_at': entry.createdAt.toUtc().toIso8601String(),
    'updated_at': entry.updatedAt.toUtc().toIso8601String(),
  };

  JournalEntry _journalFromRow(Map<String, dynamic> row) {
    return JournalEntry.fromJson({
      'id': row['id'],
      'dayKey': _dayKey(row['day_key']),
      'promptId': row['prompt_id'],
      'promptTitle': row['prompt_title'],
      'promptQuestion': row['prompt_question'],
      'body': row['body'],
      'createdAt': row['created_at'],
      'updatedAt': row['updated_at'],
    });
  }

  /// PostgREST returns `date` columns as `YYYY-MM-DD`, but tolerate a full
  /// timestamp if a driver ever changes that representation.
  String _dayKey(Object? value) {
    final raw = value?.toString() ?? '';
    return raw.length >= 10 ? raw.substring(0, 10) : raw;
  }
}

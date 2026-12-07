import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:iwosan/app.dart';
import 'package:iwosan/data/auth_service.dart';
import 'package:iwosan/models/account.dart';
import 'package:iwosan/models/consent_record.dart';
import 'package:iwosan/models/user_profile.dart';
import 'package:iwosan/screens/auth/auth_screen.dart';
import 'package:iwosan/screens/auth/change_password_screen.dart';
import 'package:iwosan/screens/auth/password_reset_screen.dart';
import 'package:iwosan/screens/auth/therapist_application_screen.dart';
import 'package:iwosan/state/app_scope.dart';
import 'package:iwosan/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'client sign-in records a real identity without faking a therapist',
    () async {
      SharedPreferences.setMockInitialValues({});
      final fake = _FakeAuth();
      final state = await AppState.load(authService: fake);

      final result = await state.signInClient(
        email: 'client@example.com',
        password: 'correct horse battery',
      );

      expect(result.signedIn, isTrue);
      expect(state.isSignedIn, isTrue);
      expect(state.accountEmail, 'client@example.com');
      expect(state.isTherapistApplicant, isFalse);
      expect(state.isTherapistAccount, isFalse);
    },
  );

  test(
    'therapist sign-up persists the therapist entry and submits separately',
    () async {
      SharedPreferences.setMockInitialValues({});
      final fake = _FakeAuth();
      final state = await AppState.load(authService: fake);

      await state.signUpTherapist(
        email: 'therapist@example.com',
        password: 'correct horse battery',
      );

      expect(fake.lastMetadata?['account_audience'], 'therapist');
      expect(state.isTherapistAccount, isTrue);
      expect(state.isTherapistApplicant, isFalse);

      await state.submitTherapistApplication(_draft());

      expect(state.isTherapistApplicant, isTrue);
      expect(
        state.therapistApplication?.status,
        TherapistVerificationStatus.pending,
      );
      expect(state.isVerifiedTherapist, isFalse);
    },
  );

  test(
    'the therapist entry rejects a client account with no application',
    () async {
      SharedPreferences.setMockInitialValues({});
      final fake = _FakeAuth();
      final state = await AppState.load(authService: fake);

      await expectLater(
        state.signInTherapist(
          email: 'client@example.com',
          password: 'correct horse battery',
        ),
        throwsA(isA<AuthServiceException>()),
      );
      expect(state.isSignedIn, isFalse);
      expect(state.isTherapistAccount, isFalse);
      expect(fake.signOutCalls, 1);
    },
  );

  test('therapist status is server data, not an automatic approval', () async {
    SharedPreferences.setMockInitialValues({});
    final fake = _FakeAuth(
      identity: const AuthIdentity(
        id: 'therapist-1',
        email: 'therapist@example.com',
        audience: AccountAudience.therapist,
      ),
      application: _application(TherapistVerificationStatus.verified),
    );
    final state = await AppState.load(authService: fake);

    expect(state.isTherapistAccount, isTrue);
    expect(state.isTherapistApplicant, isTrue);
    expect(state.isVerifiedTherapist, isTrue);
  });

  test(
    'a different client account cannot reuse another account local space',
    () async {
      final now = DateTime(2026, 12, 7, 9);
      final profile = UserProfile(
        pseudonym: 'Still Water',
        createdAt: now,
        consents: [
          for (final type in ConsentType.values.where(
            (type) => type.isRequired,
          ))
            ConsentRecord(type: type, version: '1.0', grantedAt: now),
        ],
      );
      SharedPreferences.setMockInitialValues({
        AppState.storageKey: jsonEncode(profile.toJson()),
        AppState.accountOwnerStorageKey: 'another-account',
      });
      final fake = _FakeAuth();
      final state = await AppState.load(authService: fake);

      await expectLater(
        state.signInClient(
          email: 'different@example.com',
          password: 'correct horse battery',
        ),
        throwsA(isA<AuthServiceException>()),
      );
      expect(state.isSignedIn, isFalse);
      expect(fake.signOutCalls, 1);
    },
  );

  test('a saved intake draft also blocks a different client account', () async {
    SharedPreferences.setMockInitialValues({
      AppState.intakeDraftStorageKey: jsonEncode({'step': 2}),
      AppState.accountOwnerStorageKey: 'another-account',
    });
    final fake = _FakeAuth();
    final state = await AppState.load(authService: fake);

    await expectLater(
      state.signInClient(
        email: 'different@example.com',
        password: 'correct horse battery',
      ),
      throwsA(isA<AuthServiceException>()),
    );
    expect(state.isSignedIn, isFalse);
    expect(fake.signOutCalls, 1);
  });

  test('a server sign-out clears the local signed-in view', () async {
    SharedPreferences.setMockInitialValues({});
    final fake = _FakeAuth(
      identity: const AuthIdentity(
        id: 'therapist-1',
        email: 'therapist@example.com',
        audience: AccountAudience.therapist,
      ),
      application: _application(TherapistVerificationStatus.verified),
    );
    final state = await AppState.load(authService: fake);
    expect(state.isSignedIn, isTrue);
    expect(state.isVerifiedTherapist, isTrue);

    fake.emit(const AuthSessionEvent.signedOut());
    await Future<void>.delayed(Duration.zero);

    expect(state.isSignedIn, isFalse);
    expect(state.isTherapistAccount, isFalse);
    expect(state.therapistApplication, isNull);
  });

  test('a user update refreshes the email without changing the role', () async {
    SharedPreferences.setMockInitialValues({});
    final fake = _FakeAuth(
      identity: const AuthIdentity(id: 'client-1', email: 'old@example.com'),
    );
    final state = await AppState.load(authService: fake);

    fake.emit(
      const AuthSessionEvent(
        AuthSessionEventType.userUpdated,
        identity: AuthIdentity(id: 'client-1', email: 'new@example.com'),
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(state.accountEmail, 'new@example.com');
    expect(state.isTherapistAccount, isFalse);
  });

  test(
    'password reset and password change stay behind the auth service',
    () async {
      SharedPreferences.setMockInitialValues({});
      final fake = _FakeAuth(
        identity: const AuthIdentity(
          id: 'client-1',
          email: 'client@example.com',
        ),
      );
      final state = await AppState.load(authService: fake);

      await state.requestPasswordReset('client@example.com');
      expect(fake.resetCalls, 1);
      expect(fake.lastResetEmail, 'client@example.com');

      await state.updatePassword('a different password');
      expect(fake.passwordCalls, 1);
      expect(fake.lastPassword, 'a different password');
    },
  );

  test('password change is refused before sign-in', () async {
    SharedPreferences.setMockInitialValues({});
    final fake = _FakeAuth();
    final state = await AppState.load(authService: fake);

    await expectLater(
      state.updatePassword('a different password'),
      throwsA(isA<AuthServiceException>()),
    );
    expect(fake.passwordCalls, 0);
  });

  testWidgets('password reset requests one generic email', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final fake = _FakeAuth();
    final state = await AppState.load(authService: fake);

    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(state: state, child: const PasswordResetScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'client@example.com');
    await tester.ensureVisible(find.text('Send reset link'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    expect(fake.resetCalls, 1);
    expect(find.text('Check your\nemail.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('signed-in password change updates only the account', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final fake = _FakeAuth(
      identity: const AuthIdentity(id: 'client-1', email: 'client@example.com'),
    );
    final state = await AppState.load(authService: fake);

    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(state: state, child: const ChangePasswordScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'a different password');
    await tester.enterText(fields.at(1), 'a different password');
    await tester.ensureVisible(find.text('Update password'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update password'));
    await tester.pumpAndSettle();

    expect(fake.passwordCalls, 1);
    expect(find.text('Password\nupdated.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('password reset survives 200% text at 320px', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load(authService: _FakeAuth());
    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(state: state, child: const PasswordResetScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Send reset link'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('password change survives 200% text at 320px', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load(
      authService: _FakeAuth(
        identity: const AuthIdentity(
          id: 'client-1',
          email: 'client@example.com',
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(state: state, child: const ChangePasswordScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Update password'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('client account form survives 200% text at 320px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load(authService: _FakeAuth());
    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(
          state: state,
          child: const AuthScreen(audience: AuthAudience.client),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your care space,\nheld privately.'), findsOneWidget);
    await tester.ensureVisible(find.text('Forgot password?'));
    expect(find.text('Forgot password?'), findsOneWidget);
    await tester.ensureVisible(find.text('Email'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('therapist application form survives 200% text at 320px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load(
      authService: _FakeAuth(
        identity: const AuthIdentity(
          id: 'therapist-1',
          email: 'therapist@example.com',
          audience: AccountAudience.therapist,
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: AppScope(state: state, child: const TherapistApplicationScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your application.'), findsOneWidget);
    await tester.ensureVisible(find.text('Submit application'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a therapist account opens the status gate, not the client shell',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final fake = _FakeAuth(
        identity: const AuthIdentity(
          id: 'therapist-1',
          email: 'therapist@example.com',
          audience: AccountAudience.therapist,
        ),
        application: _application(TherapistVerificationStatus.pending),
      );
      final state = await AppState.load(authService: fake);

      await tester.pumpWidget(IwosanApp(state: state));
      await tester.pumpAndSettle();

      expect(find.text('Application\nunder review.'), findsOneWidget);
      expect(find.text('NO CLIENT DATA'), findsOneWidget);
      expect(find.text('SESSIONS NOT LIVE'), findsOneWidget);
      expect(find.text('Get started'), findsNothing);
      expect(find.text('Home'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

TherapistApplicationDraft _draft() {
  return const TherapistApplicationDraft(
    fullName: 'Ada Test',
    professionalBody: 'Clinical psychologist',
    registrationNumber: 'TEST-123',
    country: 'Nigeria / Lagos',
    languages: ['English', 'Yoruba'],
    focusAreas: ['Anxiety', 'Grief'],
    yearsExperience: 7,
  );
}

TherapistApplication _application(TherapistVerificationStatus status) {
  return TherapistApplication(
    id: 'application-1',
    userId: 'therapist-1',
    status: status,
    fullName: 'Ada Test',
    professionalBody: 'Clinical psychologist',
    registrationNumber: 'TEST-123',
    country: 'Nigeria / Lagos',
    languages: const ['English', 'Yoruba'],
    focusAreas: const ['Anxiety', 'Grief'],
    yearsExperience: 7,
    createdAt: DateTime(2026, 12, 7, 10),
  );
}

class _FakeAuth implements AuthService {
  _FakeAuth({this.identity, this.application});

  AuthIdentity? identity;
  TherapistApplication? application;
  Map<String, dynamic>? lastMetadata;
  int signOutCalls = 0;
  int resetCalls = 0;
  int passwordCalls = 0;
  String? lastResetEmail;
  String? lastPassword;
  final _events = StreamController<AuthSessionEvent>.broadcast();

  void emit(AuthSessionEvent event) => _events.add(event);

  @override
  bool get isAvailable => true;

  @override
  Stream<AuthSessionEvent> get authEvents => _events.stream;

  @override
  Future<AuthIdentity?> currentIdentity() async => identity;

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    identity ??= AuthIdentity(id: 'new-account', email: email);
    return AuthResult.signedIn(identity!);
  }

  @override
  Future<AuthResult> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  }) async {
    lastMetadata = metadata;
    identity = AuthIdentity(
      id: 'new-account',
      email: email,
      audience: AccountAudience.fromStorage(metadata?['account_audience']),
    );
    return AuthResult.signedIn(identity!);
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    identity = null;
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    resetCalls++;
    lastResetEmail = email;
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    if (identity == null) {
      throw const AuthServiceException(
        'Sign in again before changing the password.',
      );
    }
    passwordCalls++;
    lastPassword = newPassword;
  }

  @override
  Future<TherapistApplication?> fetchTherapistApplication() async =>
      application;

  @override
  Future<TherapistApplication> submitTherapistApplication(
    TherapistApplicationDraft draft,
  ) async {
    application = _application(TherapistVerificationStatus.pending);
    return application!;
  }
}

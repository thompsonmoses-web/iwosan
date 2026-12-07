import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:iwosan/app.dart';
import 'package:iwosan/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpFresh(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load();
    await tester.pumpWidget(IwosanApp(state: state));
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('client account entry is visible and honestly disabled', (
    tester,
  ) async {
    await pumpFresh(tester);

    await tapVisible(tester, find.text('Client sign in'));

    expect(find.text('Accounts are not\nconfigured yet.'), findsOneWidget);
    expect(
      find.textContaining('No email or password is collected'),
      findsOneWidget,
    );
    expect(find.text('Email'), findsNothing);
    expect(find.text('Password'), findsNothing);
    expect(find.text('Create account'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the therapist entry has a separate sign-in that is disabled', (
    tester,
  ) async {
    await pumpFresh(tester);

    await tapVisible(tester, find.text('For therapists'));
    expect(find.text('Already have a therapist account?'), findsOneWidget);

    await tapVisible(tester, find.text('Therapist sign in'));

    expect(
      find.textContaining('No therapist account is created'),
      findsOneWidget,
    );
    expect(find.text('Email'), findsNothing);
    expect(find.text('Password'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

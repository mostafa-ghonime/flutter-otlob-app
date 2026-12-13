import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/auth_service.dart';
import 'package:otlob_app/widgets/services_banner.dart';

class _FakeAuth implements fb.FirebaseAuth {
  fb.User? _current;
  set current(fb.User? user) => _current = user;

  @override
  fb.User? get currentUser => _current;

  @override
  Stream<fb.User?> authStateChanges() => const Stream<fb.User?>.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not part of this test.');
}

Widget app() {
  return MaterialApp(
    builder: (BuildContext context, Widget? child) =>
        ServicesBanner(child: child ?? const SizedBox.shrink()),
    home: const Scaffold(body: Text('home screen')),
  );
}

void main() {
  tearDown(() {
    AppServices.auth = null;
    AppServices.ready.value = false;
  });

  testWidgets('a fast connection never sees the banner', (WidgetTester tester) async {
    AppServices.auth = AuthService(_FakeAuth()..current = null);
    AppServices.ready.value = true;
    await tester.pumpWidget(app());
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('No connection. Showing the bundled menu.'), findsNothing);
  });

  testWidgets('the banner waits two seconds before it says anything',
      (WidgetTester tester) async {
    AppServices.auth = null;
    AppServices.ready.value = false;
    await tester.pumpWidget(app());

    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('Connecting\u2026'), findsNothing,
        reason: 'the banner showed before its two seconds were up');

    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Connecting\u2026'), findsOneWidget);
  });

  testWidgets('a connection that never arrives says what the app is running on',
      (WidgetTester tester) async {
    AppServices.auth = null;
    AppServices.ready.value = true;
    await tester.pumpWidget(app());
    await tester.pump(const Duration(milliseconds: 2500));

    expect(find.text('No connection. Showing the bundled menu.'), findsOneWidget);
    expect(find.text('home screen'), findsOneWidget, reason: 'the app must still be usable');
  });
}

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/app.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/profile/settings_screen.dart';
import 'package:otlob_app/screens/shell/shell_scaffold.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/auth_service.dart';

import '../support/harness.dart';

/// A FirebaseAuth that speaks only what the app asks for: who is signed in, and
/// the stream that says when that changes. The stream is driven by hand so a
/// test can hold it back, or make it say the wrong thing for a moment.
class _FakeAuth implements fb.FirebaseAuth {
  final StreamController<fb.User?> states =
      StreamController<fb.User?>.broadcast();

  /// The signed in user as the fake holds it. A test can set it to a session
  /// the state stream has not spoken about yet.
  fb.User? current;

  /// The session changed and the stream says so.
  void emit(fb.User? user) {
    current = user;
    states.add(user);
  }

  @override
  fb.User? get currentUser => current;

  @override
  Stream<fb.User?> authStateChanges() => states.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    '${invocation.memberName} is not part of this test.',
  );
}

class _FakeUser implements fb.User {
  @override
  String get uid => 'uid-nour';

  @override
  String? get displayName => 'Nour Adel';

  @override
  String? get email => 'nour@bite.app';

  @override
  String? get photoURL => null;

  @override
  List<fb.UserInfo> get providerData => const <fb.UserInfo>[];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    '${invocation.memberName} is not part of this test.',
  );
}

/// Pumps frames until the screen has drawn, without waiting on the loading
/// timers the screens keep running.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  late _FakeAuth fake;

  setUp(() {
    fake = _FakeAuth();
    AppServices.auth = AuthService(fake);
  });

  tearDown(() {
    AppServices.auth = null;
    unawaited(fake.states.close());
  });

  Future<GoRouter> open(WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(const ProviderScope(child: OtlobApp()));
    await settle(tester);
    // The router the app is actually running, so a test drives the same gate
    // the person does.
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    return app.routerConfig! as GoRouter;
  }

  testWidgets(
    'a sign up whose session arrives after the route still lands on Home',
    (tester) async {
      final router = await open(tester);

      router.go(AppRoutes.signup);
      await settle(tester);
      expect(find.byType(LoginScreen), findsNothing);

      // The account now exists in Firebase, but the state stream has not spoken.
      fake.current = _FakeUser();
      router.go(AppRoutes.home);
      await settle(tester);

      expect(
        find.byType(LoginScreen),
        findsNothing,
        reason: 'a person who just signed up was sent back to the door',
      );
      expect(find.byType(ShellScaffold), findsOneWidget);

      // And the stream catching up afterwards must not undo it.
      fake.emit(_FakeUser());
      await settle(tester);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(ShellScaffold), findsOneWidget);
    },
  );

  testWidgets(
    'a null emission in the middle of a sign up does not end the session',
    (tester) async {
      fake.current = _FakeUser();
      final router = await open(tester);
      router.go(AppRoutes.home);
      await settle(tester);
      expect(find.byType(ShellScaffold), findsOneWidget);

      // The stream says "nobody" for a moment while the account is already there.
      fake.states.add(null);
      await settle(tester);

      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(ShellScaffold), findsOneWidget);
    },
  );

  testWidgets('signing out from a protected screen lands on the login screen', (
    tester,
  ) async {
    fake.current = _FakeUser();
    final router = await open(tester);
    router.go(AppRoutes.settings);
    await settle(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);

    fake.emit(null);
    await settle(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SettingsScreen), findsNothing);
  });

  testWidgets('a session that expires leaves no stale screen behind', (
    tester,
  ) async {
    fake.current = _FakeUser();
    final router = await open(tester);
    router.go(AppRoutes.home);
    await settle(tester);
    expect(find.byType(ShellScaffold), findsOneWidget);

    fake.emit(null);
    await settle(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(ShellScaffold), findsNothing);
  });
}

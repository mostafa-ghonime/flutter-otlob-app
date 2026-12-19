import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/auth_service.dart';
import 'package:otlob_app/state/auth_providers.dart';

import '../support/harness.dart';

/// A FirebaseAuth that answers the reset call and nothing else.
///
/// The call itself is recorded, so a test can say which address went out, and
/// the error can be set to the code the provider would raise for an address
/// nobody uses.
class _FakeAuth implements fb.FirebaseAuth {
  final List<String> sent = <String>[];
  String? failWith;

  @override
  Stream<fb.User?> authStateChanges() => const Stream<fb.User?>.empty();

  @override
  fb.User? get currentUser => null;

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    fb.ActionCodeSettings? actionCodeSettings,
  }) async {
    if (failWith != null) {
      throw fb.FirebaseAuthException(code: failWith!);
    }
    sent.add(email);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    '${invocation.memberName} is not part of this test.',
  );
}

void main() {
  late _FakeAuth fake;

  setUp(() {
    fake = _FakeAuth();
    AppServices.auth = AuthService(fake);
  });

  tearDown(() {
    AppServices.auth = null;
  });

  Future<void> open(WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith((ref) => AppServices.auth)],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
  }

  testWidgets('the link sends a reset mail to the typed address', (
    tester,
  ) async {
    await open(tester);

    await tester.enterText(find.byType(TextFormField).first, 'nour@bite.app');
    await tester.tap(find.text('Forgot password'));
    await tester.pumpAndSettle();

    expect(fake.sent, <String>['nour@bite.app']);
    expect(
      find.text('Reset link sent to nour@bite.app. Check that inbox.'),
      findsOneWidget,
    );
  });

  testWidgets('an address no account uses says so instead of staying silent', (
    tester,
  ) async {
    fake.failWith = 'user-not-found';
    await open(tester);

    await tester.enterText(find.byType(TextFormField).first, 'nobody@bite.app');
    await tester.tap(find.text('Forgot password'));
    await tester.pumpAndSettle();

    expect(fake.sent, isEmpty);
    expect(find.text('No account uses that email address.'), findsOneWidget);
  });

  testWidgets('an empty field asks for the address and sends nothing', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.text('Forgot password'));
    await tester.pumpAndSettle();

    expect(fake.sent, isEmpty);
    expect(
      find.text('Type the email you signed up with, then tap Forgot password.'),
      findsOneWidget,
    );
  });
}

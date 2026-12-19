import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/fake_auth.dart';
import '../support/harness.dart';

/// The sign-in paths a person actually meets, driven through the login screen
/// with a session the test controls: a wrong password, a dead connection, a
/// cancelled GitHub window, and a GitHub account that shares no email.
void main() {
  tearDown(() => AppServices.auth = null);

  Widget app(FakeAuth auth) {
    return ProviderScope(
      overrides: [authProvider.overrideWith((ref) => auth)],
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: GoRouter(
          initialLocation: AppRoutes.login,
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.login,
              builder: (context, state) => const LoginScreen(),
            ),
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) =>
                  const Scaffold(body: Text('home screen')),
            ),
            GoRoute(
              path: AppRoutes.signup,
              builder: (context, state) =>
                  const Scaffold(body: Text('signup screen')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> submitEmail(
    WidgetTester tester,
    String email,
    String pass,
  ) async {
    await tester.enterText(find.byType(TextFormField).first, email);
    await tester.enterText(find.byType(TextFormField).last, pass);
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
  }

  testWidgets('a wrong password says so and stays on the screen', (
    tester,
  ) async {
    useTallPhone(tester);
    final auth = FakeAuth(
      succeeds: false,
      failWith: 'That password is not right for this account.',
    );
    await tester.pumpWidget(app(auth));

    await submitEmail(tester, 'reviewer@bite.app', 'wrongpass');

    expect(
      find.text('That password is not right for this account.'),
      findsOneWidget,
    );
    expect(find.text('home screen'), findsNothing);
  });

  testWidgets('a dead connection says so rather than spinning', (tester) async {
    useTallPhone(tester);
    final auth = FakeAuth(
      succeeds: false,
      failWith: 'No connection. Try again once the device is online.',
    );
    await tester.pumpWidget(app(auth));

    await submitEmail(tester, 'reviewer@bite.app', 'secret123');

    expect(
      find.text('No connection. Try again once the device is online.'),
      findsOneWidget,
    );
  });

  testWidgets('a successful sign in lands on home', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app(FakeAuth()));

    await submitEmail(tester, 'reviewer@bite.app', 'secret123');

    expect(find.text('home screen'), findsOneWidget);
  });

  testWidgets('a GitHub window closed halfway leaves the person on the login', (
    tester,
  ) async {
    useTallPhone(tester);
    final auth = FakeAuth(
      githubFailsWith: 'The GitHub window closed before the sign-in finished.',
    );
    await tester.pumpWidget(app(auth));

    await tester.tap(find.text('GitHub'));
    await tester.pumpAndSettle();

    expect(
      find.text('The GitHub window closed before the sign-in finished.'),
      findsOneWidget,
    );
    expect(find.text('home screen'), findsNothing);
  });

  testWidgets('a GitHub account with no email is refused with a sentence', (
    tester,
  ) async {
    useTallPhone(tester);
    final auth = FakeAuth(
      githubFailsWith:
          'GitHub did not share an email address. Make an email public on '
          'GitHub, or sign in with email instead.',
    );
    await tester.pumpWidget(app(auth));

    await tester.tap(find.text('GitHub'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('GitHub did not share an email address'),
      findsOneWidget,
    );
    expect(auth.isSignedIn, isFalse);
  });
}

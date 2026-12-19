import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/profile/profile_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/fake_auth.dart';
import '../support/harness.dart';

/// Signing out has to land on the login screen.
///
/// It used a named route on the Navigator, which this app does not configure,
/// so the press threw and nothing happened at all: a person taps Sign out and
/// stays signed in.
void main() {
  tearDown(() => AppServices.auth = null);

  testWidgets('signing out lands on the login screen', (tester) async {
    final auth = FakeAuth(
      user: const AppUser(uid: 'u1', email: 'a@b.c'),
    );
    AppServices.auth = auth;
    useTallPhone(tester);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
          authProvider.overrideWith((ref) => auth),
        ],
        child: Builder(
          builder: (context) => MediaQuery(
            // The categories rail drifts while it is on screen, so a screen
            // carrying it never settles; the platform's reduced-motion setting
            // is the same switch, and the drift has its own test without it.
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: MaterialApp.router(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          routerConfig: GoRouter(
            initialLocation: AppRoutes.profile,
            routes: buildRoutes(),
          ),
        ),
      ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(auth.isSignedIn, isFalse, reason: 'the session has to end');
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}

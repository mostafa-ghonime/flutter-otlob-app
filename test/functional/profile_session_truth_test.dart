// Profile must not turn a dead shop session into an empty account.
//
// With the app's session alive and the shop's gone, the screen used to read
// "0 Orders / 0 Saved / 0 Addresses" for an account that has orders and an
// address. A zero is a fact; this was a guess. The counts now say they do not
// know, and the screen carries the same notice the other tabs carry.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/models/order_models.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/profile/profile_screen.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/fake_auth.dart';
import '../support/harness.dart';

class _ShopSession extends ApiSession {
  @override
  AccountUser? build() => const AccountUser(
    displayName: 'QA',
    email: 'qa@example.com',
    token: 'token',
  );
}

Future<void> pumpProfile(
  WidgetTester tester, {
  required bool shopSignedIn,
}) async {
  useTallPhone(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cartProvider.overrideWith((ref) => CartModel()),
        authProvider.overrideWith(
          (ref) => FakeAuth(user: const AppUser(uid: 'u1', email: 'qa@example.com')),
        ),
        if (shopSignedIn) apiSessionProvider.overrideWith(_ShopSession.new),
      ],
      child: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: appRouter(initialLocation: AppRoutes.profile),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a dead shop session is a notice, not three zeroes', (
    tester,
  ) async {
    await pumpProfile(tester, shopSignedIn: false);

    expect(find.byType(ProfileScreen), findsOneWidget);
    // The shell keeps the tabs alive, so the notice is looked for inside this
    // screen rather than anywhere in the tree.
    final profile = find.byType(ProfileScreen);
    expect(
      find.descendant(of: profile, matching: find.text('Your shop session ended')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: profile, matching: find.text('Sign in')),
      findsOneWidget,
    );
    // The two shop counts are unknown, and say so rather than reading as zero.
    // Saved is the device's own list and a real zero, so it stays a number.
    expect(
      find.descendant(of: profile, matching: find.text('-')),
      findsNWidgets(2),
    );
    expect(
      find.descendant(of: profile, matching: find.text('0')),
      findsOneWidget,
    );
  });

  testWidgets('a live shop session shows no notice', (tester) async {
    await pumpProfile(tester, shopSignedIn: true);

    expect(find.text('Your shop session ended'), findsNothing);
  });

  testWidgets('an empty answer from a dead session is still a dash', (
    tester,
  ) async {
    // The case the screen actually hit: the token is gone, so the orders call
    // short-circuits to an empty list instead of throwing. An empty list is
    // not a measured zero, and the tile must not print one.
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
          authProvider.overrideWith(
            (ref) => FakeAuth(
              user: const AppUser(uid: 'u1', email: 'qa@example.com'),
            ),
          ),
          shopOrdersProvider.overrideWith((ref) async => <PlacedOrder>[]),
        ],
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: appRouter(initialLocation: AppRoutes.profile),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    final profile = find.byType(ProfileScreen);
    expect(
      find.descendant(of: profile, matching: find.text('Your shop session ended')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: profile, matching: find.text('-')),
      findsNWidgets(2),
    );
    // Saved is the device's own list: a real zero, and it stays a number.
    expect(
      find.descendant(of: profile, matching: find.text('0')),
      findsOneWidget,
    );
  });
}

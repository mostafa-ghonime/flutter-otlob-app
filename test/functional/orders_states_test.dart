// Three failures, three different answers on the Orders screen.
//
// The screen used to leave a customer watching a spinner: the shop's list never
// settled into a sentence. Each way it can end now has its own words, and the
// empty case draws the screen the design drew for it rather than a stand-in.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/store_api.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/models/order_models.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/scene/orders_empty_scene.dart';

import '../support/fake_auth.dart';
import '../support/harness.dart';

/// A shop session that is simply there.
class _SignedIn extends ApiSession {
  @override
  AccountUser? build() => const AccountUser(
    displayName: 'Reviewer',
    email: 'reviewer@bite.app',
    token: 'token',
  );
}

/// A shop session the host has already refused.
class _LostSession extends ShopSessionLost {
  @override
  bool build() => true;
}

/// The shop's orders call, answered by the test instead of a host.
class _FakeStore extends StoreApi {
  _FakeStore(this.answer);

  final Future<List<PlacedOrder>> Function() answer;

  @override
  Future<List<PlacedOrder>> orders() => answer();
}

Future<void> pumpOrders(WidgetTester tester, Future<List<PlacedOrder>> Function() answer) async {
  useTallPhone(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiSessionProvider.overrideWith(_SignedIn.new),
        storeApiProvider.overrideWithValue(_FakeStore(answer)),
      ],
      child: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: appRouter(initialLocation: AppRoutes.orders),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a session the shop no longer knows asks for a sign-in', (
    tester,
  ) async {
    await pumpOrders(tester, () async {
      throw const ApiException('notFound', 'Not Found');
    });

    expect(find.text('Sign in again to see your orders.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a failure on the shop side says so and offers a retry', (
    tester,
  ) async {
    await pumpOrders(tester, () async {
      throw const ApiException('status', 'Server Error');
    });

    expect(
      find.textContaining('for your orders'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('an account with no orders gets the empty screen, not a spinner', (
    tester,
  ) async {
    await pumpOrders(tester, () async => const <PlacedOrder>[]);

    expect(find.byType(OrdersEmptyScene), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  test('a failing shop is asked once, not ten times', () async {
    // Riverpod 3 retries a failed provider on its own, and while it retries the
    // provider stays loading, so the screen never reaches its sentence. This is
    // the measurement of the policy: one call, one failure, one answer.
    var calls = 0;
    final api = StoreApi(
      baseUrl: 'https://shop.test',
      client: MockClient((request) async {
        calls++;
        return http.Response('{"statusCode":500}', 500);
      }),
    )..token = 'token';
    final container = ProviderContainer(
      overrides: [
        apiSessionProvider.overrideWith(_SignedIn.new),
        storeApiProvider.overrideWithValue(api),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(shopOrdersProvider.future),
      throwsA(isA<ApiException>()),
    );
    // Long enough for several of the automatic retries to have fired.
    await Future<void>.delayed(const Duration(seconds: 3));

    expect(calls, 1, reason: 'the shop was asked $calls times');
  });

  testWidgets('a rejected shop session is not the empty screen', (tester) async {
    // The app knows the person and the shop has stopped taking the token. The
    // history is unknown, so the screen says so and offers the way back in;
    // it must not draw the screen for somebody who never ordered.
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(
            (ref) => FakeAuth(
              user: const AppUser(uid: 'u1', email: 'qa@example.com'),
            ),
          ),
          // The shop refused the token in this run, which is the state that
          // used to draw the empty screen.
          shopSessionLostProvider.overrideWith(_LostSession.new),
        ],
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: appRouter(initialLocation: AppRoutes.orders),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    final orders = find.byType(OrdersScreen);
    expect(orders, findsOneWidget);
    expect(
      find.descendant(of: orders, matching: find.text('Your shop session ended')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: orders, matching: find.byType(OrdersEmptyScene)),
      findsNothing,
    );
  });
}

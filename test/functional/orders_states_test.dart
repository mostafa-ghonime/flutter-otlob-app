// Three failures, three different answers on the Orders screen.
//
// The screen used to leave a customer watching a spinner: the shop's list never
// settled into a sentence. Each way it can end now has its own words, and the
// empty case draws the screen the design drew for it rather than a stand-in.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/store_api.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/models/order_models.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/scene/orders_empty_scene.dart';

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
}

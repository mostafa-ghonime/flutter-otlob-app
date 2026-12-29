// A destination is a place, not a state the shell keeps.
//
// The five tabs used to be state inside one shell built five times: tapping
// Explore moved the bar and left the address at /home, so a reload came back
// to Home and a copied link was wrong. They are five addresses now, and this
// is the measurement of that: the tap writes the address, a cold load of an
// address opens that tab, and the shell is never replaced under the bar (the
// replacement is what tore a RenderFlex out of its own layout pass).
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/orders/order_by_number_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/auth_service.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/app_bottom_nav.dart';

import '../support/harness.dart';

/// A FirebaseAuth that says somebody is signed in and never changes its mind.
class _SignedIn implements fb.FirebaseAuth {
  @override
  fb.User? get currentUser => _FakeUser();

  @override
  Stream<fb.User?> authStateChanges() => Stream<fb.User?>.value(_FakeUser());

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    '${invocation.memberName} is not part of this test.',
  );
}

class _FakeUser implements fb.User {
  @override
  String get uid => 'test-uid';

  @override
  String? get email => 'reviewer@bite.app';

  @override
  String? get displayName => 'Reviewer';

  @override
  String? get photoURL => null;

  @override
  List<fb.UserInfo> get providerData => const <fb.UserInfo>[];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    '${invocation.memberName} is not part of this test.',
  );
}

void main() {
  setUp(() {
    AppServices.auth = AuthService(_SignedIn());
    AppServices.ready.value = true;
  });

  tearDown(() {
    AppServices.auth = null;
    AppServices.ready.value = false;
  });

  Future<GoRouter> open(WidgetTester tester, String location) async {
    useTallPhone(tester);
    final router = createRouter(initialLocation: location);
    await tester.pumpWidget(
      ProviderScope(
        child: Builder(
          builder: (context) => MediaQuery(
            // The home screen carries a drifting rail and an auto-advancing
            // banner; this test is about addresses, not about motion.
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    return router;
  }

  String addressOf(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.path;

  const List<String> tabs = <String>[
    AppRoutes.home,
    AppRoutes.explore,
    AppRoutes.cart,
    AppRoutes.orders,
    AppRoutes.profile,
  ];

  int barIndex(WidgetTester tester) =>
      tester.widget<AppBottomNav>(find.byType(AppBottomNav)).currentIndex;

  testWidgets('each destination writes its own address', (tester) async {
    final router = await open(tester, AppRoutes.home);
    expect(addressOf(router), AppRoutes.home);

    const Map<String, int> destinations = <String, int>{
      'Explore': 1,
      'Cart': 2,
      'Orders': 3,
      'Profile': 4,
      'Home': 0,
    };

    for (final MapEntry<String, int> destination in destinations.entries) {
      await tester.tap(
        find.descendant(
          of: find.byType(AppBottomNav),
          matching: find.text(destination.key),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        addressOf(router),
        tabs[destination.value],
        reason: 'tapping ${destination.key} left the address behind',
      );
      expect(barIndex(tester), destination.value);
    }
  });

  testWidgets('a cold load of a tab opens that tab', (tester) async {
    await open(tester, AppRoutes.cart);

    expect(barIndex(tester), 2);
  });

  testWidgets('an order opens above the shell, and the address keeps it', (
    tester,
  ) async {
    final router = await open(tester, AppRoutes.orderInListPath('1042'));

    expect(find.byType(OrderByNumberScreen), findsOneWidget);
    // The frame is still there underneath: the detail covers the bar, it does
    // not replace it. Offstage because the page above it is opaque, which is
    // exactly the covering this app has always done.
    expect(
      find.byType(AppBottomNav, skipOffstage: false),
      findsOneWidget,
    );
    expect(find.byType(AppBottomNav), findsNothing);

    // And Back lands on the list the order came from, at its own address.
    router.pop();
    await tester.pumpAndSettle();
    expect(addressOf(router), AppRoutes.orders);
    expect(find.byType(AppBottomNav), findsOneWidget);
    expect(barIndex(tester), 3);
  });
}

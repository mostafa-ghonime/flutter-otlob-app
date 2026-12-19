import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/screens/notifications/notifications_screen.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/fake_auth.dart';
import '../support/fake_notifications.dart';
import '../support/harness.dart';

/// The two controls on the notifications screen that had never run: marking one
/// read, and marking all read.
void main() {
  late FakeNotifications feed;

  setUp(() {
    feed = FakeNotifications(<AppNotification>[
      AppNotification(
        id: 'n1',
        title: 'Order #10246 is being prepared',
        body: 'The kitchen has your order and has started on it.',
        at: DateTime(2026, 12, 18, 10),
        read: false,
      ),
      AppNotification(
        id: 'n2',
        title: 'Order delivered',
        body: 'Order #10245 arrived.',
        at: DateTime(2026, 12, 17, 20),
        read: false,
      ),
    ]);
    // The screen reads the account from the session; without a user it draws
    // the signed-out state and never subscribes, which is why the feed looked
    // empty on the first run.
    AppServices.auth = FakeAuth(user: const AppUser(uid: 'u1'));
    AppServices.notifications = feed;
  });

  tearDown(() {
    AppServices.auth = null;
    AppServices.notifications = null;
  });

  Future<void> pump(WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
          authProvider.overrideWith((ref) => AppServices.auth),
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
            initialLocation: '/screen',
            routes: <RouteBase>[
              GoRoute(
                path: '/screen',
                builder: (context, state) => const NotificationsScreen(),
              ),
              ...buildRoutes(),
            ],
          ),
        ),
      ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  testWidgets('the feed is drawn, with its two items', (tester) async {
    await pump(tester);
    expect(find.text('Order #10246 is being prepared'), findsOneWidget);
    expect(find.text('Order delivered'), findsOneWidget);
  });

  testWidgets('tapping an item marks that one read', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Order #10246 is being prepared'));
    await tester.pumpAndSettle();

    expect(feed.calls, contains('read:n1'));
    expect(feed.items.first.read, isTrue);
    expect(
      feed.items.last.read,
      isFalse,
      reason: 'only the one that was tapped',
    );
  });

  testWidgets('the header marks everything read', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(feed.calls, contains('all'));
    expect(feed.items.every((item) => item.read), isTrue);
  });
}

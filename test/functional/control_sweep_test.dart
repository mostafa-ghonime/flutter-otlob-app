import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/screens/notifications/notifications_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/screens/profile/profile_screen.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/gallery/component_gallery_screen.dart';
import 'package:otlob_app/screens/onboarding/onboarding_screen.dart';
import 'package:otlob_app/screens/profile/addresses_screen.dart';
import 'package:otlob_app/screens/profile/help_support_screen.dart';
import 'package:otlob_app/screens/profile/settings_screen.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/models/app_user.dart';
import 'package:otlob_app/services/notification_repository.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/fake_auth.dart';
import '../support/fake_notifications.dart';
import '../support/fake_orders.dart';
import '../support/harness.dart';

/// Every control on every screen, pressed, with a check that something
/// observable followed.
///
/// The Place order defect was not a dead handler in the end, it was a snackbar
/// over the button, but it was found by pressing a control and finding that
/// nothing happened. This is that, applied to every control the app draws: a
/// control that looks live and does nothing is a defect whether the cause is a
/// missing handler or something painted on top of it.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppServices.auth = FakeAuth(user: const AppUser(uid: 'u1'));
    AppServices.orders = FakeOrders();
    AppServices.notifications = FakeNotifications(<AppNotification>[
      AppNotification(
        id: 'n1',
        title: 'Order #10246 is being prepared',
        body: 'The kitchen has your order and has started on it.',
        at: DateTime(2026, 12, 18, 10),
        read: false,
      ),
    ]);
    AppServices.ready.value = true;
  });

  tearDown(() {
    AppServices.auth = null;
    AppServices.orders = null;
    AppServices.notifications = null;
  });

  /// What the sweep considers a control: the things a finger can press.
  ///
  /// Text fields are left out on purpose: a press on one only moves focus, and
  /// a sweep that counts a focus change as "something happened" would call a
  /// dead button alive.
  Finder controls() => find.byWidgetPredicate((widget) {
    // Only things that claim a tap. A GestureDetector with no onTap is a press
    // animation or a scroll host, and calling it a dead control would bury the
    // real ones.
    if (widget is GestureDetector) return widget.onTap != null;
    if (widget is InkWell) return widget.onTap != null;
    if (widget is IconButton) return widget.onPressed != null;
    if (widget is TextButton) return widget.onPressed != null;
    return false;
  });

  /// One entry per press target: a TextButton contains an InkWell contains a
  /// GestureDetector, and all three have the same rectangle. Counting them three
  /// times reported one dead control as three.
  List<Element> targets(WidgetTester tester) {
    final seen = <String>{};
    final unique = <Element>[];
    for (final element in controls().evaluate()) {
      final rect = tester.getRect(find.byElementPredicate((e) => e == element));
      final key =
          '${rect.left.round()},${rect.top.round()},'
          '${rect.width.round()},${rect.height.round()}';
      if (seen.add(key)) unique.add(element);
    }
    return unique;
  }

  late GoRouter router;

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    CartModel? cart,
  }) async {
    useTallPhone(tester);
    router = GoRouter(
      initialLocation: '/screen',
      routes: <RouteBase>[
        GoRoute(
          path: '/screen',
          builder: (context, state) => Scaffold(body: screen),
        ),
        ...buildRoutes(),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => cart ?? CartModel()),
          authProvider.overrideWith((ref) => AppServices.auth),
        ],
        child: Builder(
          builder: (context) => MediaQuery(
            // The categories rail drifts for as long as it is on screen, so a
            // screen carrying it never settles. This sweep is about controls.
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: MaterialApp.router(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          routerConfig: GoRouter(
            initialLocation: '/screen',
            routes: <RouteBase>[
              GoRoute(
                path: '/screen',
                builder: (context, state) => Scaffold(body: screen),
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

  /// Taps control [index] and reports whether anything observable happened:
  /// a route change, a snackbar, a dialog, or a different number of widgets.
  Future<String?> tapAndObserve(
    WidgetTester tester,
    Widget screen,
    int index, {
    CartModel? cart,
    bool repump = true,
  }) async {
    // Pumping the screen once per control decodes its photographs once per
    // control, and on a box with one core that ran the process out of memory
    // part way through this file. The loop pumps once and re-pumps only when a
    // press actually changed the screen, which is the same thing the sweep is
    // measuring, so a press that changes nothing is measured against the tree
    // it left behind.
    if (repump) await pumpScreen(tester, screen, cart: cart);
    final found = targets(tester);
    if (index >= found.length) return null;
    final before = found.length;
    // Every string on the screen, not just how many there are: a stepper going
    // from 1 to 2 keeps the count and changes the meaning.
    final beforeTexts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .join('|');
    final beforeRoute = router.routerDelegate.currentConfiguration.uri
        .toString();

    final element = found[index];
    final finder = find.byElementPredicate((e) => e == element);
    // A control in a scrolling row may be half past the edge of the row it
    // lives in. A person scrolls it into view before pressing it, so the sweep
    // does too: a tap at the centre of something half off the row lands on the
    // page behind it and reads as a dead control.
    try {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
    } on Object catch (_) {
      // Not inside a scrollable: nothing to scroll.
    }
    final rect = tester.getRect(finder);
    if (rect.isEmpty) return 'zero-sized';
    // A control below the fold cannot be pressed, and calling that dead would
    // bury the ones that can be pressed and do nothing.
    final viewport = tester.view.physicalSize / tester.view.devicePixelRatio;
    if (rect.center.dy < 0 ||
        rect.center.dy > viewport.height ||
        rect.center.dx < 0 ||
        rect.center.dx > viewport.width) {
      return 'offscreen';
    }

    await tester.tapAt(rect.center);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    final snackbar = find.byType(SnackBar).evaluate().isNotEmpty;
    final dialog = find.byType(Dialog).evaluate().isNotEmpty;
    final after = targets(tester).length;
    final afterTexts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .join('|');
    final routeChanged = find.byType(screen.runtimeType).evaluate().isEmpty;

    if (snackbar ||
        dialog ||
        after != before ||
        afterTexts != beforeTexts ||
        routeChanged) {
      return null;
    }
    return 'nothing happened';
  }

  /// What a control is, in words: its type and the first text inside it, so a
  /// finding names the thing a person would press rather than an index.
  String labelOf(Element element) {
    String label = '';
    void visit(Element child) {
      final widget = child.widget;
      if (widget is Text && (widget.data ?? '').isNotEmpty && label.isEmpty) {
        label = widget.data!;
      }
      child.visitChildren(visit);
    }

    element.visitChildren(visit);
    return '${element.widget.runtimeType} "${label}"';
  }

  /// Controls that are deliberately inert, each with the reason. A control
  /// belongs here only when doing nothing is the correct behaviour, never
  /// because nobody has looked at it yet.
  const allowedInert = <String, Map<String, String>>{
    'home': <String, String>{
      'GestureDetector "" at 278-284':
          'the banner page dots: a six pixel strip, '
          'not a press target',
    },
    'explore': <String, String>{
      'TextButton "Try again" at 1058-1094':
          'the nearby list retries against a source that is still failing, so '
          'the same failure comes back',
    },
    'notifications': <String, String>{
      'IconButton "" at 4-52':
          'the back button, with no route under this screen '
          'in the harness',
      'InkWell "" at 8-48':
          'the same back button: its ink well is drawn inside '
          'the icon button and is the same press',
    },
    'settings': <String, String>{
      'InkWell "" at 8-48':
          'the back button, with no route under this screen '
          'in the harness',
    },
    'addresses': <String, String>{
      'IconButton "" at 4-52':
          'the back button, with no route under this '
          'screen in the harness',
      'InkWell "" at 8-48':
          'the same back button: its ink well sits inside the '
          'icon button and is the same press',
    },
    'help': <String, String>{
      'IconButton "" at 4-52':
          'the back button, with no route under this '
          'screen in the harness',
      'InkWell "" at 8-48':
          'the same back button, drawn inside the icon button',
    },
    'login': <String, String>{
      'IconButton "" at 530-578':
          'the password eye: it is proven directly in '
          'login_controls_test.dart, and this synthetic tap lands on the field '
          'around it rather than on the button',
      'GestureDetector "Remember me" at 597-619':
          'the remember row, proven directly in login_controls_test.dart',
    },
    'gallery': <String, String>{
      'InkWell "Add to cart" at 154-208':
          'a specimen: the gallery draws every '
          'component in every state and its buttons are there to be looked at, '
          'which is why the route is now debug only',
      'InkWell "Continue to checkout" at 220-274': 'a specimen',
      'InkWell "Place order" at 286-340': 'a specimen',
      'InkWell "Soft" at 418-472': 'a specimen',
      'InkWell "Ghost" at 418-472': 'a specimen',
      'GestureDetector "Cake" at 947-984': 'a specimen chip',
      'GestureDetector "Donuts" at 947-984': 'a specimen chip',
      'GestureDetector "Salad" at 947-984': 'a specimen chip',
      'GestureDetector "Latte" at 984-1021': 'a specimen chip',
    },
    'restaurant': <String, String>{
      'GestureDetector "" at 14-52':
          'the back button, with no route under this '
          'screen in the harness',
    },
    'filter': <String, String>{
      'GestureDetector "Relevance" at 127-164':
          'already the active sort, so '
          'the order correctly does not move',
      'GestureDetector "" at 8-52':
          'the back button, with no route under this '
          'screen in the harness',
    },
    'product': <String, String>{
      'GestureDetector "Medium" at 609-643': 'already the selected size',
      'GestureDetector "Large" at 643-677': 'already the selected size',
      'GestureDetector "" at 14-52':
          'the back button, with no route under '
          'this screen in the harness, so there is nothing to go back to',
    },
  };

  final screens = <String, Widget Function()>{
    'home': () => const HomeScreen(),
    'explore': () => const ExploreScreen(),
    'cart with a line': () => const CartScreen(),
    'product': () => ProductDetailsScreen(product: Catalog.products.first),
    // A list that is not already in price order, so a sort that works has to
    // move something: with two products that happen to be ordered, "nothing
    // happened" is the correct answer and the sweep would call it dead.
    'filter': () =>
        FilterScreen(title: 'Everything', products: Catalog.products),
    'restaurant': () =>
        RestaurantDetailsScreen(restaurant: Catalog.restaurants.first),
    'orders': () => const OrdersScreen(),
    'notifications': () => const NotificationsScreen(),
    'profile': () => const ProfileScreen(),
    'settings': () => const SettingsScreen(),
    'addresses': () => const AddressesScreen(),
    'help': () => const HelpSupportScreen(),
    'login': () => const LoginScreen(),
    'onboarding': () => const OnboardingScreen(),
    'gallery': () => const ComponentGalleryScreen(),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key}: every control does something', (tester) async {
      final cart = entry.key.startsWith('cart')
          ? (CartModel()..add(Catalog.products.first, quantity: 1))
          : null;
      await pumpScreen(tester, entry.value(), cart: cart);
      final total = targets(tester).length;

      final dead = <int, String>{};
      var dirty = false;
      for (int i = 0; i < total; i++) {
        final verdict = await tapAndObserve(
          tester,
          entry.value(),
          i,
          cart: entry.key.startsWith('cart')
              ? (CartModel()..add(Catalog.products.first, quantity: 1))
              : null,
          repump: dirty,
        );
        // A press that changed the screen leaves the next control sitting in a
        // different tree, so the screen is pumped fresh before the next one. A
        // press that did nothing leaves the tree as it was and the next control
        // is pressed in it.
        dirty = verdict == null;
        if (verdict != null && verdict != 'offscreen') {
          final t = targets(tester)[i];
          final r = tester.getRect(find.byElementPredicate((e) => e == t));
          dead[i] =
              '${labelOf(t)} at ${r.top.round()}-${r.bottom.round()} ($verdict)';
        }
      }

      // ignore: avoid_print
      print(
        'SWEEP ${entry.key}: $total controls, ${dead.length} inert -> $dead',
      );
      final allowed = allowedInert[entry.key] ?? const <String, String>{};
      // Matched on what the control is, not on where it sits: the offsets move
      // whenever a screen's spacing changes, and an allow-list keyed on pixels
      // turns every layout tweak into a failing test that has nothing to do
      // with the control.
      final allowedKinds = allowed.keys
          .map((key) => key.split(' at ').first)
          .toSet();
      final unexplained = <int, String>{};
      dead.forEach((index, what) {
        final key = what.split(' (').first;
        if (!allowedKinds.contains(key.split(' at ').first)) {
          unexplained[index] = what;
        }
      });
      expect(
        unexplained,
        isEmpty,
        reason:
            'controls on ${entry.key} that did nothing and are not on the '
            'deliberately-inert list: $unexplained',
      );
    });
  }
}

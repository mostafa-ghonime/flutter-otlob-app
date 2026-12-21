import 'dart:io';
// Golden baseline for every screen, recorded before the redesign starts.
//
// These images are the "before" half of the before/after the plan promises.
// They are recorded at one device pixel ratio on the Flutter version CI pins,
// so a diff is a design change and not a machine difference.
//
// What these images capture: layout, type, colour, spacing and every string,
// with Poppins loaded from the app's own assets.
//
// What they do not: photographs served over the network, and the Material icon
// font, which a test bundle does not carry, so icons record as empty boxes.
// That is enough for a frame baseline, and it is why the component gallery at
// the style gate is recorded from the running app instead of from here.
//
// Re-record after an intended change with:
//
//   flutter test test/golden --update-goldens

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/auth/signup_screen.dart';
import 'package:otlob_app/screens/cart/cart_screen.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/screens/filter/filter_screen.dart';
import 'package:otlob_app/screens/gallery/component_gallery_screen.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/screens/notifications/notifications_screen.dart';
import 'package:otlob_app/screens/onboarding/onboarding_screen.dart';
import 'package:otlob_app/screens/orders/order_tracking_screen.dart';
import 'package:otlob_app/screens/orders/orders_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/screens/profile/addresses_screen.dart';
import 'package:otlob_app/screens/profile/help_support_screen.dart';
import 'package:otlob_app/screens/profile/profile_screen.dart';
import 'package:otlob_app/screens/profile/settings_screen.dart';
import 'package:otlob_app/screens/restaurant/restaurant_details_screen.dart';
import 'package:otlob_app/screens/restaurants/restaurants_screen.dart';
import 'package:otlob_app/screens/shell/shell_scaffold.dart';
import 'package:otlob_app/screens/splash/splash_screen.dart';
import 'package:otlob_app/state/cart_model.dart';

import '../support/harness.dart';

/// One phone, one pixel ratio. 390x1300 so a long page is recorded whole
/// instead of being cut at the fold.
const Size _surface = Size(390, 1300);

/// Every recording happens at the same hour, so a greeting or a "3 days ago"
/// cannot make a golden fail just because the day moved on.
final DateTime _fixedNow = DateTime(2026, 12, 17, 9, 30);

/// The app ships Poppins, and a golden without it would record the test
/// font instead of the app's own type.
Future<void> _loadFonts() async {
  final poppins = FontLoader('Poppins')
    ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'));
  await poppins.load();

  // The icon font lives in the engine's bundle; if a host does not expose it
  // the goldens still record layout, so a miss is not a failure.
  try {
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  } on Exception {
    // Recorded without glyphs rather than not recorded at all.
  }
}

void main() {
  setUpAll(_loadFonts);

  Future<void> record(
    WidgetTester tester,
    Widget screen,
    String name, {
    CartModel? cart,
    Size surface = _surface,
    Future<void> Function(WidgetTester tester)? beforeCapture,
    bool settle = true,
  }) async {
    tester.view.physicalSize = surface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(wrapScreen(screen, cart: cart, now: _fixedNow));
    await tester.pump(const Duration(milliseconds: 600));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      // A shimmer never settles: it is an infinite loop by design, so the
      // gallery is captured after a fixed pump instead of a settle.
      await tester.pump(const Duration(milliseconds: 400));
    }
    // A photograph decodes off the frame clock, so a golden recorded without
    // waiting for it keeps empty cards and the difference shows up on the next
    // run as if the design had changed. Every treated photograph is precached
    // and the surface settled once more before the recording.
    await tester.runAsync(() async {
      final context = tester.element(find.byType(MaterialApp));
      final photographs = Directory('assets/imagery')
          .listSync(recursive: true)
          .whereType<File>()
          .map((File file) => file.path)
          .where(
            (String path) =>
                path.endsWith('.jpg') && path.contains('/treated/'),
          );
      for (final path in photographs) {
        await precacheImage(AssetImage(path), context);
      }
    });
    await tester.pump(const Duration(milliseconds: 120));
    await beforeCapture?.call(tester);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('gallery', (tester) async {
    // The ring only appears for a keyboard, which is the rule: a finger never
    // leaves one behind. So the recording presses Tab before it captures, the
    // way a person with a keyboard would.
    await record(
      tester,
      const ComponentGalleryScreen(),
      'gallery',
      surface: const Size(390, 2100),
      settle: false,
      beforeCapture: (tester) async {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      },
    );
  });

  testWidgets('splash', (tester) async {
    // A day, so the timer cannot navigate away while the frame is captured.
    await record(
      tester,
      const SplashScreen(holdFor: Duration(days: 1), mode: SplashMode.full),
      'splash',
      settle: false,
      beforeCapture: (tester) async {
        // The mark at rest, 2.1s into the four-second arrival, and short of
        // the finish so the screen does not try to open a route it has not got.
        await tester.pump(const Duration(milliseconds: 1500));
      },
    );
  });

  testWidgets('login', (tester) async {
    await record(tester, const LoginScreen(), 'login');
  });

  testWidgets('signup', (tester) async {
    await record(tester, const SignUpScreen(), 'signup');
  });

  testWidgets('onboarding', (tester) async {
    await record(tester, const OnboardingScreen(), 'onboarding');
  });

  testWidgets('home', (tester) async {
    await record(tester, const HomeScreen(), 'home');
  });

  testWidgets('explore', (tester) async {
    await record(tester, const ExploreScreen(), 'explore');
  });

  testWidgets('filter', (tester) async {
    await record(
      tester,
      FilterScreen(
        title: 'Burgers',
        products: Catalog.productsForCategory('donuts'),
      ),
      'filter',
    );
  });

  testWidgets('restaurants', (tester) async {
    await record(tester, const RestaurantsScreen(), 'restaurants');
  });

  testWidgets('restaurant details', (tester) async {
    await record(
      tester,
      RestaurantDetailsScreen(
        restaurant: Catalog.restaurantById('burger-house'),
      ),
      'restaurant-details',
    );
  });

  testWidgets('product details', (tester) async {
    await record(
      tester,
      ProductDetailsScreen(
        product: Catalog.productById('double-caramel-frappuccino'),
      ),
      'product-details',
    );
  });

  testWidgets('cart', (tester) async {
    await record(tester, const CartScreen(), 'cart', cart: designCart());
  });

  testWidgets('orders', (tester) async {
    await record(tester, const OrdersScreen(), 'orders');
  });

  testWidgets('order tracking', (tester) async {
    await record(
      tester,
      OrderTrackingScreen(order: Catalog.orders.first),
      'order-tracking',
    );
  });

  testWidgets('notifications', (tester) async {
    await record(tester, const NotificationsScreen(), 'notifications');
  });

  testWidgets('profile', (tester) async {
    await record(tester, const ProfileScreen(), 'profile');
  });

  testWidgets('settings', (tester) async {
    await record(tester, const SettingsScreen(), 'settings');
  });

  testWidgets('addresses', (tester) async {
    await record(tester, const AddressesScreen(), 'addresses');
  });

  testWidgets('help and support', (tester) async {
    await record(tester, const HelpSupportScreen(), 'help-support');
  });

  testWidgets('shell', (tester) async {
    await record(tester, const ShellScaffold(initialIndex: 0), 'shell');
  });
}

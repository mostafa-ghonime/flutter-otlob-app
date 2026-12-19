import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/screens/product/product_details_screen.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/auth_service.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/fake_auth.dart';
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

  Future<void> coldLoad(WidgetTester tester, String location) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        child: Builder(
          builder: (context) => MediaQuery(
            // The home screen carries the drifting category rail and the
            // auto-advancing banner. Both are designed to run for as long as
            // they are on screen, and both stand still when the platform asks
            // for reduced motion, so that is the state this routing test
            // loads: asking a moving screen to settle would test the motion,
            // which it is not about.
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: createRouter(initialLocation: location),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  testWidgets('a cold load of a product path draws that product', (
    tester,
  ) async {
    final product = Catalog.products.first;

    await coldLoad(tester, AppRoutes.productPath(product.id));

    expect(find.byType(ProductDetailsScreen), findsOneWidget);
    expect(
      find.text(product.name),
      findsOneWidget,
      reason: 'the path named this product and the screen has to draw it',
    );
  });

  testWidgets('a product path this build does not have says so', (
    tester,
  ) async {
    await coldLoad(tester, AppRoutes.productPath('not-a-product'));

    expect(find.text('That product is not on the menu.'), findsOneWidget);
    expect(find.byType(ProductDetailsScreen), findsNothing);
  });

  testWidgets('a cold load with no session goes to the login', (tester) async {
    // A session service that exists and says nobody is signed in. Setting the
    // service to null used to stand for this, which conflated two different
    // states: nobody signed in, and no session service at all.
    AppServices.auth = FakeAuth();
    addTearDown(() => AppServices.auth = null);

    await coldLoad(tester, AppRoutes.productPath(Catalog.products.first.id));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(ProductDetailsScreen), findsNothing);
  });

  testWidgets('a cold load with no session service at all stays usable', (
    tester,
  ) async {
    // Firebase never started: the app runs on the bundled menu and the banner
    // says so. The gate must not bounce this person between home and login.
    AppServices.auth = null;

    await coldLoad(tester, AppRoutes.home);

    expect(find.byType(LoginScreen), findsNothing);
  });
}

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/data/api/store_api.dart';
import 'package:otlob_app/screens/auth/signup_screen.dart';
import 'package:otlob_app/state/auth_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/primary_button.dart';

import '../support/fake_auth.dart';
import '../support/harness.dart';

/// A refusal always has words, and they are the shop's.
///
/// When the shop refused a registration the sentence went into a provider that
/// nothing read: the button stopped and the person was told nothing. Now the
/// shop's own words land under the fields, where a field's error sits, and the
/// password hint says whose rule it is.
void main() {
  /// A shop that answers the sign-up path, and refuses the registration with
  /// the sentence the live API sends for a password it will not take.
  StoreApi shop({required bool refuse}) {
    return StoreApi(
      client: MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/emailExisits')) {
          return http.Response('false', 200);
        }
        if (path.endsWith('/api/Account/Login')) {
          return http.Response('{"statusCode":401,"message":"Unauthorized"}', 401);
        }
        if (path.endsWith('/api/Account/Register')) {
          if (refuse) {
            return http.Response(
              jsonEncode(<String, Object?>{
                'statusCode': 400,
                'message':
                    'Passwords must have at least one non alphanumeric character.',
              }),
              400,
              headers: <String, String>{'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode(<String, Object?>{
              'displayName': 'mostafa ghonime',
              'email': 'mostafaghonime8@gmail.com',
              'token': 'fixture-token',
            }),
            200,
            headers: <String, String>{'content-type': 'application/json'},
          );
        }
        return http.Response('{"statusCode":404}', 404);
      }),
    );
  }

  Future<void> fill(WidgetTester tester, StoreApi api, {String password = 'Abc123!x'}) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith((ref) => CartModel()),
          authProvider.overrideWith((ref) => FakeAuth()),
          storeApiProvider.overrideWithValue(api),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          routerConfig: GoRouter(
            initialLocation: '/signup',
            routes: <RouteBase>[
              GoRoute(
                path: '/signup',
                builder: (_, _) => const SignUpScreen(),
              ),
              GoRoute(
                path: '/home',
                builder: (_, _) => const Scaffold(body: Text('the home screen')),
              ),
              GoRoute(
                path: '/login',
                builder: (_, _) => const Scaffold(body: Text('the login screen')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'mostafa ghonime');
    await tester.enterText(find.byType(TextField).at(1), 'mostafaghonime8@gmail.com');
    await tester.enterText(find.byType(TextField).at(2), '01145198145');
    await tester.enterText(find.byType(TextField).at(3), password);
    await tester.pumpAndSettle();
  }

  testWidgets('the shop refuses: its sentence is on the form', (tester) async {
    await fill(tester, shop(refuse: true));
    await tester.tap(find.widgetWithText(PrimaryButton, 'Sign up'));
    await tester.pumpAndSettle();

    expect(
      find.text('Passwords must have at least one non alphanumeric character.'),
      findsOneWidget,
      reason: "a refusal has to say why, in the shop's words",
    );
  });

  testWidgets('the shop accepts: the form goes through', (tester) async {
    await fill(tester, shop(refuse: false));
    await tester.tap(find.widgetWithText(PrimaryButton, 'Sign up'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Passwords must have'), findsNothing);
  });

  testWidgets('the hint says whose rule the password is', (tester) async {
    await fill(tester, shop(refuse: false), password: 'short');
    await tester.tap(find.widgetWithText(PrimaryButton, 'Sign up'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('The shop asks for 6 to 10 characters'),
      findsOneWidget,
    );
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/harness.dart';

void main() {
  Widget app() {
    return MaterialApp(
      theme: AppTheme.light,
      home: const LoginScreen(),
      routes: <String, WidgetBuilder>{
        AppRoutes.home: (BuildContext context) => const Scaffold(body: Text('home screen')),
        AppRoutes.signup: (BuildContext context) => const Scaffold(body: Text('signup screen')),
      },
    );
  }

  testWidgets('rejects a password that is too short', (WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app());

    await tester.enterText(find.byType(TextFormField).last, '123');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    expect(find.text('home screen'), findsNothing);
  });

  testWidgets('valid details open the home screen', (WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app());

    await tester.enterText(find.byType(TextFormField).first, 'reviewer@bite.app');
    await tester.enterText(find.byType(TextFormField).last, 'otlob12345');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('home screen'), findsOneWidget);
  });

  testWidgets('the password field can be revealed', (WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app());

    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
  });
}

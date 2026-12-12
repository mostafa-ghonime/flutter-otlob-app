import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/routes.dart';
import 'package:otlob_app/screens/onboarding/onboarding_screen.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/harness.dart';

void main() {
  Widget app() {
    return MaterialApp(
      theme: AppTheme.light,
      home: const OnboardingScreen(),
      routes: <String, WidgetBuilder>{
        AppRoutes.login: (BuildContext context) =>
            const Scaffold(body: Text('login screen')),
        AppRoutes.signup: (BuildContext context) =>
            const Scaffold(body: Text('signup screen')),
      },
    );
  }

  testWidgets('walks through the three pages and lands on login', (WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app());

    expect(find.text('Your favorite coffee,\ndelivered fast'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Browse brands &\ncategories you love'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Ready when\nyou are'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('login screen'), findsOneWidget);
  });

  testWidgets('skip jumps straight to login', (WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(app());

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('login screen'), findsOneWidget);
  });
}

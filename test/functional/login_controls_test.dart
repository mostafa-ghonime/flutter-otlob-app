import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:otlob_app/screens/auth/login_screen.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/theme/app_theme.dart';

import '../support/harness.dart';

/// The two controls inside the form that the sweep's synthetic tap does not
/// land on: showing the password, and Remember me.
void main() {
  Future<void> pump(WidgetTester tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [cartProvider.overrideWith((ref) => CartModel())],
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  List<bool> obscure(WidgetTester tester) => tester
      .widgetList<EditableText>(find.byType(EditableText))
      .map((field) => field.obscureText)
      .toList();

  testWidgets('the eye shows and hides the password', (tester) async {
    await pump(tester);
    expect(obscure(tester).last, isTrue, reason: 'hidden to start with');

    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pumpAndSettle();
    expect(obscure(tester).last, isFalse, reason: 'the eye reveals it');

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(obscure(tester).last, isTrue, reason: 'and hides it again');
  });

  testWidgets('Remember me toggles and shows or hides its tick', (
    tester,
  ) async {
    await pump(tester);
    // The frame draws the box already ticked, so the first press clears it.
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.tap(find.text('Remember me'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_rounded), findsNothing);

    await tester.tap(find.text('Remember me'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });
}

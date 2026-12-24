import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/components/start_new_cart_dialog.dart';
import 'package:otlob_app/theme/app_theme.dart';

/// The dialog at a large text scale on a narrow phone. This is the state the
/// action row wraps in: it is what a customer with large text sees, and it is
/// the one state a normal-size frame never shows.
Widget _app() => MaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (ctx) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showDialog<void>(
                context: ctx,
                // The same builder the app calls, so the golden cannot
                // drift from what a customer sees.
                builder: (c) => startNewCartDialog(
                  currentVendor: 'Burger House',
                  newBrand: "Luigi's Oven",
                  onStartNew: () {},
                  onKeep: () {},
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

/// The goldens are read by a person, so they are drawn in the app's own face
/// rather than the test font's blocks.
Future<void> _loadPoppins() async {
  for (final String weight in <String>['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final FontLoader loader = FontLoader('Poppins')
      ..addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
    await loader.load();
  }
}

void main() {
  setUpAll(_loadPoppins);
  // The state a customer with normal text sees: the pane fits, nothing scrolls.
  testWidgets('dialog at 100% text, the pane fits', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(SingleChildScrollView), findsWidgets);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/dialog-text-100.png'));
  });

  testWidgets('dialog at 200% text on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(640, 1400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
        child: child!,
      ),
      home: Builder(
        builder: (ctx) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showDialog<void>(
                context: ctx,
                // The same builder the app calls, so the golden cannot
                // drift from what a customer sees.
                builder: (c) => startNewCartDialog(
                  currentVendor: 'Burger House',
                  newBrand: "Luigi's Oven",
                  onStartNew: () {},
                  onKeep: () {},
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/dialog-text-200.png'));
  });
}

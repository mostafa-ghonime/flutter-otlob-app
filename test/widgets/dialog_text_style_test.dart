import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/design_system/components/glass.dart';
import 'package:otlob_app/theme/app_theme.dart';

/// A dialog on glass sits on a route with no Material of its own. Without one,
/// Text resolves against DefaultTextStyle.fallback - white, double-underlined
/// in yellow - and the dialog's words come out underlined. This holds the
/// ancestor in place.
void main() {
  testWidgets('dialog text carries no inherited decoration', (tester) async {
    late TextStyle titleStyle;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (ctx) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showDialog<void>(
                context: ctx,
                builder: (c) => GlassDialogCard(
                  title: 'Start a new cart?',
                  message: 'Your cart is from somewhere else.',
                  actions: <Widget>[TextButton(onPressed: () {}, child: const Text('Keep'))],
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

    final Finder title = find.text('Start a new cart?');
    expect(title, findsOneWidget);
    final Text widget = tester.widget<Text>(title);
    final TextStyle ambient = DefaultTextStyle.of(tester.element(title)).style;
    titleStyle = ambient.merge(widget.style);
    expect(ambient.decoration, isNot(TextDecoration.underline),
        reason: 'the dialog is inheriting DefaultTextStyle.fallback');
    expect(titleStyle.decoration, isNot(TextDecoration.underline),
        reason: 'the dialog title is underlined');
  });
}

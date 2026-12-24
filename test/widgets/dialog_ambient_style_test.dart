import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/theme/app_theme.dart';

void main() {
  testWidgets('ambient text style inside a dialog', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (ctx) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () {
                final TextStyle caller = DefaultTextStyle.of(ctx).style;
                debugPrint('CALLER decoration=${caller.decoration} '
                    'color=${caller.decorationColor} style=${caller.decorationStyle}');
                showDialog<void>(
                  context: ctx,
                  builder: (c) {
                    final TextStyle ambient = DefaultTextStyle.of(c).style;
                    debugPrint('DIALOG decoration=${ambient.decoration} '
                        'color=${ambient.decorationColor} style=${ambient.decorationStyle}');
                    return const SizedBox(width: 10, height: 10);
                  },
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  });
}

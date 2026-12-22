import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/theme/app_colors.dart';
import 'package:otlob_app/widgets/empty_state.dart';
import 'package:otlob_app/widgets/nav_marks.dart';

/// The empty state is used two ways: as a whole screen body, and as a row in a
/// list that is already scrolling. The second one hands it an unbounded height,
/// which is the case a centred, scrollable composition cannot survive - it
/// throws before it paints. These tests hold both.
void main() {
  Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('draws the stage, the words and the one action', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        EmptyState(
          eyebrow: 'Favourites',
          mark: NavMarkKind.heart,
          tint: AppColors.primaryTint,
          title: 'Nothing saved yet',
          message: 'Tap the heart on a restaurant or a dish.',
          actionLabel: 'Find something',
          onAction: () => taps++,
        ),
      ),
    );

    expect(find.byType(NavMark), findsOneWidget);
    expect(find.text('FAVOURITES'), findsOneWidget);
    expect(find.text('Nothing saved yet'), findsOneWidget);
    expect(find.text('Find something'), findsOneWidget);

    await tester.tap(find.text('Find something'));
    expect(taps, 1);
  });

  testWidgets('survives being a row in a list', (tester) async {
    await tester.pumpWidget(
      host(
        ListView(
          children: <Widget>[
            const Text('a row above'),
            EmptyState(
              eyebrow: 'Nearby',
              mark: NavMarkKind.search,
              tint: AppColors.tintBlue,
              title: 'No restaurants match',
              message: 'Try another filter.',
              actionLabel: 'Reset filters',
              onAction: () {},
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('No restaurants match'), findsOneWidget);
    expect(find.text('Reset filters'), findsOneWidget);
  });
}

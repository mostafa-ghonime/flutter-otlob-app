import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/screens/home/home_screen.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/product_card.dart';

void main() {
  test('catalog counts', () {
    // ignore: avoid_print, this test exists to print the catalogue counts
    print(
      'products=${Catalog.products.length} restaurants=${Catalog.restaurants.length} categories=${Catalog.categories.length}',
    );
  });
  testWidgets('home content', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: HomeScreen()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    // ignore: avoid_print, this test exists to print the card count
    print('cards=${find.byType(ProductCard).evaluate().length}');
  });
}

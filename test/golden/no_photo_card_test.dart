// The card a dish gets when the catalogue has no photograph of it.
//
// Recorded beside the photographed card of the same dish so the two can be
// judged as siblings: the same radius, the same shadows, the same price line
// and the same coral control. The wash is the brand's own coral running into
// paper, and the subject is the category's drawing, so nothing about the
// photograph-less card is a grey box standing in for a missing picture.
//
// Re-record after an intended change with:
//
//   flutter test test/golden/no_photo_card_test.dart --update-goldens

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/widgets/product_card.dart';

import '../support/harness.dart';

Future<void> _loadFonts() async {
  final poppins = FontLoader('Poppins')
    ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'));
  await poppins.load();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('a dish with no photograph is the same family', (tester) async {
    tester.view.physicalSize = const Size(390, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final Product photographed = Catalog.productById('iced-coffee');
    final Product unphotographed = Product(
      id: 'iced-coffee-no-photo',
      name: photographed.name,
      brand: photographed.brand,
      category: photographed.category,
      price: photographed.price,
      description: photographed.description,
      icon: photographed.icon,
      tint: photographed.tint,
    );

    await tester.pumpWidget(
      wrapScreen(
        Scaffold(
          backgroundColor: const Color(0xFFF7F4EF),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: ProductCard(
                    product: photographed,
                    onTap: () {},
                    onAdd: () async => false,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ProductCard(
                    product: unphotographed,
                    onTap: () {},
                    onAdd: () async => false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() async {
      final BuildContext context = tester.element(find.byType(MaterialApp));
      await precacheImage(AssetImage(photographed.imageAsset!), context);
    });
    await tester.pump(const Duration(milliseconds: 200));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/no-photo-card.png'),
    );
  });
}

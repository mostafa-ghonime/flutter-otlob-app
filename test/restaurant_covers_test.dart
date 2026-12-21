// A restaurant without its photograph is the defect this work exists to fix:
// the card falls back to the drawn placeholder and the page opens on a blank
// cover. So the catalog's covers are held to three things at once - set, on
// disk, and decodable - because each failure looks the same on screen.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:otlob_app/data/catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every restaurant carries a cover', () {
    for (final restaurant in Catalog.restaurants) {
      expect(
        restaurant.imageAsset,
        isNotNull,
        reason: '${restaurant.name} has no cover, so its card shows the '
            'placeholder and its page opens blank',
      );
    }
  });

  test('every cover is on disk and decodes', () async {
    for (final restaurant in Catalog.restaurants) {
      final path = restaurant.imageAsset!;
      expect(
        File(path).existsSync(),
        isTrue,
        reason: '$path is referenced by ${restaurant.name} but not in the tree',
      );
      final data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      expect(
        frame.image.width,
        greaterThanOrEqualTo(1200),
        reason: '$path is too small for a cover',
      );
      expect(
        frame.image.height,
        greaterThanOrEqualTo(900),
        reason: '$path is too small for a cover',
      );
      frame.image.dispose();
    }
  });

  test('no two restaurants share a cover', () {
    final seen = <String, String>{};
    for (final restaurant in Catalog.restaurants) {
      final path = restaurant.imageAsset!;
      expect(
        seen.containsKey(path),
        isFalse,
        reason: '${restaurant.name} and ${seen[path]} share $path',
      );
      seen[path] = restaurant.name;
    }
  });
}

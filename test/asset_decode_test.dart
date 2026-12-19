// Every bundled photograph must decode, and must be the size the design
// assumes. A file that is the wrong size is as broken as one that will not
// decode: it will look soft exactly where it is largest.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final files = <String>[
    ...Directory(
      'assets/imagery/products/treated',
    ).listSync().map((e) => e.path).where((p) => p.endsWith('.jpg')),
    ...Directory(
      'assets/imagery/restaurants/treated',
    ).listSync().map((e) => e.path).where((p) => p.endsWith('.jpg')),
  ]..sort();

  test('there is imagery to check', () {
    expect(files, isNotEmpty);
  });

  for (final p in files) {
    test('decodes $p', () async {
      final data = await rootBundle.load(p);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      final image = frame.image;
      expect(image.width, greaterThan(0));
      if (p.contains('/products/')) {
        expect(image.width, greaterThanOrEqualTo(1200));
        expect(image.height, greaterThanOrEqualTo(1200));
      } else {
        expect(image.width, greaterThanOrEqualTo(1600));
        expect(image.height, greaterThanOrEqualTo(1200));
      }
      image.dispose();
    });
  }
}

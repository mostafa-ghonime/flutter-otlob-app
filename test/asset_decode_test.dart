import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final String p in <String>[
    'assets/images/burger.jpg',
    'assets/images/pancakes.jpg',
    'assets/images/salad_bowl.jpg',
    'assets/images/iced_latte.jpg',
    'assets/images/pizza.jpg',
    'assets/images/frappuccino.jpg',
  ]) {
    test('decodes $p', () async {
      final ByteData data = await rootBundle.load(p);
      final ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final ui.FrameInfo f = await codec.getNextFrame();
      expect(f.image.width, greaterThan(0));
    });
  }
}

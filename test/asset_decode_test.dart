import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final String p in <String>[
    'assets/images/burger.png',
    'assets/images/pizza.png',
    'assets/images/frappuccino.png',
  ]) {
    test('decodes $p', () async {
      final ByteData data = await rootBundle.load(p);
      final ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final ui.FrameInfo f = await codec.getNextFrame();
      expect(f.image.width, greaterThan(0));
    });
  }
}

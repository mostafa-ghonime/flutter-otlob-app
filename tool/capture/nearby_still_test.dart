// The Explore screen with the real nearby list in it, and the same screen with
// the service switched off. Two frames, because the second one is what a bad
// connection actually shows and it is the one nobody looks at.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:otlob_app/design_system/design_system.dart';
import 'package:otlob_app/models/nearby_place.dart';
import 'package:otlob_app/screens/explore/explore_screen.dart';
import 'package:otlob_app/services/nearby_places_api.dart';
import 'package:otlob_app/state/nearby_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

class _Api implements NearbyPlacesApi {
  _Api(this.places, {this.failure});

  final List<NearbyPlace> places;
  final NearbyPlacesException? failure;

  @override
  Future<List<NearbyPlace>> search() async {
    if (failure case final NearbyPlacesException error) throw error;
    return places;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  setUpAll(() async {
    final poppins = FontLoader('Poppins')
      ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'));
    await poppins.load();
    // The app's own Arabic face, loaded from its asset exactly as the app loads
    // it, so the capture proves the shipped font and not a system one.
    final arabic = FontLoader('NotoSansArabic')
      ..addFont(rootBundle.load('assets/fonts/arabic/NotoSansArabic-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/arabic/NotoSansArabic-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/arabic/NotoSansArabic-SemiBold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/arabic/NotoSansArabic-Bold.ttf'));
    await arabic.load();
    final icons = File(
      '/tmp/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(
          Future<ByteData>.value(
            ByteData.sublistView(Uint8List.fromList(icons.readAsBytesSync())),
          ),
        );
      await loader.load();
    }
  });

  Future<void> shoot(
    WidgetTester tester,
    NearbyPlacesApi api,
    String out,
  ) async {
    tester.view.physicalSize = const Size(390, 1600) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [nearbyApiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: key,
            child: const ColoredBox(
              color: OtlobColors.paper,
              child: Scaffold(
                backgroundColor: Colors.transparent,
                body: ExploreScreen(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 900)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));
    // Scroll to the section: the nearby list is below the categories and brands.
    await tester.drag(find.byType(ExploreScreen), const Offset(0, -620));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File(out).writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('nearby live', (tester) async {
    final places = NominatimNearbyPlacesApi.decodePlaces(
      jsonDecode(File('test/fixtures/nearby_nominatim.json').readAsStringSync())
          as List<Object?>,
    );
    await shoot(tester, _Api(places), '/tmp/nearby-live.png');
  });

  testWidgets('nearby off', (tester) async {
    await shoot(
      tester,
      _Api(
        const <NearbyPlace>[],
        failure: const NearbyPlacesException(
          'timeout',
          'The place list took too long to answer.',
        ),
      ),
      '/tmp/nearby-off.png',
    );
  });
}

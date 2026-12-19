import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:otlob_app/models/nearby_place.dart';
import 'package:otlob_app/services/nearby_places_api.dart';
import 'package:otlob_app/state/nearby_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';
import 'package:otlob_app/widgets/nearby_places_section.dart';

class _Api implements NearbyPlacesApi {
  _Api(this.places, {this.failure});

  _Api.off()
    : places = const <NearbyPlace>[],
      failure = const NearbyPlacesException(
        'offline',
        'The place list could not be reached.',
      );

  final List<NearbyPlace> places;
  final NearbyPlacesException? failure;

  @override
  Future<List<NearbyPlace>> search() async {
    if (failure case final NearbyPlacesException error) throw error;
    return places;
  }
}

List<NearbyPlace> realPlaces() => NominatimNearbyPlacesApi.decodePlaces(
  jsonDecode(File('test/fixtures/nearby_nominatim.json').readAsStringSync())
      as List<Object?>,
);

Widget harness(NearbyPlacesApi api) {
  return ProviderScope(
    overrides: [nearbyApiProvider.overrideWithValue(api)],
    child: MaterialApp(
      theme: AppTheme.light,
      home: const Scaffold(
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: NearbyPlacesSection(),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('the live list names real places and credits the source', (
    tester,
  ) async {
    await tester.pumpWidget(harness(_Api(realPlaces())));
    await tester.pumpAndSettle();

    final places = realPlaces();
    expect(find.text(places.first.name), findsOneWidget);
    // The credit is on the screen, not only in the readme.
    expect(find.text(NominatimNearbyPlacesApi.attribution), findsOneWidget);
  });

  testWidgets(
    'with the service switched off the screen says so and offers a retry',
    (tester) async {
      await tester.pumpWidget(harness(_Api.off()));
      await tester.pumpAndSettle();

      expect(find.text('The place list could not be reached.'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      // A failed request must not take the rest of the screen with it.
      expect(find.text('Around you'.toUpperCase()), findsOneWidget);
    },
  );
}

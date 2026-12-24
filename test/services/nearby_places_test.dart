import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:otlob_app/models/nearby_place.dart';
import 'package:otlob_app/services/nearby_places_api.dart';
import 'package:otlob_app/services/nearby_places_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A response captured from Nominatim, kept verbatim so the parser is tested
/// against the service rather than against a shape invented here.
String fixture() =>
    File('test/fixtures/nearby_nominatim.json').readAsStringSync();

class _FakeApi implements NearbyPlacesApi {
  _FakeApi(this.places) : failure = null;

  _FakeApi.failing(NearbyPlacesException this.failure)
    : places = const <NearbyPlace>[];

  final List<NearbyPlace> places;
  NearbyPlacesException? failure;
  int calls = 0;

  @override
  Future<List<NearbyPlace>> search() async {
    calls++;
    if (failure case final NearbyPlacesException error) throw error;
    return places;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('decoding the service response', () {
    test('reads the real payload into places with an address line', () {
      final places = NominatimNearbyPlacesApi.decodePlaces(
        jsonDecode(fixture()) as List<Object?>,
      );

      expect(places, isNotEmpty);
      expect(places.first.name, isNotEmpty);
      expect(places.first.id, startsWith('node/'));
      // The fixture is real Cairo data, so at least one place names its street.
      expect(places.where((p) => p.street != null), isNotEmpty);
    });

    test(
      'drops an entry with no coordinates instead of showing a broken row',
      () {
        final places = NominatimNearbyPlacesApi.decodePlaces(<Object?>[
          <String, Object?>{'name': 'Nowhere', 'osm_id': 1},
          <String, Object?>{
            'name': 'Somewhere',
            'lat': '30.0',
            'lon': '31.2',
            'category': 'amenity',
            'type': 'restaurant',
          },
        ]);

        expect(places.map((p) => p.name), <String>['Somewhere']);
      },
    );

    test('drops an unnamed venue instead of naming it after its street', () {
      // OpenStreetMap holds restaurant nodes with no name; their display name
      // begins with the street. Falling back to it put "Saraya Al Azbekiyya
      // Street" in the list as somewhere to eat.
      final places = NominatimNearbyPlacesApi.decodePlaces(<Object?>[
        <String, Object?>{
          'lat': '30.05',
          'lon': '31.24',
          'osm_id': 11,
          'category': 'amenity',
          'type': 'restaurant',
          'display_name': 'Saraya Al Azbekiyya Street, Al Azbakeya, Cairo',
        },
        <String, Object?>{
          'name': 'Koshary Goha',
          'lat': '30.04',
          'lon': '31.24',
          'osm_id': 12,
          'category': 'amenity',
          'type': 'restaurant',
        },
      ]);

      expect(places.map((p) => p.name), <String>['Koshary Goha']);
    });

    test('drops a street the free-text search answers with', () {
      // A real Nominatim answer for "restaurant" inside the Cairo box included
      // "Montazah Al Gezira Street": a highway whose name matched the query.
      // A street in a list of places to eat is worse than a shorter list.
      final places = NominatimNearbyPlacesApi.decodePlaces(<Object?>[
        <String, Object?>{
          'name': 'Montazah Al Gezira Street',
          'lat': '30.06',
          'lon': '31.22',
          'osm_id': 9,
          'category': 'highway',
          'type': 'residential',
        },
        <String, Object?>{
          'name': 'Citadel View Restaurant',
          'lat': '30.03',
          'lon': '31.26',
          'osm_id': 10,
          'category': 'amenity',
          'type': 'restaurant',
        },
      ]);

      expect(places.map((p) => p.name), <String>['Citadel View Restaurant']);
    });

    test('keeps one row per door when the source maps a place twice', () {
      final places = NominatimNearbyPlacesApi.decodePlaces(<Object?>[
        <String, Object?>{
          'name': 'Atlantis',
          'lat': '30.0',
          'lon': '31.2',
          'osm_id': 1,
          'category': 'amenity',
          'type': 'restaurant',
          'address': <String, Object?>{'road': 'Nile Street'},
        },
        <String, Object?>{
          'name': 'Atlantis',
          'lat': '30.0',
          'lon': '31.2',
          'osm_id': 2,
          'category': 'amenity',
          'type': 'restaurant',
          'address': <String, Object?>{'road': 'Nile Street'},
        },
      ]);

      expect(places, hasLength(1));
    });
  });

  group('the client', () {
    test('asks for a bounded box, with the app identified', () async {
      late http.Request seen;
      final client = MockClient((request) async {
        seen = request;
        return http.Response.bytes(
          utf8.encode(fixture()),
          200,
          headers: <String, String>{
            'content-type': 'application/json; charset=utf-8',
          },
        );
      });

      await NominatimNearbyPlacesApi(client: client).search();

      expect(seen.url.host, 'nominatim.openstreetmap.org');
      expect(seen.url.queryParameters['bounded'], '1');
      expect(seen.url.queryParameters['format'], 'jsonv2');
      expect(seen.headers['User-Agent'], contains('otlob-app'));
    });

    test('a non-200 becomes a coded failure', () async {
      final client = MockClient((request) async => http.Response('busy', 503));

      await expectLater(
        NominatimNearbyPlacesApi(client: client).search(),
        throwsA(
          isA<NearbyPlacesException>().having((e) => e.code, 'code', 'status'),
        ),
      );
    });
  });

  group('the repository', () {
    test('a fresh cache answers without touching the service', () async {
      final api = _FakeApi(
        NominatimNearbyPlacesApi.decodePlaces(
          jsonDecode(fixture()) as List<Object?>,
        ),
      );
      final repository = NearbyPlacesRepository(api: api);
      final now = DateTime(2026, 12, 18, 10);

      final first = await repository.load(now: now);
      expect(first.isOk, isTrue);
      expect(api.calls, 1);

      final second = await repository.load(
        now: now.add(const Duration(minutes: 5)),
      );
      expect(api.calls, 1, reason: 'a fresh cache must not call the service');
      expect(second.valueOrNull?.fromCache, isTrue);
    });

    test(
      'the cache expires, and the service is asked once after it does',
      () async {
        final api = _FakeApi(
          NominatimNearbyPlacesApi.decodePlaces(
            jsonDecode(fixture()) as List<Object?>,
          ),
        );
        final repository = NearbyPlacesRepository(api: api);
        final now = DateTime(2026, 12, 18, 10);

        await repository.load(now: now);
        await repository.load(now: now.add(const Duration(hours: 13)));

        expect(api.calls, 2);
      },
    );

    test(
      'a failure with a cache serves the cache and says why it is old',
      () async {
        final api = _FakeApi(
          NominatimNearbyPlacesApi.decodePlaces(
            jsonDecode(fixture()) as List<Object?>,
          ),
        );
        final repository = NearbyPlacesRepository(api: api);
        final now = DateTime(2026, 12, 18, 10);
        await repository.load(now: now);

        api.failure = const NearbyPlacesException(
          'timeout',
          'The place list took too long to answer.',
        );
        final result = await repository.load(
          now: now.add(const Duration(hours: 13)),
        );

        expect(result.isOk, isTrue);
        final snapshot = result.valueOrNull!;
        expect(snapshot.fromCache, isTrue);
        expect(snapshot.places, isNotEmpty);
        expect(snapshot.staleBecause, contains('too long'));
      },
    );

    test('a failure with no cache is a failure, not an empty list', () async {
      final api = _FakeApi.failing(
        const NearbyPlacesException(
          'offline',
          'The place list could not be reached.',
        ),
      );

      final result = await NearbyPlacesRepository(
        api: api,
      ).load(now: DateTime(2026, 12, 18, 10));

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull?.code, 'offline');
      expect(api.calls, 1, reason: 'one attempt, never a retry loop');
    });
  });
}

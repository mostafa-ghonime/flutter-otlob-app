import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:otlob_app/models/nearby_place.dart';

/// The network half of the nearby list, behind an interface so a test can hand
/// the repository a client that fails on purpose.
abstract interface class NearbyPlacesApi {
  /// Restaurants around the box the app cares about, or throws.
  Future<List<NearbyPlace>> search();
}

/// Thrown by an [NearbyPlacesApi] when the request does not produce data.
///
/// It carries a code rather than only a sentence so the repository can tell a
/// timeout from a bad response, and the screen can say which happened.
class NearbyPlacesException implements Exception {
  const NearbyPlacesException(this.code, this.message, {this.cause});

  final String code;
  final String message;
  final Object? cause;

  @override
  String toString() => 'NearbyPlacesException($code: $message)';
}

/// OpenStreetMap's Nominatim, which needs no key and no account.
///
/// That is the whole reason it is the service in this build: a key in a public
/// repository cannot be taken back, and the owner's Firebase project is on a
/// plan where a leaked key is a bill rather than a warning. Nominatim asks only
/// for a User-Agent that identifies the app, a low request rate, and credit.
/// The app makes one request per cache period and shows the credit on screen.
class NominatimNearbyPlacesApi implements NearbyPlacesApi {
  NominatimNearbyPlacesApi({
    http.Client? client,
    this.timeout = const Duration(seconds: 8),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  /// Credit shown wherever the data appears.
  static const String attribution = '© OpenStreetMap contributors';
  static const String licenceUrl = 'https://www.openstreetmap.org/copyright';

  /// Central Cairo, wide enough to include Giza and Maadi.
  static const String _viewbox = '31.19,30.08,31.28,30.01';

  /// Identifies the app to the service, as its usage policy asks.
  static const String _userAgent = 'otlob-app/1.0 (demo build)';

  static const String _endpoint = 'https://nominatim.openstreetmap.org/search';

  @override
  Future<List<NearbyPlace>> search() async {
    final uri = Uri.parse(_endpoint).replace(
      queryParameters: <String, String>{
        'q': 'restaurant',
        'viewbox': _viewbox,
        'bounded': '1',
        'format': 'jsonv2',
        'addressdetails': '1',
        'limit': '24',
      },
    );

    final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: const <String, String>{
              'User-Agent': _userAgent,
              'Accept': 'application/json',
            },
          )
          .timeout(timeout);
    } on TimeoutException catch (error) {
      throw NearbyPlacesException(
        'timeout',
        'The place list took too long to answer.',
        cause: error,
      );
    } on Object catch (error) {
      throw NearbyPlacesException(
        'offline',
        'The place list could not be reached.',
        cause: error,
      );
    }

    if (response.statusCode != 200) {
      throw NearbyPlacesException(
        'status',
        'The place list answered ${response.statusCode}.',
      );
    }

    final Object? decoded;
    try {
      // Decoded from the bytes as UTF-8 on purpose: the names come back in
      // Arabic, and a response without a charset in its header would otherwise
      // be read as latin-1 and arrive as nonsense on the card.
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (error) {
      throw NearbyPlacesException(
        'parse',
        'The place list came back in a shape the app does not read.',
        cause: error,
      );
    }

    if (decoded is! List) {
      throw const NearbyPlacesException(
        'parse',
        'The place list came back in a shape the app does not read.',
      );
    }

    return decodePlaces(decoded);
  }

  /// Kept separate from the request so the mapping is testable without a
  /// socket, and so a cached body could be re-mapped later.
  static List<NearbyPlace> decodePlaces(List<Object?> raw) {
    final places = <NearbyPlace>[];
    final seen = <String>{};
    for (final entry in raw) {
      if (entry is! Map<String, Object?>) continue;
      final place = _fromNominatim(entry);
      if (place == null) continue;
      // The same restaurant appears twice when it is mapped twice; a list that
      // shows the same door twice reads as a bug to anyone looking at it.
      final key = '${place.name}|${place.street}';
      if (!seen.add(key)) continue;
      places.add(place);
    }
    return places;
  }

  /// The OpenStreetMap types that mean somewhere a person can eat.
  ///
  /// Nominatim answers a free-text search for "restaurant" with whatever it
  /// thinks is near the words, and that includes streets whose name happens to
  /// carry one of them: a real response put "Montazah Al Gezira Street" in a
  /// list of places to eat. The entry's own type is the only thing that settles
  /// it, so an entry that does not name a food place is dropped rather than
  /// shown with a street as its name.
  static const Set<String> _foodTypes = <String>{
    'restaurant',
    'fast_food',
    'cafe',
    'coffee_shop',
    'bakery',
    'bar',
    'pub',
    'food_court',
    'ice_cream',
    'canteen',
  };

  /// Whether the entry says it is somewhere that serves food.
  static bool _servesFood(Object? category, Object? type) {
    if (type is! String || !_foodTypes.contains(type)) {
      return false;
    }
    // A missing category is accepted when the type is unambiguous, because the
    // type is the part that names the place.
    return category == null ||
        category == 'amenity' ||
        category == 'shop' ||
        category == 'tourism';
  }

  static NearbyPlace? _fromNominatim(Map<String, Object?> json) {
    // jsonv2 calls it "category"; older shapes call it "class".
    if (!_servesFood(json['category'] ?? json['class'], json['type'])) {
      return null;
    }

    // Nominatim sends coordinates as strings ("30.0459"), not numbers, so a
    // parser that insists on num silently returns an empty list.
    double? coordinate(Object? value) => switch (value) {
      final num n => n.toDouble(),
      final String s => double.tryParse(s),
      _ => null,
    };

    final lat = coordinate(json['lat']);
    final lon = coordinate(json['lon']);
    if (lat == null || lon == null) return null;

    final address = json['address'];
    final parts = address is Map<String, Object?>
        ? address
        : const <String, Object?>{};

    String? text(Object? value) =>
        value is String && value.trim().isNotEmpty ? value.trim() : null;

    // Only a place that names itself. The fallback to the first part of
    // display_name is what put a street in the list: OpenStreetMap holds nodes
    // tagged as a restaurant with no name, whose display name starts with the
    // street they sit on, so "شارع سرايا الازبكيه" arrived as a place to eat.
    // A venue with no name is not one a customer can ask for.
    final name = text(json['name']);
    if (name == null) return null;

    final id =
        '${json['osm_type'] ?? 'node'}/${json['osm_id'] ?? json['place_id']}';

    return NearbyPlace(
      id: id,
      name: name,
      latitude: lat,
      longitude: lon,
      street: text(parts['road']),
      houseNumber: text(parts['house_number']),
      area:
          text(parts['suburb']) ??
          text(parts['city_district']) ??
          text(parts['neighbourhood']) ??
          text(parts['city']),
    );
  }
}

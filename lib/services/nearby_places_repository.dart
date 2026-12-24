import 'dart:convert';

import 'package:otlob_app/core/result.dart';
import 'package:otlob_app/models/nearby_place.dart';
import 'package:otlob_app/services/nearby_places_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the screen draws: the places, and whether they are live or remembered.
class NearbyPlacesSnapshot {
  const NearbyPlacesSnapshot({
    required this.places,
    required this.fetchedAt,
    required this.fromCache,
    this.staleBecause,
  });

  final List<NearbyPlace> places;
  final DateTime fetchedAt;

  /// True when these came out of storage rather than off the network.
  final bool fromCache;

  /// Set when the cache was served *because* a refresh failed, so the screen can
  /// say "saved earlier" instead of quietly presenting old data as current.
  final String? staleBecause;
}

/// Reads the nearby list, caches it, and never leaves the screen empty because
/// the network was in a bad mood.
///
/// The rules it enforces, in order:
/// * a fresh cache answers without touching the network at all, so the free
///   service is called once per [maxAge] rather than once per open;
/// * one attempt per load, no retry loop, because the service bans addresses
///   that hammer it and the person in front of the screen would rather see a
///   sentence than a spinner;
/// * when the network fails and a cache exists, the cache is served and marked
///   stale; when it fails and there is none, the failure is returned as a value
///   so the screen shows a state rather than an empty list.
class NearbyPlacesRepository {
  NearbyPlacesRepository({
    required NearbyPlacesApi api,
    Future<SharedPreferences> Function()? preferences,
  }) : _api = api,
       _preferences = preferences ?? SharedPreferences.getInstance;

  final NearbyPlacesApi _api;
  final Future<SharedPreferences> Function() _preferences;

  /// v2: the list is now filtered to places that serve food, so a v1 cache
  /// holds entries the app no longer shows and has to be ignored rather than
  /// served for its twelve hours.
  static const String _key = 'nearby.places.v2';
  static const Duration maxAge = Duration(hours: 12);

  Future<Result<NearbyPlacesSnapshot>> load({
    bool forceRefresh = false,
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final cached = await _read();

    if (!forceRefresh &&
        cached != null &&
        at.difference(cached.fetchedAt) < maxAge) {
      return Ok<NearbyPlacesSnapshot>(
        NearbyPlacesSnapshot(
          places: cached.places,
          fetchedAt: cached.fetchedAt,
          fromCache: true,
        ),
      );
    }

    try {
      final places = await _api.search();
      if (places.isEmpty) {
        return _fallback(
          cached,
          at,
          const Failure(
            'No restaurants came back for this area.',
            code: 'empty',
          ),
        );
      }
      await _write(places, at);
      return Ok<NearbyPlacesSnapshot>(
        NearbyPlacesSnapshot(places: places, fetchedAt: at, fromCache: false),
      );
    } on NearbyPlacesException catch (error) {
      return _fallback(cached, at, Failure(error.message, code: error.code));
    } on Object {
      return _fallback(
        cached,
        at,
        const Failure('The place list could not be read.', code: 'unknown'),
      );
    }
  }

  Result<NearbyPlacesSnapshot> _fallback(
    _Cached? cached,
    DateTime at,
    Failure failure,
  ) {
    if (cached == null || cached.places.isEmpty) {
      return FailureResult<NearbyPlacesSnapshot>(failure);
    }
    return Ok<NearbyPlacesSnapshot>(
      NearbyPlacesSnapshot(
        places: cached.places,
        fetchedAt: cached.fetchedAt,
        fromCache: true,
        staleBecause: failure.message,
      ),
    );
  }

  Future<_Cached?> _read() async {
    try {
      final prefs = await _preferences();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      final savedAt = decoded['at'];
      final list = decoded['places'];
      if (savedAt is! String || list is! List) return null;
      final when = DateTime.tryParse(savedAt);
      if (when == null) return null;
      final places = <NearbyPlace>[
        for (final Object? entry in list)
          if (entry is Map<String, Object?>)
            if (NearbyPlace.fromJson(entry) case final NearbyPlace place) place,
      ];
      return _Cached(places: places, fetchedAt: when);
    } on Object {
      // Storage that cannot be read is the same as storage that is empty.
      return null;
    }
  }

  Future<void> _write(List<NearbyPlace> places, DateTime at) async {
    try {
      final prefs = await _preferences();
      await prefs.setString(
        _key,
        jsonEncode(<String, Object?>{
          'at': at.toIso8601String(),
          'places': <Map<String, Object?>>[
            for (final NearbyPlace place in places) place.toJson(),
          ],
        }),
      );
    } on Object {
      // A cache that cannot be written costs the next open a request, and
      // nothing else.
    }
  }
}

class _Cached {
  const _Cached({required this.places, required this.fetchedAt});

  final List<NearbyPlace> places;
  final DateTime fetchedAt;
}

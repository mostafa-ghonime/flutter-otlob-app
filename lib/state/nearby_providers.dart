import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otlob_app/core/result.dart';
import 'package:otlob_app/services/nearby_places_api.dart';
import 'package:otlob_app/services/nearby_places_repository.dart';

/// The service the app talks to. A test overrides this with a client that
/// answers with a fixture, or one that fails, which is how the switched-off
/// screen is captured without touching the network.
final Provider<NearbyPlacesApi> nearbyApiProvider = Provider<NearbyPlacesApi>(
  (ref) => NominatimNearbyPlacesApi(),
);

final Provider<NearbyPlacesRepository> nearbyRepositoryProvider =
    Provider<NearbyPlacesRepository>(
      (ref) => NearbyPlacesRepository(api: ref.watch(nearbyApiProvider)),
    );

/// The nearby list as the screen sees it. Retry is `ref.invalidate`, which
/// forces a refresh through the repository's cache rules rather than a second
/// request loop.
final FutureProvider<Result<NearbyPlacesSnapshot>> nearbyPlacesProvider =
    FutureProvider<Result<NearbyPlacesSnapshot>>((ref) {
      return ref.watch(nearbyRepositoryProvider).load();
    });

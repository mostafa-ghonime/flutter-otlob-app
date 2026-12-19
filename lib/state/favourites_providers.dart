import 'package:flutter_riverpod/legacy.dart';

import 'package:otlob_app/state/favourites_model.dart';

/// The one list of saved restaurants and dishes, owned by the container.
///
/// Every heart in the app reads this provider, so a restaurant saved on the
/// card is already saved on its page, and the favourites screen shows the same
/// list without a second copy to keep in step. A test overrides it with the
/// list it wants to assert on.
final ChangeNotifierProvider<FavouritesModel> favouritesProvider =
    ChangeNotifierProvider<FavouritesModel>((ref) {
      return FavouritesModel();
    });

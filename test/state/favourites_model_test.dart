import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:otlob_app/state/favourites_model.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('a restaurant saved now is saved on the next launch', () async {
    final model = FavouritesModel();
    expect(model.isFavouriteRestaurant('burger-house'), isFalse);

    expect(model.toggleRestaurant('burger-house'), isTrue);
    expect(model.isFavouriteRestaurant('burger-house'), isTrue);

    // The write is fire-and-forget so the heart never waits on the disk; give
    // it the turn it needs before the next launch reads.
    await Future<void>.delayed(Duration.zero);

    final nextLaunch = FavouritesModel();
    await nextLaunch.load();
    expect(nextLaunch.isFavouriteRestaurant('burger-house'), isTrue);
  });

  test('a second tap takes it back off the list', () async {
    final model = FavouritesModel();
    model.toggleRestaurant('burger-house');
    expect(model.toggleRestaurant('burger-house'), isFalse);
    expect(model.isFavouriteRestaurant('burger-house'), isFalse);
    await Future<void>.delayed(Duration.zero);

    final nextLaunch = FavouritesModel();
    await nextLaunch.load();
    expect(nextLaunch.isFavouriteRestaurant('burger-house'), isFalse);
  });

  test('dishes and restaurants are separate lists', () async {
    final model = FavouritesModel();
    model.toggleProduct('vanilla-latte');
    expect(model.isFavouriteProduct('vanilla-latte'), isTrue);
    expect(model.isFavouriteRestaurant('vanilla-latte'), isFalse);
    await Future<void>.delayed(Duration.zero);

    final nextLaunch = FavouritesModel();
    await nextLaunch.load();
    expect(nextLaunch.isFavouriteProduct('vanilla-latte'), isTrue);
    expect(nextLaunch.restaurants, isEmpty);
  });

  test('every heart hears the change', () async {
    final model = FavouritesModel();
    var heard = 0;
    model.addListener(() => heard++);
    model.toggleRestaurant('burger-house');
    model.toggleProduct('vanilla-latte');
    expect(heard, 2);
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/opening_hours.dart';
import 'package:otlob_app/models/category_item.dart';
import 'package:otlob_app/models/option_group.dart';
import 'package:otlob_app/models/order.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/models/restaurant.dart';

/// The two dishes another restaurant's menu shares with the storefront.
const Product makiRolls = Product(
  id: 'maki-rolls',
  name: 'Maki Rolls',
  brand: 'Sakura House',
  category: 'sushi',
  price: 220,
  description: 'Four maki rolls, cut to order.',
  icon: Icons.set_meal_rounded,
  tint: 3,
  rating: 4.7,
  imageAsset: 'assets/imagery/products/treated/maki-rolls.jpg',
);

const Product gardenSaladBowl = Product(
  id: 'garden-salad-bowl',
  name: 'Garden Salad Bowl',
  brand: 'Green Roots',
  category: 'salad',
  price: 110,
  description: 'Leaves, cucumber, tomato and feta with a lemon dressing.',
  icon: Icons.eco_rounded,
  tint: 7,
  rating: 4.5,
  imageAsset: 'assets/imagery/products/treated/garden-salad.jpg',
);

/// Static catalog for the showcase build. There is no backend in scope, so
/// every list the app draws lives here.
abstract final class Catalog {
  /// The demo identity: the owner's own name, on a demo address, so the build
  /// reads as his work and never as a copied account.
  static const String userName = 'Mostafa Ghonime';
  static const String userEmail = 'mostafa.ghonime@bite.app';
  static const String userFirstName = 'Alex';
  static const String userAddress = '14 Tahrir Square, Cairo';

  static const List<CategoryItem> categories = <CategoryItem>[
    CategoryItem(
      id: 'frappuccino',
      name: 'Frappuccino',
      icon: Icons.icecream_rounded,
      tint: 6,
    ),
    CategoryItem(
      id: 'latte',
      name: 'Latte',
      icon: Icons.coffee_rounded,
      tint: 5,
    ),
    CategoryItem(
      id: 'mocha',
      name: 'Mocha',
      icon: Icons.coffee_maker_rounded,
      tint: 7,
    ),
    CategoryItem(
      id: 'macchiato',
      name: 'Macchiato',
      icon: Icons.local_drink_rounded,
      tint: 2,
    ),
    CategoryItem(
      id: 'matcha',
      name: 'Matcha',
      icon: Icons.emoji_food_beverage_rounded,
      tint: 4,
    ),
    CategoryItem(id: 'cake', name: 'Cake', icon: Icons.cake_rounded, tint: 1),
    CategoryItem(
      id: 'donuts',
      name: 'Donuts',
      icon: Icons.donut_large_rounded,
      tint: 0,
    ),
    CategoryItem(id: 'salad', name: 'Salad', icon: Icons.eco_rounded, tint: 3),
  ];

  static const List<Brand> brands = <Brand>[
    Brand(id: 'starbucks', name: 'Starbucks', initials: 'SB', tint: 4),
    Brand(id: 'costa', name: 'Costa', initials: 'CO', tint: 6),
    Brand(id: 'cilantro', name: 'Cilantro', initials: 'CI', tint: 3),
  ];

  static const OptionGroup spiceLevel = OptionGroup(
    id: 'spice',
    title: 'Choose your spice level',
    subtitle: 'Customized heat profile',
    badge: 'Pick 1',
    required: true,
    defaultOptionId: 'mild',
    options: <ProductOption>[
      ProductOption(id: 'mild', label: 'Mild (Standard)'),
      ProductOption(id: 'regular', label: 'Regular'),
      ProductOption(id: 'spicy', label: 'Spicy', extraPrice: 5),
      ProductOption(id: 'extra-spicy', label: 'Extra Spicy', extraPrice: 10),
    ],
  );

  static const OptionGroup sizeGroup = OptionGroup(
    id: 'size',
    // The frame draws this group as "Choose your side" over Single, Double and
    // Triple patty, which are sizes, not sides: template residue. Row 146.
    title: 'Choose your size',
    subtitle: 'Portion selection',
    badge: 'Required',
    required: true,
    defaultOptionId: 'double',
    options: <ProductOption>[
      ProductOption(id: 'single', label: 'Single Patty', extraPrice: -30),
      ProductOption(
        id: 'double',
        label: 'Double Patty (Original)',
        priceText: 'Included',
      ),
      ProductOption(id: 'triple', label: 'Triple Patty Beast', extraPrice: 55),
    ],
  );

  static const OptionGroup cupSize = OptionGroup(
    id: 'cup',
    title: 'Choose your size',
    required: true,
    defaultOptionId: 'medium',
    options: <ProductOption>[
      ProductOption(id: 'small', label: 'Small'),
      ProductOption(id: 'medium', label: 'Medium'),
      ProductOption(id: 'large', label: 'Large', extraPrice: 15),
    ],
  );

  static const List<Product> products = <Product>[
    Product(
      id: 'iced-coffee',
      name: 'Iced Coffee',
      brand: 'Starbucks',
      category: 'frappuccino',
      price: 240,
      description: 'Brewed coffee poured over ice, served cold.',
      icon: Icons.icecream_rounded,
      tint: 0,
      rating: 4.7,
      imageAsset: 'assets/imagery/products/treated/iced-coffee.jpg',

      optionGroups: <OptionGroup>[cupSize],
    ),
    Product(
      id: 'chocolate-chip-cookie',
      name: 'Chocolate Chip Cookie',
      brand: 'Cilantro',
      category: 'cake',
      price: 180,
      description: 'A soft-baked cookie with dark chocolate chips.',
      icon: Icons.cake_rounded,
      tint: 5,
      rating: 4.6,
      imageAsset: 'assets/imagery/products/treated/chocolate-chip-cookie.jpg',
    ),
    Product(
      id: 'vanilla-latte',
      name: 'Vanilla Latte',
      brand: 'Costa',
      category: 'latte',
      price: 120,
      description: 'Double espresso, steamed milk and a shot of vanilla syrup.',
      icon: Icons.coffee_rounded,
      tint: 1,
      rating: 4.8,

      optionGroups: <OptionGroup>[cupSize],
      imageAsset: 'assets/imagery/products/treated/vanilla-latte.jpg',
    ),
    Product(
      id: 'dark-chocolate-latte',
      name: 'Dark Chocolate Latte',
      brand: 'Costa',
      category: 'latte',
      price: 145,
      description:
          'Espresso and steamed milk with 70% dark chocolate stirred through.',
      icon: Icons.coffee_rounded,
      tint: 3,
      rating: 4.7,
      imageAsset: 'assets/imagery/products/treated/dark-chocolate-latte.jpg',
      optionGroups: <OptionGroup>[cupSize],
    ),
    Product(
      id: 'dark-chocolate-mocha',
      name: 'Dark Chocolate Mocha',
      brand: 'Costa',
      category: 'mocha',
      price: 145,
      description:
          'Espresso, dark chocolate sauce and steamed milk under a cocoa dusting.',
      icon: Icons.coffee_maker_rounded,
      tint: 2,
      rating: 4.9,
      imageAsset: 'assets/imagery/products/treated/dark-chocolate-mocha.jpg',
      optionGroups: <OptionGroup>[cupSize],
    ),
    Product(
      id: 'cappuccino',
      name: 'Cappuccino',
      brand: 'Costa',
      category: 'macchiato',
      price: 155,
      description: 'Espresso and steamed milk under a cap of foam.',
      icon: Icons.local_drink_rounded,
      tint: 4,
      rating: 4.6,
      imageAsset: 'assets/imagery/products/treated/cappuccino.jpg',

      optionGroups: <OptionGroup>[cupSize],
    ),
    Product(
      id: 'hot-caramel-macchiato',
      name: 'Hot Caramel Macchiato',
      // Costa, with the rest of the hot coffee line. It was branded "On The
      // Run", which is not one of the app's brands and not one of its
      // restaurants: a name a customer could read and never find again.
      brand: 'Costa',
      category: 'macchiato',
      price: 120,
      description: 'Espresso marked with a dash of foamed milk.',
      icon: Icons.local_drink_rounded,
      tint: 2,
      rating: 4.3,
      imageAsset: 'assets/imagery/products/treated/macchiato.jpg',
      optionGroups: <OptionGroup>[cupSize],
    ),
    Product(
      id: 'matcha-latte',
      name: 'Matcha Latte',
      brand: 'Starbucks',
      category: 'matcha',
      price: 130,
      description: 'Stone ground matcha whisked with steamed milk.',
      icon: Icons.emoji_food_beverage_rounded,
      tint: 4,
      rating: 4.6,
      imageAsset: 'assets/imagery/products/treated/matcha-latte.jpg',
      optionGroups: <OptionGroup>[cupSize],
    ),
    Product(
      id: 'glazed-donuts',
      name: 'Glazed Donuts',
      brand: 'Cilantro',
      category: 'donuts',
      price: 180,
      description:
          'Six soft ring donuts finished with a light sugar glaze. Baked fresh every morning and packed in a box to share.',
      icon: Icons.donut_large_rounded,
      tint: 6,
      rating: 4.6,
      imageAsset: 'assets/imagery/products/treated/glazed-donuts.jpg',
    ),
    gardenSaladBowl,
    Product(
      id: 'double-truffle-smash-burger',
      name: 'Double Truffle Smash Burger',
      brand: 'Burger House',
      category: 'burgers',
      price: 180,
      oldPrice: 210,
      rating: 4.9,
      reviewCount: 340,
      description:
          'Two fresh 100% grass-fed Angus beef patties smashed crispy, melted aged Swiss cheese, sautéed wild mushrooms, and house-made black truffle aioli on a toasted artisanal brioche bun.',
      icon: Icons.lunch_dining_rounded,
      tint: 0,
      imageAsset: 'assets/imagery/products/treated/double-truffle-burger.jpg',
      optionGroups: <OptionGroup>[spiceLevel, sizeGroup],
      tags: <String>['Best seller', 'Spicy'],
    ),
    makiRolls,
    Product(
      id: 'double-caramel-frappuccino',
      name: 'Double Caramel Frappuccino',
      brand: 'Starbucks',
      category: 'frappuccino',
      price: 200,
      description:
          'Two shots of caramel blended through coffee and ice, whipped cream and a caramel drizzle on top.',
      icon: Icons.icecream_rounded,
      tint: 0,
      rating: 4.8,
      imageAsset: 'assets/imagery/products/treated/caramel-frappuccino.jpg',
      optionGroups: <OptionGroup>[cupSize],
    ),
  ];

  /// What a store charges to deliver.
  ///
  /// The frame prints the same fee on the restaurant's cart bar and on its cart
  /// summary: 15 for Burger House. A brand with no restaurant page of its own
  /// charges the app's standard fee, so one cart is never quoted two numbers.
  static const num standardDeliveryFee = 25;

  static num deliveryFeeFor(String? brand) {
    if (brand == null) {
      return standardDeliveryFee;
    }
    final restaurant = restaurantNamed(brand);
    return restaurant?.deliveryFee ?? standardDeliveryFee;
  }

  /// The restaurant a brand belongs to, matched on a key that punctuation and
  /// case cannot break.
  ///
  /// The cart carries a brand, the fee belongs to a restaurant, and the two
  /// were matched on the raw string: one apostrophe in a brand ("Luigis Oven"
  /// against "Luigi's Oven") silently turned a free delivery into the standard
  /// 25 EGP fee on the cart while the card still said Free. Comparing a folded
  /// key means an edit to punctuation cannot move money.
  static Restaurant? restaurantNamed(String? brand) {
    if (brand == null) {
      return null;
    }
    final key = _brandKey(brand);
    for (final restaurant in restaurants) {
      if (_brandKey(restaurant.name) == key) {
        return restaurant;
      }
    }
    return null;
  }

  static String _brandKey(String value) =>
      value.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

  /// Every restaurant carries the photograph of its own kitchen. A card or a
  /// cover that falls back to the drawn placeholder is a restaurant whose
  /// picture was lost in a catalog edit, and the cover test fails on it.
  static const List<Restaurant> restaurants = <Restaurant>[
    Restaurant(
      id: 'burger-house',
      name: 'Burger House',
      rating: 4.8,
      reviews: 500,
      tags: <String>['American', 'Gourmet Burgers', 'Wings'],
      deliveryTime: '20–30 min',
      deliveryFee: 15,
      minimumOrder: 50,
      openingHours: OpeningHours(<int, TradingDay>{
        1: TradingDay(660, 1620),
        2: TradingDay(660, 1620),
        3: TradingDay(660, 1620),
        4: TradingDay(660, 1620),
        5: TradingDay(660, 1620),
        6: TradingDay(660, 1620),
        7: TradingDay(660, 1620),
      }),
      description:
          'Award-winning handcrafted smash burgers, artisan brioche buns, and signature truffle parmesan fries.',
      icon: Icons.lunch_dining_rounded,
      tint: 0,
      distanceKm: 1.8,
      imageAsset: 'assets/imagery/restaurants/treated/burger-house.jpg',
      promo: '20% OFF up to EGP 50',
    ),
    Restaurant(
      id: 'luigis-oven',
      name: "Luigi's Oven",
      rating: 4.9,
      reviews: 1200,
      tags: <String>['Italian', 'Pizza', 'Pasta', 'Artisanal'],
      deliveryTime: '25–35 min',
      deliveryFee: 0,
      minimumOrder: 80,
      openingHours: OpeningHours(<int, TradingDay>{
        1: TradingDay(720, 1440),
        2: TradingDay(720, 1440),
        3: TradingDay(720, 1440),
        4: TradingDay(720, 1440),
        5: TradingDay(720, 1440),
        6: TradingDay(720, 1440),
        7: TradingDay(720, 1440),
      }),
      description:
          'Wood fired pizza and fresh pasta, made the way Luigi does it in Naples.',
      icon: Icons.local_pizza_rounded,
      tint: 6,
      distanceKm: 2.4,
      imageAsset: 'assets/imagery/restaurants/treated/luigis-oven.jpg',
      promo: 'Buy 1 Get 1 Free',
    ),
    Restaurant(
      id: 'sakura-house',
      name: 'Sakura House',
      rating: 4.7,
      reviews: 640,
      tags: <String>['Japanese', 'Sushi'],
      deliveryTime: '30–40 min',
      deliveryFee: 0,
      minimumOrder: 120,
      openingHours: OpeningHours(<int, TradingDay>{
        2: TradingDay(720, 1410),
        3: TradingDay(720, 1410),
        4: TradingDay(720, 1410),
        5: TradingDay(720, 1410),
        6: TradingDay(720, 1410),
        7: TradingDay(720, 1410),
      }),
      description:
          'Sushi platters and hot bowls, cut to order by the counter chef.',
      icon: Icons.set_meal_rounded,
      tint: 3,
      distanceKm: 3.1,
      imageAsset: 'assets/imagery/restaurants/treated/sakura-house.jpg',
      promo: 'Free Delivery',
    ),
    Restaurant(
      id: 'green-roots',
      name: 'Green Roots',
      rating: 4.5,
      reviews: 420,
      tags: <String>['Healthy', 'Salads'],
      deliveryTime: '15–25 min',
      deliveryFee: 10,
      minimumOrder: 60,
      openingHours: OpeningHours(<int, TradingDay>{
        1: TradingDay(540, 1320),
        2: TradingDay(540, 1320),
        3: TradingDay(540, 1320),
        4: TradingDay(540, 1320),
        5: TradingDay(540, 1320),
        6: TradingDay(540, 1320),
        7: TradingDay(540, 1320),
      }),
      description:
          'Salad bowls, cold pressed juice and grain plates built to order.',
      icon: Icons.eco_rounded,
      tint: 4,
      distanceKm: 0.8,
      imageAsset: 'assets/imagery/restaurants/treated/green-roots.jpg',
    ),
    Restaurant(
      id: 'tbs-bakery',
      name: 'TBS Bakery',
      rating: 4.4,
      reviews: 310,
      tags: <String>['Bakery', 'Desserts'],
      deliveryTime: '35–45 min',
      deliveryFee: 25,
      minimumOrder: 40,
      openingHours: OpeningHours(<int, TradingDay>{
        1: TradingDay(360, 1140),
        2: TradingDay(360, 1140),
        3: TradingDay(360, 1140),
        4: TradingDay(360, 1140),
        5: TradingDay(360, 1140),
        6: TradingDay(360, 1140),
        7: TradingDay(360, 1140),
      }),
      description:
          'Donuts, cinnamon rolls and layer cakes baked through the night.',
      icon: Icons.donut_large_rounded,
      tint: 5,
      distanceKm: 4.6,
      imageAsset: 'assets/imagery/restaurants/treated/tbs-bakery.jpg',
      hasFastDelivery: false,
    ),
  ];

  static const List<Product> burgerHouseMenu = <Product>[
    Product(
      id: 'truffle-smash-burger',
      name: 'Truffle Smash Burger',
      brand: 'Burger House',
      category: 'burgers',
      price: 160,
      description: 'Double patty, cheddar, truffle mayo.',
      icon: Icons.lunch_dining_rounded,
      tint: 0,
      imageAsset: 'assets/imagery/products/treated/truffle-smash.jpg',
      optionGroups: <OptionGroup>[spiceLevel],
    ),
    Product(
      id: 'smoky-bacon-bbq-burger',
      name: 'Smoky Bacon BBQ Burger',
      brand: 'Burger House',
      category: 'burgers',
      price: 165,
      description: 'Smoked bacon, BBQ sauce, crispy onions.',
      icon: Icons.lunch_dining_rounded,
      tint: 6,
      imageAsset: 'assets/imagery/products/treated/smoky-bacon-bbq.jpg',
    ),
    Product(
      id: 'crispy-fries',
      name: 'Crispy Fries',
      brand: 'Burger House',
      category: 'sides',
      price: 75,
      description: 'Skin on fries, fried till golden and salted.',

      icon: Icons.fastfood_rounded,
      tint: 5,
      imageAsset: 'assets/imagery/products/treated/crispy-fries.jpg',
    ),
    Product(
      id: 'salted-caramel-milkshake',
      name: 'Salted Caramel Milkshake',
      brand: 'Burger House',
      category: 'drinks',
      price: 60,
      description: 'Thick vanilla shake with salted caramel.',
      icon: Icons.icecream_rounded,
      tint: 2,
      imageAsset:
          'assets/imagery/products/treated/salted-caramel-milkshake.jpg',
    ),
  ];

  /// Luigi's Oven's four dishes. The menu is per restaurant, so a restaurant
  /// page lists its own kitchen and never another one's.
  static const List<Product> luigisMenu = <Product>[
    Product(
      id: 'margherita-pizza',
      name: 'Margherita Pizza',
      brand: "Luigi's Oven",
      category: 'pizza',
      price: 140,
      description:
          'San Marzano tomato, fior di latte and basil on a wood fired base.',
      icon: Icons.local_pizza_rounded,
      tint: 6,
      rating: 4.9,
      imageAsset: 'assets/imagery/products/treated/margherita-pizza.jpg',
    ),
    Product(
      id: 'pepperoni-pizza',
      name: 'Pepperoni Pizza',
      brand: "Luigi's Oven",
      category: 'pizza',
      price: 165,
      description: 'Cup and char pepperoni over mozzarella on a thin base.',
      icon: Icons.local_pizza_rounded,
      tint: 2,
      rating: 4.8,
      imageAsset: 'assets/imagery/products/treated/pepperoni-pizza.jpg',
    ),
    Product(
      id: 'spaghetti-pomodoro',
      name: 'Spaghetti Pomodoro',
      brand: "Luigi's Oven",
      category: 'pasta',
      price: 130,
      description: 'Spaghetti tossed through slow cooked tomato and basil.',
      icon: Icons.ramen_dining_rounded,
      tint: 1,
      rating: 4.7,
      imageAsset: 'assets/imagery/products/treated/spaghetti-pomodoro.jpg',
    ),
    Product(
      id: 'tiramisu',
      name: 'Tiramisu',
      brand: "Luigi's Oven",
      category: 'desserts',
      price: 70,
      description: 'Espresso soaked sponge under mascarpone and cocoa.',
      icon: Icons.cake_rounded,
      tint: 5,
      rating: 4.9,
      imageAsset: 'assets/imagery/products/treated/tiramisu.jpg',
    ),
  ];

  /// TBS Bakery's three, priced as the counter prices them.
  static const List<Product> tbsMenu = <Product>[
    Product(
      id: 'tbs-chocolate-chip-cookie',
      name: 'Chocolate Chip Cookie',
      brand: 'TBS Bakery',
      category: 'desserts',
      price: 90,
      description: 'Soft baked with dark chocolate chips, warm from the tray.',
      icon: Icons.cookie_rounded,
      tint: 5,
      rating: 4.6,
      imageAsset: 'assets/imagery/products/treated/chocolate-chip-cookie.jpg',
    ),
    Product(
      id: 'tbs-glazed-donuts',
      name: 'Glazed Donuts',
      brand: 'TBS Bakery',
      category: 'desserts',
      price: 120,
      description: 'Six soft rings under a light sugar glaze, boxed to share.',
      icon: Icons.donut_large_rounded,
      tint: 6,
      rating: 4.6,
      imageAsset: 'assets/imagery/products/treated/glazed-donuts.jpg',
    ),
    Product(
      id: 'tbs-chocolate-cake',
      name: 'Chocolate Cake',
      brand: 'TBS Bakery',
      category: 'desserts',
      price: 150,
      description: 'A dark chocolate layer cake, cut by the slice.',
      icon: Icons.cake_rounded,
      tint: 3,
      rating: 4.7,
      imageAsset: 'assets/imagery/products/treated/chocolate-cake.jpg',
    ),
  ];

  /// The other two restaurants carry one dish each in this build, so a menu
  /// page is never a photograph with nothing under it.
  static const List<Product> sakuraMenu = <Product>[makiRolls];
  static const List<Product> greenRootsMenu = <Product>[gardenSaladBowl];

  /// Every restaurant's own menu, by restaurant id.
  static const Map<String, List<Product>> restaurantMenus =
      <String, List<Product>>{
        'burger-house': burgerHouseMenu,
        'luigis-oven': luigisMenu,
        'sakura-house': sakuraMenu,
        'green-roots': greenRootsMenu,
        'tbs-bakery': tbsMenu,
      };

  /// Every dish the app can sell: the home catalogue plus each restaurant's
  /// own menu, one entry per id.
  ///
  /// Search reads this. It read `products` alone, so "pizza" found nothing:
  /// the pizzas live on Luigi's menu, not in the home catalogue, and the app
  /// answered a search for its own food with "no products found".
  static List<Product> get everyDish {
    final byId = <String, Product>{};
    for (final product in products) {
      byId[product.id] = product;
    }
    for (final menu in restaurantMenus.values) {
      for (final product in menu) {
        byId.putIfAbsent(product.id, () => product);
      }
    }
    return byId.values.toList(growable: false);
  }

  /// The dishes [restaurantId] serves, in the order its page shows them.
  static List<Product> menuFor(String restaurantId) =>
      restaurantMenus[restaurantId] ?? const <Product>[];

  /// The five cuisines the home rail offers, in the order it draws them.
  ///
  /// Coffee is not one of them: no restaurant in this build serves it, so a
  /// Coffee chip would open an empty page. The brands row carries the coffee.
  static const List<CategoryItem> cuisines = <CategoryItem>[
    CategoryItem(
      id: 'burgers',
      name: 'Burgers',
      icon: Icons.lunch_dining_rounded,
      tint: 0,
    ),
    CategoryItem(
      id: 'pizza',
      name: 'Pizza',
      icon: Icons.local_pizza_rounded,
      tint: 6,
    ),
    CategoryItem(
      id: 'sushi',
      name: 'Sushi',
      icon: Icons.set_meal_rounded,
      tint: 3,
    ),
    CategoryItem(
      id: 'salads',
      name: 'Salads',
      icon: Icons.eco_rounded,
      tint: 7,
    ),
    CategoryItem(
      id: 'desserts',
      name: 'Desserts',
      icon: Icons.cake_rounded,
      tint: 1,
    ),
  ];

  /// Which restaurants serve a cuisine. One list, read by the chip and by the
  /// restaurants screen, so a chip can never open a kitchen that does not
  /// serve what its label says.
  static const Map<String, List<String>> _cuisineRestaurants =
      <String, List<String>>{
        'burgers': <String>['burger-house'],
        'pizza': <String>['luigis-oven'],
        'sushi': <String>['sakura-house'],
        'salads': <String>['green-roots'],
        'desserts': <String>['tbs-bakery'],
      };

  static List<Restaurant> restaurantsForCuisine(String cuisineId) {
    final ids = _cuisineRestaurants[cuisineId] ?? const <String>[];
    return restaurants
        .where((restaurant) => ids.contains(restaurant.id))
        .toList(growable: false);
  }

  static String cuisineName(String id) {
    for (final cuisine in cuisines) {
      if (cuisine.id == id) {
        return cuisine.name;
      }
    }
    return '';
  }

  static final List<Order> orders = <Order>[
    Order(
      number: '#10245',
      placedAt: DateTime(2026, 8, 15),
      status: OrderStatus.delivered,
      itemCount: 3,
      deliveryType: 'Express',
      vendor: 'Starbucks',
      total: 560,
      photos: <String>[
        'assets/imagery/products/treated/caramel-frappuccino.jpg',
        'assets/imagery/products/treated/chocolate-cake.jpg',
      ],
    ),
    Order(
      number: '#10189',
      placedAt: DateTime(2026, 8, 12),
      status: OrderStatus.processing,
      itemCount: 3,
      deliveryType: 'Standard',
      vendor: 'Cilantro',
      total: 415,
      photos: <String>[
        'assets/imagery/products/treated/iced-caramel-latte.jpg',
        'assets/imagery/products/treated/garden-salad.jpg',
      ],
    ),
  ];

  static List<Product> productsForCategory(String categoryId) {
    return products
        .where((product) => product.category == categoryId)
        .toList(growable: false);
  }

  static List<Product> productsForBrand(String brandName) {
    return products
        .where((product) => product.brand == brandName)
        .toList(growable: false);
  }

  static Product productById(String id) {
    return products.firstWhere((product) => product.id == id);
  }

  /// The product with [id], or null when a URL names one this build does not
  /// have. A route reads this, because a path can be typed by anybody.
  ///
  /// A restaurant's own menu holds dishes the front list does not, and those
  /// are the ones a person taps from that menu, so the search covers every
  /// list this build carries and not only [products].
  static Product? maybeProductById(String id) {
    final every = <Product>[
      ...products,
      for (final menu in restaurantMenus.values) ...menu,
    ];
    for (final product in every) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }

  static Restaurant? maybeRestaurantById(String id) {
    for (final restaurant in restaurants) {
      if (restaurant.id == id) {
        return restaurant;
      }
    }
    return null;
  }

  static Restaurant restaurantById(String id) {
    return restaurants.firstWhere((restaurant) => restaurant.id == id);
  }

  /// The category's printed name, or the brand when a product sits outside the
  /// eight categories the design draws.
  static String categoryName(String id) {
    for (final category in categories) {
      if (category.id == id) {
        return category.name;
      }
    }
    return '';
  }

  static CategoryItem categoryById(String id) {
    return categories.firstWhere((category) => category.id == id);
  }
}

import '../models/category_item.dart';
import '../models/order.dart';
import '../models/option_group.dart';
import '../models/product.dart';
import '../models/restaurant.dart';

/// Static catalog for the showcase build. There is no backend in scope, so
/// every list the app draws lives here.
abstract final class Catalog {
  static const String userName = 'Alex Morgan';
  static const String userEmail = 'demo@bite.app';
  static const String userFirstName = 'Alex';
  static const String userAddress = '14 Tahrir Square, Cairo';

  /// The curated spot count the design prints above the restaurant list.
  static const int curatedSpots = 124;

  static const List<CategoryItem> categories = <CategoryItem>[
    CategoryItem(id: 'frappuccino', name: 'Frappuccino', emoji: '🥤', tint: 0),
    CategoryItem(id: 'latte', name: 'Latte', emoji: '☕', tint: 1),
    CategoryItem(id: 'mocha', name: 'Mocha', emoji: '🍫', tint: 2),
    CategoryItem(id: 'macchiato', name: 'Macchiato', emoji: '☕', tint: 3),
    CategoryItem(id: 'matcha', name: 'Matcha', emoji: '🍵', tint: 4),
    CategoryItem(id: 'cake', name: 'Cake', emoji: '🍰', tint: 5),
    CategoryItem(id: 'donuts', name: 'Donuts', emoji: '🍩', tint: 6),
    CategoryItem(id: 'salad', name: 'Salad', emoji: '🥗', tint: 7),
  ];

  static const List<Brand> brands = <Brand>[
    Brand(id: 'starbucks', name: 'Starbucks', initials: 'SB', tint: 4),
    Brand(id: 'costa', name: 'Costa', initials: 'CO', tint: 6),
    Brand(id: 'cilantro', name: 'Cilantro', initials: 'CI', tint: 3),
    Brand(id: 'tbs', name: 'TBS', initials: 'TB', tint: 5),
  ];

  static const OptionGroup spiceLevel = OptionGroup(
    id: 'spice',
    title: 'Choose your spice level',
    required: true,
    defaultOptionId: 'mild',
    options: <ProductOption>[
      ProductOption(id: 'mild', label: 'Mild'),
      ProductOption(id: 'regular', label: 'Regular'),
      ProductOption(id: 'spicy', label: 'Spicy', extraPrice: 5),
      ProductOption(id: 'extra-spicy', label: 'Extra Spicy', extraPrice: 10),
    ],
  );

  static const OptionGroup sizeGroup = OptionGroup(
    id: 'size',
    title: 'Choose your size',
    required: true,
    defaultOptionId: 'double',
    options: <ProductOption>[
      ProductOption(id: 'single', label: 'Single Patty'),
      ProductOption(id: 'double', label: 'Double Patty', note: 'Original'),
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
      id: 'caramel-frappuccino',
      name: 'Caramel Frappuccino',
      brand: 'Starbucks',
      category: 'frappuccino',
      price: 240,
      description:
          'Blended coffee with caramel syrup, whipped cream and a caramel drizzle on top. Served ice cold.',
      emoji: '🥤',
      tint: 0,
      rating: 4.7,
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
      emoji: '🍩',
      tint: 6,
      rating: 4.6,
    ),
    Product(
      id: 'spanish-latte',
      name: 'Spanish Latte',
      brand: 'Cilantro',
      category: 'latte',
      price: 95,
      description: 'Double espresso, steamed milk and a spoon of condensed milk.',
      emoji: '☕',
      tint: 3,
      rating: 4.8,
      optionGroups: <OptionGroup>[cupSize],
    ),
    Product(
      id: 'double-truffle-burger',
      name: 'Double Truffle Smash Burger',
      brand: 'Burger House',
      category: 'burgers',
      price: 180,
      oldPrice: 240,
      rating: 4.8,
      description:
          'Two smashed beef patties, aged cheddar, truffle mayo and pickles in a toasted brioche bun. Served with a side of truffle fries.',
      emoji: '🍔',
      tint: 0,
      optionGroups: <OptionGroup>[spiceLevel, sizeGroup],
    ),
    Product(
      id: 'mocha-frappuccino',
      name: 'Mocha Frappuccino',
      brand: 'Starbucks',
      category: 'frappuccino',
      price: 250,
      description: 'Coffee, chocolate sauce and milk blended with ice.',
      emoji: '🧋',
      tint: 2,
      rating: 4.5,
      optionGroups: <OptionGroup>[cupSize],
    ),
    Product(
      id: 'flat-white',
      name: 'Flat White',
      brand: 'Costa',
      category: 'latte',
      price: 90,
      description: 'Ristretto shots topped with silky steamed milk.',
      emoji: '☕',
      tint: 1,
      rating: 4.4,
      optionGroups: <OptionGroup>[cupSize],
    ),
    Product(
      id: 'matcha-latte',
      name: 'Matcha Latte',
      brand: 'Starbucks',
      category: 'matcha',
      price: 130,
      description: 'Stone ground matcha whisked with steamed milk.',
      emoji: '🍵',
      tint: 4,
      rating: 4.6,
      optionGroups: <OptionGroup>[cupSize],
    ),
    Product(
      id: 'carrot-cake',
      name: 'Carrot Cake Slice',
      brand: 'Costa',
      category: 'cake',
      price: 110,
      description: 'Spiced carrot sponge with cream cheese frosting and walnuts.',
      emoji: '🍰',
      tint: 5,
      rating: 4.5,
    ),
    Product(
      id: 'on-the-run-macchiato',
      name: 'On The Run Macchiato',
      brand: 'On The Run',
      category: 'macchiato',
      price: 200,
      description: 'Espresso marked with a dash of foamed milk, in a travel cup.',
      emoji: '🥃',
      tint: 2,
      rating: 4.3,
      optionGroups: <OptionGroup>[cupSize],
    ),
  ];

  static const List<Restaurant> restaurants = <Restaurant>[
    Restaurant(
      id: 'burger-house',
      name: 'Burger House',
      rating: 4.8,
      reviews: 1240,
      tags: <String>['American', 'Burgers'],
      deliveryTime: '20–30 mins',
      deliveryFee: 15,
      minimumOrder: 50,
      hours: 'Open until 12:00 AM',
      description:
          'Smash burgers, hand cut fries and thick shakes. Everything is cooked to order on a flat top.',
      emoji: '🍔',
      tint: 0,
      distanceKm: 1.2,
      promo: '20% off up to EGP 50',
    ),
    Restaurant(
      id: 'luigis-oven',
      name: "Luigi's Oven",
      rating: 4.6,
      reviews: 860,
      tags: <String>['Italian', 'Pizza'],
      deliveryTime: '25–35 mins',
      deliveryFee: 20,
      minimumOrder: 80,
      hours: 'Open until 1:00 AM',
      description: 'Wood fired pizza and fresh pasta, made the way Luigi does it in Naples.',
      emoji: '🍕',
      tint: 6,
      distanceKm: 2.4,
      promo: 'Buy 1 Get 1 Free',
    ),
    Restaurant(
      id: 'sakura-house',
      name: 'Sakura House',
      rating: 4.7,
      reviews: 640,
      tags: <String>['Japanese', 'Sushi'],
      deliveryTime: '30–40 mins',
      deliveryFee: 0,
      minimumOrder: 120,
      hours: 'Open until 11:30 PM',
      description: 'Sushi platters and hot bowls, cut to order by the counter chef.',
      emoji: '🍣',
      tint: 3,
      distanceKm: 3.1,
      promo: 'Free Delivery',
    ),
    Restaurant(
      id: 'green-roots',
      name: 'Green Roots',
      rating: 4.5,
      reviews: 420,
      tags: <String>['Healthy', 'Salads'],
      deliveryTime: '15–25 mins',
      deliveryFee: 10,
      minimumOrder: 60,
      hours: 'Open until 10:00 PM',
      description: 'Salad bowls, cold pressed juice and grain plates built to order.',
      emoji: '🥗',
      tint: 4,
      distanceKm: 0.8,
    ),
    Restaurant(
      id: 'tbs-bakery',
      name: 'TBS Bakery',
      rating: 4.4,
      reviews: 310,
      tags: <String>['Bakery', 'Desserts'],
      deliveryTime: '35–45 mins',
      deliveryFee: 25,
      minimumOrder: 40,
      hours: 'Closed',
      description: 'Donuts, cinnamon rolls and layer cakes baked through the night.',
      emoji: '🍩',
      tint: 5,
      distanceKm: 4.6,
      isOpen: false,
      hasFastDelivery: false,
    ),
  ];

  static const List<Product> burgerHouseMenu = <Product>[
    Product(
      id: 'truffle-smash',
      name: 'Truffle Smash Burger',
      brand: 'Burger House',
      category: 'burgers',
      price: 180,
      description: 'Double patty, cheddar, truffle mayo.',
      emoji: '🍔',
      tint: 0,
      optionGroups: <OptionGroup>[spiceLevel],
    ),
    Product(
      id: 'smoky-bacon-bbq',
      name: 'Smoky Bacon BBQ Burger',
      brand: 'Burger House',
      category: 'burgers',
      price: 165,
      description: 'Smoked bacon, BBQ sauce, crispy onions.',
      emoji: '🍔',
      tint: 6,
    ),
    Product(
      id: 'truffle-fries',
      name: 'Truffle Parmesan Fries',
      brand: 'Burger House',
      category: 'sides',
      price: 90,
      description: 'Skin on fries, parmesan and truffle oil.',
      emoji: '🍟',
      tint: 5,
    ),
    Product(
      id: 'caramel-shake',
      name: 'Salted Caramel Milkshake',
      brand: 'Burger House',
      category: 'drinks',
      price: 75,
      description: 'Thick vanilla shake with salted caramel.',
      emoji: '🥤',
      tint: 2,
    ),
  ];

  static final List<Order> orders = <Order>[
    Order(
      number: '#10245',
      placedAt: DateTime(2026, 8, 15),
      status: OrderStatus.delivered,
      itemCount: 3,
      deliveryType: 'Express',
      total: 560,
      emojis: const <String>['🍔', '🍟'],
    ),
    Order(
      number: '#10189',
      placedAt: DateTime(2026, 8, 12),
      status: OrderStatus.processing,
      itemCount: 3,
      deliveryType: 'Standard',
      total: 415,
      emojis: const <String>['🥤'],
    ),
  ];

  static List<Product> productsForCategory(String categoryId) {
    return products
        .where((Product product) => product.category == categoryId)
        .toList(growable: false);
  }

  static List<Product> productsForBrand(String brandName) {
    return products
        .where((Product product) => product.brand == brandName)
        .toList(growable: false);
  }

  static Product productById(String id) {
    return products.firstWhere((Product product) => product.id == id);
  }

  static Restaurant restaurantById(String id) {
    return restaurants.firstWhere((Restaurant restaurant) => restaurant.id == id);
  }

  static CategoryItem categoryById(String id) {
    return categories.firstWhere((CategoryItem category) => category.id == id);
  }
}

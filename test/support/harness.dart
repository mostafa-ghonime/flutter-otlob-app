import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:otlob_app/core/clock.dart';
import 'package:otlob_app/data/api/catalog_api.dart';
import 'package:otlob_app/data/api/store_api.dart';
import 'package:otlob_app/data/catalog.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/models/catalog_api_models.dart';
import 'package:otlob_app/models/product.dart';
import 'package:otlob_app/router/app_router.dart';
import 'package:otlob_app/state/cart_model.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/catalog_providers.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:otlob_app/theme/app_theme.dart';

/// Gives the test a tall phone sized surface so long pages build fully.
void useTallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 3900);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// A cart holding two lines from one store. A real account starts empty, so a
/// test that needs a filled cart asks for one explicitly.
///
/// Both lines are Starbucks on purpose: a cart belongs to one store now, so a
/// fixture that mixed two brands would only half fill a cart and every total
/// below it would be measuring the wrong thing.
CartModel designCart() {
  return CartModel()
    ..add(Catalog.productById('double-caramel-frappuccino'), quantity: 2)
    ..add(Catalog.productById('iced-coffee'), quantity: 2);
}

/// The shop's answers, as data.
///
/// The screens read the shop, so a test hands them the same shapes the shop
/// hands the app: a screen exercised on data, never on an error. These are
/// values rather than overrides so a test that builds its own ProviderScope
/// can use them without naming Riverpod's override type.
List<ApiBrand> fixtureBrands() => <ApiBrand>[
  for (final brand in Catalog.brands)
    ApiBrand(
      id: int.tryParse(brand.id) ?? Catalog.brands.indexOf(brand) + 1,
      name: brand.name,
    ),
];

List<ApiCategory> fixtureCategories() => <ApiCategory>[
  for (final category in Catalog.categories)
    ApiCategory(
      id: int.tryParse(category.id) ?? Catalog.categories.indexOf(category) + 1,
      name: category.name,
    ),
];

Map<int, int> fixtureBrandCounts() => <int, int>{
  for (var i = 0; i < Catalog.brands.length; i++)
    i + 1: Catalog.productsForBrand(Catalog.brands[i].name).length,
};

Map<String, int> fixtureCategoryCounts() => <String, int>{
  for (var i = 0; i < Catalog.categories.length; i++)
    '${i + 1}': Catalog.productsForCategory(Catalog.categories[i].id).length,
};

/// Wraps a screen in the theme and the cart scope it expects.
Widget wrapScreen(Widget screen, {CartModel? cart, DateTime? now}) {
  return ProviderScope(
    overrides: [
      cartProvider.overrideWith((ref) => cart ?? CartModel()),
      catalogApiProvider.overrideWithValue(fixtureCatalogApi()),
      allProductsProvider.overrideWith((ref) async => Catalog.products),
      brandsProvider.overrideWith((ref) async => fixtureBrands()),
      categoriesProvider.overrideWith((ref) async => fixtureCategories()),
      brandCountsProvider.overrideWith((ref) async => fixtureBrandCounts()),
      categoryCountsProvider.overrideWith((ref) async => fixtureCategoryCounts()),
      onboardingShelfProvider.overrideWith((ref) async => (
        brands: <({String name, String? photo})>[
          for (final brand in fixtureBrands().take(3))
            (name: brand.name, photo: null),
        ],
        categories: <({String name, String? photo})>[
          for (final category in fixtureCategories().take(3))
            (name: category.name, photo: null),
        ],
      )),
      if (now != null) clockProvider.overrideWithValue(() => now),
    ],
    // The categories rail drifts for as long as it is on screen, so a screen
    // with the rail on it never settles on its own. A test asks for the same
    // thing the platform's reduced-motion setting asks for, and the drift gets
    // its own test where the setting is off and the clock is driven by hand.
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: MaterialApp.router(
      theme: AppTheme.light,
      // The app disables it; the harness has to as well, or every golden and
      // every screenshot carries a red diagonal nobody can tell from design.
      debugShowCheckedModeBanner: false,
      // The screens navigate through the router now, so a pumped screen needs
      // one above it. The real table is mounted too, so a tap that leaves the
      // screen lands on the screen it would land on in the app.
      routerConfig: GoRouter(
        initialLocation: '/screen',
        routes: <RouteBase>[
          GoRoute(
            path: '/screen',
            // Tab bodies live inside the shell's Scaffold in the app; the tests
            // provide one so a body can be pumped on its own.
            builder: (context, state) =>
                Scaffold(backgroundColor: Colors.transparent, body: screen),
          ),
          ...buildRoutes(),
        ],
      ),
        ),
      ),
    ),
  );
}

/// Pumps a screen and lets the fake loading timers finish.
Future<CartModel> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  CartModel? cart,
  DateTime? now,
}) async {
  useTallPhone(tester);
  final model = cart ?? CartModel();
  await tester.pumpWidget(wrapScreen(screen, cart: model, now: now));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
  return model;
}

/// A catalogue that answers from the bundled data instead of the network.
///
/// The screens read the shop, and a widget test has no network: an unhandled
/// request comes back as a 400 and the screen shows its error state, which
/// would make every test that presses a control a test of the error state.
/// This answers the shop's own shapes - brands, categories, a paged product
/// list with the search, the sort and the two filters, and one product by id -
/// from the catalogue the repository already ships.
CatalogApi fixtureCatalogApi() {
  final products = <Map<String, Object?>>[
    for (final (int index, Product product) in Catalog.products.indexed)
      <String, Object?>{
        'id': index + 1,
        'name': product.name,
        'description': product.description,
        'price': product.price,
        'brand': product.brand,
        'category': product.category,
        'pictureUrl': null,
      },
  ];
  final brands = <Map<String, Object?>>[
    for (final brand in fixtureBrands()) <String, Object?>{'id': brand.id, 'name': brand.name},
  ];
  final categories = <Map<String, Object?>>[
    for (final category in fixtureCategories())
      <String, Object?>{'id': category.id, 'name': category.name},
  ];
  return CatalogApi(
    client: MockClient((request) async {
      final uri = request.url;
      if (uri.path.endsWith('/brands')) return _json(brands);
      if (uri.path.endsWith('/categories')) return _json(categories);
      final one = RegExp(r'/api/Products/(\d+)$').firstMatch(uri.path);
      if (one != null) {
        final id = int.parse(one.group(1)!);
        final found = products.where((p) => p['id'] == id).toList();
        if (found.isEmpty) {
          return http.Response('{"statusCode":404}', 404);
        }
        return _json(found.first);
      }
      var page = products;
      final search = uri.queryParameters['Search'];
      if (search != null && search.trim().isNotEmpty) {
        final needle = search.trim().toLowerCase();
        page = page
            .where((p) => '${p['name']}'.toLowerCase().contains(needle))
            .toList(growable: false);
      }
      final brandId = int.tryParse(uri.queryParameters['brandId'] ?? '');
      if (brandId != null) {
        final name = fixtureBrands().firstWhere((b) => b.id == brandId).name;
        page = page.where((p) => p['brand'] == name).toList(growable: false);
      }
      final categoryId = int.tryParse(uri.queryParameters['categoryId'] ?? '');
      if (categoryId != null) {
        final name = fixtureCategories().firstWhere((c) => c.id == categoryId).name;
        page = page
            .where((p) => '${p['category']}'.toLowerCase() == name.toLowerCase())
            .toList(growable: false);
      }
      final sort = uri.queryParameters['sort'];
      if (sort == 'PriceAsc') {
        page = [...page]..sort((a, b) => (a['price']! as num).compareTo(b['price']! as num));
      } else if (sort == 'PriceDesc') {
        page = [...page]..sort((a, b) => (b['price']! as num).compareTo(a['price']! as num));
      }
      final size = int.tryParse(uri.queryParameters['PageSize'] ?? '') ?? 20;
      final index = int.tryParse(uri.queryParameters['PageIndex'] ?? '') ?? 1;
      final start = ((index - 1) * size).clamp(0, page.length);
      final slice = start >= page.length
          ? <Map<String, Object?>>[]
          : page.sublist(start, (start + size).clamp(0, page.length));
      return _json(<String, Object?>{
        'page_Index': index,
        'page_Size': size,
        'count': page.length,
        'data': slice,
      });
    }),
  );
}

http.Response _json(Object body) => http.Response(
  jsonEncode(body),
  200,
  headers: <String, String>{'content-type': 'application/json; charset=utf-8'},
);

/// A shop that answers from memory, for tests that need the store's side.
///
/// The same shapes the live host sends: a basket that answers with its lines,
/// delivery methods, an order that carries the id the shop gave it, and the
/// two refusals the app has to survive - a basket it will not change and an
/// order it will not take. [refuseOrders] and [refuseBasket] make those
/// happen; nothing here reaches the network.
StoreApi fixtureStoreApi({
  List<Map<String, Object?>>? basketLines,
  List<Map<String, Object?>>? methods,
  List<Map<String, Object?>>? orders,
  bool refuseOrders = false,
  bool refuseBasket = false,
  int nextOrderId = 200,
}) {
  final lines = <Map<String, Object?>>[...?basketLines];
  final methodList = methods ??
      <Map<String, Object?>>[
        <String, Object?>{'shortName': 'UPS1', 'description': 'Fastest delivery time', 'cost': 10.0, 'deliveryTime': '1-2 Days', 'id': 1},
        <String, Object?>{'shortName': 'UPS2', 'description': 'The cheap one', 'cost': 5.0, 'deliveryTime': '3-5 Days', 'id': 2},
      ];
  final placed = <Map<String, Object?>>[...?orders];
  return StoreApi(
    client: MockClient((request) async {
      final path = request.url.path;
      final method = request.method;
      if (path.endsWith('/api/Account/Login')) {
        return _json(<String, Object?>{
          'displayName': 'Test Account',
          'email': 'qa@example.com',
          'token': 'fixture-token',
        });
      }
      if (path.endsWith('/api/Account')) {
        return _json(<String, Object?>{'displayName': 'Test Account', 'email': 'qa@example.com', 'token': 'fixture-token'});
      }
      if (path.endsWith('/api/Account/Address')) {
        return _json(<String, Object?>{
          'firstName': 'Mostafa',
          'lastName': 'Ghonime',
          'street': '1 Test Street',
          'city': 'Giza',
          'country': 'Egypt',
        });
      }
      if (path.endsWith('/api/Basket')) {
        if (refuseBasket && method != 'GET') {
          return http.Response('{"statusCode":400,"message":"Bad Request"}', 400);
        }
        if (method == 'POST') {
          final body = jsonDecode(request.body) as Map<String, Object?>;
          final id = body['productId']! as int;
          final quantity = body['quantity']! as int;
          // The shop's basket charges the price the catalogue carries for that
          // dish. A fixture with its own number would let the menu and the
          // basket disagree in a test and agree in production.
          final index = id - 1;
          final product = index >= 0 && index < Catalog.products.length
              ? Catalog.products[index]
              : null;
          lines.removeWhere((line) => line['id'] == id);
          lines.add(<String, Object?>{
            'id': id,
            'productName': product?.name ?? 'Dish $id',
            'price': product?.price ?? 0.0,
            'category': product?.category ?? 'Cake',
            'brand': product?.brand ?? 'Starbucks',
            'quantity': quantity,
          });
        } else if (method == 'DELETE') {
          lines.clear();
        }
        if (lines.isEmpty && method == 'GET') {
          return http.Response('{"statusCode":500,"message":"Internal Server Error"}', 500);
        }
        return _json(<String, Object?>{
          'id': 'fixture-basket',
          'items': lines,
        });
      }
      if (path.endsWith('/api/Orders/DeliverMethods')) return _json(methodList);
      if (path.endsWith('/api/Orders') && method == 'POST') {
        if (refuseOrders) {
          return http.Response('{"statusCode":400,"message":"Bad Request"}', 400);
        }
        final body = jsonDecode(request.body) as Map<String, Object?>;
        final address = body['shippingAddress'];
        // The shop charges the lines plus the delivery method it was asked for.
        // A fixture with a fixed total would let a receipt add up wrong in a
        // test and right in production.
        final subTotal = lines.fold<double>(
          0,
          (sum, line) => sum + (line['price']! as num) * (line['quantity']! as int),
        );
        final methodId = body['deliverMethodID'];
        final cost = methodList
            .where((m) => m['id'] == methodId)
            .map((m) => (m['cost']! as num).toDouble())
            .firstOrNull;
        final order = <String, Object?>{
          'id': nextOrderId,
          'buyerEmail': 'qa@example.com',
          'status': 'Pending',
          'subTotal': subTotal,
          'deliveryCost': cost,
          'total': subTotal + (cost ?? 0),
          'shippingAddress': address,
          'items': <Map<String, Object?>>[
            for (final line in lines)
              <String, Object?>{
                'productId': line['id'],
                'productName': line['productName'],
                'price': line['price'],
                'quantity': line['quantity'],
              },
          ],
        };
        placed.add(order);
        lines.clear();
        return _json(order);
      }
      if (path.endsWith('/api/Orders')) return _json(placed);
      final one = RegExp(r'/api/Orders/(\d+)$').firstMatch(path);
      if (one != null) {
        final id = int.parse(one.group(1)!);
        final found = placed.where((o) => o['id'] == id).toList();
        if (found.isEmpty) return http.Response('{"statusCode":404}', 404);
        return _json(found.first);
      }
      return http.Response('{"statusCode":404}', 404);
    }),
  );
}

/// A shop session already signed in, for tests of the screens behind it.
class StubShopSession extends ApiSession {
  StubShopSession();

  @override
  AccountUser? build() => const AccountUser(
    displayName: 'Mostafa Ghonime',
    email: 'qa@example.com',
    token: 'fixture-token',
  );
}

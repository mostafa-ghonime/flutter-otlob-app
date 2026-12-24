import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/store_api.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/models/basket_models.dart';

/// A stub that records what the client sent and answers what a test needs.
class Recorder {
  Recorder(this.respond);
  final http.Response Function(http.Request request) respond;
  final List<http.Request> seen = <http.Request>[];

  late final StoreApi api = StoreApi(
    baseUrl: 'https://shop.test',
    client: MockClient((request) async {
      seen.add(request);
      return respond(request);
    }),
  );
}

http.Response json(Object? body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: <String, String>{'content-type': 'application/json'},
);

void main() {
  test('login keeps the token and sends the pair as JSON', () async {
    final rec = Recorder((_) => json(<String, Object?>{
      'displayName': 'Mostafa Ghonime',
      'email': 'qa@example.com',
      'token': 'abc',
    }));
    final user = await rec.api.login(email: 'qa@example.com', password: 'pw');
    expect(user.displayName, 'Mostafa Ghonime');
    expect(rec.api.isSignedIn, isTrue);
    expect(rec.seen.single.url.path, '/api/Account/Login');
    final sent = jsonDecode(rec.seen.single.body) as Map<String, Object?>;
    expect(sent['email'], 'qa@example.com');
  });

  test('a refused sign-in says so rather than blaming the session', () async {
    final rec = Recorder((_) => json(<String, Object?>{'statusCode': 401, 'message': 'bad'}, 401));
    await expectLater(
      rec.api.login(email: 'a@b.c', password: 'wrong'),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', contains('were not accepted'))),
    );
  });

  test('every authorised call carries the bearer token', () async {
    final rec = Recorder((_) => json(<String, Object?>{
      'displayName': 'Mostafa Ghonime',
      'email': 'qa@example.com',
      'token': 'abc',
    }));
    rec.api.token = 'abc';
    await rec.api.me();
    expect(rec.seen.single.headers['Authorization'], 'Bearer abc');
  });

  test('a missing token is read as sign-in, not as a missing endpoint', () async {
    // The live host answers 404 with a body that says 401.
    final rec = Recorder((_) => json(<String, Object?>{'statusCode': 401, 'message': 'Endpoint Not Found'}, 404));
    await expectLater(
      rec.api.me(),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'unauthorized')),
    );
  });

  test('an account with no address yet answers null, not an error', () async {
    final rec = Recorder((_) => http.Response('', 204));
    expect(await rec.api.address(), isNull);
  });

  test('saving an address sends all five parts and returns what stuck', () async {
    const address = PostalAddress(
      firstName: 'Mostafa',
      lastName: 'Ghonime',
      street: '1 Test Street',
      city: 'Giza',
      country: 'Egypt',
    );
    final rec = Recorder((request) => json(jsonDecode(request.body)));
    final saved = await rec.api.saveAddress(address);
    expect(saved.city, 'Giza');
    expect(rec.seen.single.method, 'PUT');
    final sentAddress = jsonDecode(rec.seen.single.body) as Map<String, Object?>;
    expect(sentAddress['street'], '1 Test Street');
  });

  test('an empty basket answers 500 on the live host and is read as empty', () async {
    final rec = Recorder((_) => json(<String, Object?>{'statusCode': 500, 'message': 'Internal Server Error'}, 500));
    final basket = await rec.api.basket();
    expect(basket.lines, isEmpty);
  });

  test('a basket with lines keeps its quantities and prices', () async {
    final rec = Recorder((_) => json(<String, Object?>{
      'id': 'basket-1',
      'items': <Object?>[
        <String, Object?>{'id': 9, 'productName': 'Blueberry Cheesecake', 'price': 15.0, 'quantity': 2},
      ],
    }));
    final basket = await rec.api.basket();
    expect(basket.itemCount, 2);
    expect(basket.subtotal, 30.0);
  });

  test('adding a product posts the id and the quantity', () async {
    final rec = Recorder((_) => json(<String, Object?>{'id': 'b', 'items': <Object?>[]}));
    await rec.api.addToBasket(productId: 9, quantity: 3);
    expect(rec.seen.single.method, 'POST');
    expect(jsonDecode(rec.seen.single.body), <String, Object?>{'productId': 9, 'quantity': 3});
  });

  test('clearing the basket is a DELETE', () async {
    final rec = Recorder((_) => http.Response('', 200));
    await rec.api.clearBasket();
    expect(rec.seen.single.method, 'DELETE');
    expect(rec.seen.single.url.path, '/api/Basket');
  });

  test('delivery methods keep the cost the shop charges', () async {
    final rec = Recorder((_) => json(<Object?>[
      <String, Object?>{'id': 1, 'shortName': 'UPS1', 'description': 'Fastest', 'cost': 10.0, 'deliveryTime': '1-2 Days'},
    ]));
    final methods = await rec.api.deliveryMethods();
    expect(methods.single.cost, 10.0);
    expect(methods.single.shortName, 'UPS1');
  });

  test('placing an order sends the method and the address, and keeps the total', () async {
    const address = PostalAddress(
      firstName: 'Mostafa',
      lastName: 'Ghonime',
      street: '1 Test Street',
      city: 'Giza',
      country: 'Egypt',
    );
    final rec = Recorder((_) => json(<String, Object?>{
      'id': 101,
      'buyerEmail': 'qa@example.com',
      'status': 'Pending',
      'total': 40.0,
      'items': <Object?>[
        <String, Object?>{'productId': 9, 'productName': 'Blueberry Cheesecake', 'price': 15.0, 'quantity': 2},
      ],
    }));
    final order = await rec.api.placeOrder(deliveryMethodId: 1, address: address);
    expect(order.total, 40.0);
    expect(order.status, 'Pending');
    expect(order.lines.single.quantity, 2);
    final sent = jsonDecode(rec.seen.single.body) as Map<String, Object?>;
    expect(sent['deliverMethodID'], 1);
    expect((sent['shippingAddress']! as Map<String, Object?>)['city'], 'Giza');
  });

  test('an order that does not exist is absence, not an error', () async {
    final rec = Recorder((_) => json(<String, Object?>{'statusCode': 404, 'message': 'Resource Not Found'}, 404));
    expect(await rec.api.order(999999), isNull);
  });

  replaceBasketTests();

  test('the order list keeps every order the shop returns', () async {
    final rec = Recorder((_) => json(<Object?>[
      <String, Object?>{'id': 101, 'buyerEmail': 'a@b.c', 'status': 'Pending', 'total': 40.0},
      <String, Object?>{'id': 100, 'buyerEmail': 'a@b.c', 'status': 'Pending', 'total': 25.0},
    ]));
    expect((await rec.api.orders()).map((o) => o.id), <int>[101, 100]);
  });
}

void replaceBasketTests() {
  test('replacing the basket empties it and puts the kept lines back', () async {
    final calls = <String>[];
    var basketCall = 0;
    final api = StoreApi(
      baseUrl: 'https://shop.test',
      client: MockClient((request) async {
        calls.add('${request.method} ${request.url.path}');
        if (request.method == 'DELETE') return http.Response('', 200);
        if (request.method == 'POST') return json(<String, Object?>{'id': 'b', 'items': <Object?>[]});
        basketCall += 1;
        // The read-back: the kept line only.
        return json(<String, Object?>{
          'id': 'b',
          'items': <Object?>[
            <String, Object?>{'id': 4, 'productName': 'Latte', 'price': 20.0, 'quantity': 2},
          ],
        });
      }),
    );
    final after = await api.replaceBasket(<BasketLine>[
      const BasketLine(productId: 4, name: 'Latte', price: 20, quantity: 2),
    ]);
    expect(after.lines.single.productId, 4);
    expect(after.lines.single.quantity, 2);
    expect(calls.first, 'DELETE /api/Basket');
    expect(calls.last, 'GET /api/Basket');
    expect(basketCall, 1);
  });

  test('a basket the shop refuses is reported, not assumed', () async {
    final api = StoreApi(
      baseUrl: 'https://shop.test',
      client: MockClient((request) async {
        if (request.method == 'DELETE') {
          return json(<String, Object?>{'statusCode': 500, 'message': 'Internal Server Error'}, 500);
        }
        return json(<String, Object?>{'id': 'b', 'items': <Object?>[]});
      }),
    );
    await expectLater(
      api.replaceBasket(<BasketLine>[const BasketLine(productId: 4, name: 'Latte', price: 20, quantity: 2)]),
      throwsA(isA<ApiException>()),
    );
  });
}

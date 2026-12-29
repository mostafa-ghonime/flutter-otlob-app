import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:otlob_app/data/api/api_config.dart';
import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/models/basket_models.dart';
import 'package:otlob_app/models/order_models.dart';

/// The account, address, basket and orders of the shop behind the catalogue.
///
/// Every call goes through [_send], so the base address, the timeout, the token
/// header, the status check and the decode live in one place. The token is held
/// here rather than in a screen: the endpoints that need it are spread across
/// four screens and none of them should have to pass it down.
class StoreApi {
  StoreApi({http.Client? client, String? baseUrl, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client(),
      _baseUrl = (baseUrl ?? catalogBaseUrl).replaceAll(RegExp(r'/+$'), '');

  final http.Client _client;
  final String _baseUrl;
  final Duration timeout;

  /// Called when the shop refuses the token this client is carrying.
  ///
  /// The client is the one place every call passes through, so it is the one
  /// place that can notice a session the shop no longer knows - whichever
  /// screen asked. Set by whoever owns the session; null in tests that do not
  /// care.
  void Function()? onSessionLost;

  /// The token the API issued. Null until somebody signs in through the API.
  String? token;

  bool get isSignedIn => token != null && token!.isNotEmpty;

  // ---------------------------------------------------------------- account

  Future<AccountUser> register({
    required String displayName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final body = await _send('POST', '/api/Account/Register', body: <String, Object?>{
      'displayName': displayName,
      'email': email,
      'phoneNumber': phoneNumber,
      'password': password,
    });
    final user = AccountUser.fromJson(body);
    if (user == null) {
      throw const ApiException('shape', 'The account came back in a shape the app does not read.');
    }
    token = user.token;
    return user;
  }

  Future<AccountUser> login({required String email, required String password}) async {
    final Object? body;
    try {
      body = await _send('POST', '/api/Account/Login', body: <String, Object?>{
        'email': email,
        'password': password,
      });
    } on ApiException catch (error) {
      // A refused sign-in is about the pair of words typed, not about an
      // expired session, and the screen should say so.
      if (error.code == 'unauthorized') {
        throw const ApiException('unauthorized', 'That email and password were not accepted.');
      }
      rethrow;
    }
    final user = AccountUser.fromJson(body);
    if (user == null) {
      throw const ApiException('unauthorized', 'That email and password were not accepted.');
    }
    token = user.token;
    return user;
  }

  /// Whether the shop already knows this address. The endpoint's own spelling
  /// is `emailExisits`, and it answers a bare true or false.
  Future<bool> emailExists(String email) async {
    final body = await _send('GET', '/api/Account/emailExisits', query: <String, String>{'email': email});
    return body == true;
  }

  Future<AccountUser> me() async {
    final body = await _send('GET', '/api/Account', authorized: true);
    final user = AccountUser.fromJson(body);
    if (user == null) {
      throw const ApiException('shape', 'The account came back in a shape the app does not read.');
    }
    return user;
  }

  Future<PostalAddress?> address() async {
    final body = await _send('GET', '/api/Account/Address', authorized: true, allowEmpty: true);
    return PostalAddress.fromJson(body);
  }

  Future<PostalAddress> saveAddress(PostalAddress address) async {
    final body = await _send('PUT', '/api/Account/Address', authorized: true, body: address.toJson());
    return PostalAddress.fromJson(body) ?? address;
  }

  // ----------------------------------------------------------------- basket

  /// The basket, or an empty one.
  ///
  /// Measured on the live host: GET answers 500 when the basket holds nothing.
  /// An empty basket is not a failure a person should see, so that one status
  /// is read as "nothing in it" and every other failure is still an error.
  Future<CustomerBasket> basket() async {
    try {
      final body = await _send('GET', '/api/Basket', authorized: true);
      return CustomerBasket.fromJson(body) ?? CustomerBasket.empty;
    } on ApiException catch (error) {
      if (error.code == 'status' && error.message.contains('500')) {
        return CustomerBasket.empty;
      }
      rethrow;
    }
  }

  Future<CustomerBasket> addToBasket({required int productId, int quantity = 1}) async {
    final body = await _send('POST', '/api/Basket', authorized: true, body: <String, Object?>{
      'productId': productId,
      'quantity': quantity,
    });
    return CustomerBasket.fromJson(body) ?? CustomerBasket.empty;
  }

  /// Makes the basket hold exactly [lines].
  ///
  /// The shop can set one line's quantity or empty the whole basket, and
  /// nothing in between, so removing a line means emptying it and putting the
  /// rest back. This does that in one place, and reads the basket back so the
  /// caller gets what the shop holds rather than what was intended.
  Future<CustomerBasket> replaceBasket(Iterable<BasketLine> lines) async {
    final wanted = <int, int>{for (final line in lines) line.productId: line.quantity};
    await clearBasket();
    for (final entry in wanted.entries) {
      await addToBasket(productId: entry.key, quantity: entry.value);
    }
    return await basket();
  }

  Future<void> clearBasket() async {
    await _send('DELETE', '/api/Basket', authorized: true, allowEmpty: true);
  }

  // ----------------------------------------------------------------- orders

  Future<List<DeliveryMethod>> deliveryMethods() async {
    final body = await _send('GET', '/api/Orders/DeliverMethods', authorized: true);
    if (body is! List) {
      throw const ApiException('shape', 'The delivery methods came back in a shape the app does not read.');
    }
    return <DeliveryMethod>[
      for (final entry in body) ?DeliveryMethod.fromJson(entry),
    ];
  }

  Future<PlacedOrder> placeOrder({
    required int deliveryMethodId,
    required PostalAddress address,
  }) async {
    final body = await _send('POST', '/api/Orders', authorized: true, body: <String, Object?>{
      'deliverMethodID': deliveryMethodId,
      'shippingAddress': address.toJson(),
    });
    final order = PlacedOrder.fromJson(body);
    if (order == null) {
      throw const ApiException('shape', 'The order came back in a shape the app does not read.');
    }
    return order;
  }

  Future<List<PlacedOrder>> orders() async {
    final body = await _send('GET', '/api/Orders', authorized: true);
    if (body is! List) {
      throw const ApiException('shape', 'The orders came back in a shape the app does not read.');
    }
    return <PlacedOrder>[
      for (final entry in body) ?PlacedOrder.fromJson(entry),
    ];
  }

  Future<PlacedOrder?> order(int id) async {
    try {
      final body = await _send('GET', '/api/Orders/$id', authorized: true);
      return PlacedOrder.fromJson(body);
    } on ApiException catch (error) {
      if (error.code == 'notFound') return null;
      rethrow;
    }
  }

  // ------------------------------------------------------------------- wire

  /// What a refusal body says, in the shop's own words.
  ///
  /// ASP.NET answers a refused registration with `message` or with an
  /// `errors` map keyed by field; either is the shop explaining itself.
  /// A body that only names the status says nothing a person can act on, and
  /// the app has a better sentence for it than the protocol's own word.
  static bool _saysSomething(String message) {
    const generic = <String>{
      'bad request',
      'unauthorized',
      'forbidden',
      'not found',
      'internal server error',
      'error',
    };
    final said = message.trim();
    return said.length > 3 && !generic.contains(said.toLowerCase());
  }

  static String? _saidIn(String text) {
    if (!text.startsWith('{')) {
      return null;
    }
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map) {
        return null;
      }
      final message = decoded['message'];
      if (message is String && _saysSomething(message)) {
        return message.trim();
      }
      final errors = decoded['errors'];
      if (errors is Map) {
        final lines = <String>[
          for (final value in errors.values)
            if (value is List)
              for (final line in value)
                if (line is String && line.trim().isNotEmpty) line.trim(),
        ];
        if (lines.isNotEmpty) {
          return lines.join(' ');
        }
      }
      return null;
    } on FormatException {
      return null;
    }
  }

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool authorized = false,
    bool allowEmpty = false,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    final current = token;
    if (authorized && current != null && current.isNotEmpty) {
      headers['Authorization'] = 'Bearer $current';
    }
    http.Response response;
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const ApiException('timeout', 'The shop took too long to answer.');
    } on Exception {
      throw const ApiException('offline', 'The shop could not be reached.');
    }

    final text = response.body.trim();
    // The host answers a missing or invalid token with 404 and a body that says
    // 401. A client that trusted the status alone would tell a person the
    // endpoint does not exist when the truth is that they are not signed in.
    int? bodyStatus;
    if (text.startsWith('{')) {
      try {
        final decoded = jsonDecode(text);
        if (decoded is Map && decoded['statusCode'] is num) {
          bodyStatus = (decoded['statusCode']! as num).toInt();
        }
      } on FormatException {
        bodyStatus = null;
      }
    }
    if (response.statusCode == 401 || response.statusCode == 403 || bodyStatus == 401 || bodyStatus == 403) {
      if (authorized) {
        onSessionLost?.call();
      }
      throw const ApiException('unauthorized', 'Sign in again to continue.');
    }
    if (response.statusCode == 404) {
      throw const ApiException('notFound', 'The shop has nothing at that address.');
    }
    if (response.statusCode >= 400) {
      // The shop's own sentence, when it sent one. A refusal that names its
      // reason - a password rule, a phone it will not take - is the one thing
      // the person can act on, and it used to be replaced by "the shop
      // answered 400".
      final said = _saidIn(text);
      if (said != null) {
        throw ApiException('refused', said);
      }
      throw ApiException('status', 'The shop answered ${response.statusCode}.');
    }
    if (text.isEmpty) {
      if (allowEmpty) return null;
      throw const ApiException('parse', 'The shop answered with nothing.');
    }
    try {
      return jsonDecode(text);
    } on FormatException {
      throw const ApiException('parse', 'The shop answered in a shape the app does not read.');
    }
  }
}

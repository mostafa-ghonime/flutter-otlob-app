import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:otlob_app/data/api/api_config.dart';
import 'package:otlob_app/data/api/store_api.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/models/basket_models.dart';
import 'package:otlob_app/models/order_models.dart';
import 'package:otlob_app/services/shop_session_store.dart';

/// The shop behind the catalogue: account, address, basket, orders.
final Provider<StoreApi> storeApiProvider = Provider<StoreApi>((ref) {
  final api = StoreApi();
  if (captureToken.isNotEmpty) api.token = captureToken;
  // One gate for the shop's session: whichever screen made the call, a refused
  // token arrives here and nowhere else.
  api.onSessionLost = () => ref.read(apiSessionProvider.notifier).expire();
  return api;
});

/// Who is signed in to the API, if anyone.
///
/// This is the API's own identity and token, separate from the Firebase session
/// the app already runs: the two are not the same account and neither one signs
/// the other in. The screens that read this are the ones that call the API's
/// account, address, basket and order endpoints.
class ApiSession extends Notifier<AccountUser?> {
  @override
  AccountUser? build() {
    // A capture build is handed a token so a screenshot harness can reach the
    // screens behind the shop's sign-in. No release build carries one.
    if (captureToken.isNotEmpty) {
      return const AccountUser(displayName: 'Capture', email: 'capture', token: captureToken);
    }
    // The shop's session comes back with the app: without this a reload lost
    // the token and every screen behind it read as an account with nothing on
    // it, which is the wrong answer rather than an empty one.
    final saved = ShopSessionStore.cached;
    if (saved != null) {
      ref.read(storeApiProvider).token = saved.token;
      return AccountUser(
        displayName: saved.name,
        email: saved.email,
        token: saved.token,
      );
    }
    return null;
  }

  Future<AccountUser> signIn({required String email, required String password}) async {
    final user = await ref.read(storeApiProvider).login(email: email, password: password);
    state = user;
    _remember(user);
    _refreshAll();
    return user;
  }

  /// Writes the shop's session to the device, so it outlives the tab.
  void _remember(AccountUser user) {
    unawaited(
      ShopSessionStore.write(
        token: user.token,
        email: user.email,
        name: user.displayName,
      ),
    );
  }

  Future<AccountUser> register({
    required String displayName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final user = await ref.read(storeApiProvider).register(
      displayName: displayName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
    );
    state = user;
    _refreshAll();
    return user;
  }

  /// Take a session the shop already issued, without signing in again.
  void adopt(AccountUser user) {
    ref.read(storeApiProvider).token = user.token;
    state = user;
    // A session exists again: whatever the shop refused before is history.
    ref.read(shopSessionLostProvider.notifier).settle();
    // The checkout sheet signs in through ShopIdentity, which adopts the
    // session rather than calling signIn here. Without this the token a person
    // earned at the checkout was memory-only, and a reload lost their orders
    // and their address. Both routes to a session write it now.
    _remember(user);
    _refreshAll();
  }

  /// Drops the shop's session. The providers that read it are invalidated by
  /// the caller, not from here: invalidating them inside this notifier is a
  /// circular dependency, because they depend on this session.
  void signOut() {
    ref.read(storeApiProvider).token = null;
    state = null;
    ref.read(shopSessionLostProvider.notifier).settle();
    unawaited(ShopSessionStore.clear());
  }

  /// The shop no longer knows this session.
  ///
  /// This is the one place that hears it. Every call the app makes goes through
  /// [StoreApi], and that client reports a refused token here, so a 404 on the
  /// orders, the basket and the address all arrive as one event rather than as
  /// four screens each deciding what to do. It is idempotent: two calls that
  /// fail in the same moment still end with one cleared session and one notice,
  /// because the second call finds nothing left to clear.
  void expire() {
    if (state == null) {
      return;
    }
    signOut();
    _refreshAll();
    // The screen-level flag is shown once and cleared; this one lasts until
    // somebody signs in again, because it is the only record that the shop
    // session existed and was refused rather than never having existed.
    ref.read(shopSessionLostProvider.notifier).mark();
    ref.read(shopSessionExpiredProvider.notifier).raise();
  }

  void _refreshAll() {
    ref.invalidate(addressProvider);
    ref.invalidate(basketProvider);
    ref.invalidate(shopOrdersProvider);
  }
}

final NotifierProvider<ApiSession, AccountUser?> apiSessionProvider =
    NotifierProvider<ApiSession, AccountUser?>(ApiSession.new);

/// Set when the shop refused the session the app was carrying, and cleared by
/// the one screen that tells the person about it. It is the difference between
/// a cart that quietly emptied and a cart that emptied because the session
/// ended, which is something a person can act on.
class ShopSessionExpired extends Notifier<bool> {
  @override
  bool build() => false;

  /// The shop refused the session: raise the flag once. Raising it again while
  /// it is already up changes nothing, so two calls failing together still ask
  /// the person one question.
  void raise() => state = true;

  /// The notice has been shown.
  void clear() => state = false;
}

final NotifierProvider<ShopSessionExpired, bool> shopSessionExpiredProvider =
    NotifierProvider<ShopSessionExpired, bool>(ShopSessionExpired.new);

/// Whether the shop has refused the token during this run and nobody has
/// signed in since.
///
/// [shopSessionExpiredProvider] is raised once and cleared as soon as the
/// notice has been shown, so a screen that rebuilds a moment later cannot tell
/// a session that ended from a session that never began. That difference is
/// what decides whether an order history is unknown or simply not there, so it
/// is recorded here and lasts until the next sign-in.
class ShopSessionLost extends Notifier<bool> {
  @override
  bool build() => false;

  void mark() => state = true;

  /// A session exists again, or the person signed out on purpose.
  void settle() => state = false;
}

final NotifierProvider<ShopSessionLost, bool> shopSessionLostProvider =
    NotifierProvider<ShopSessionLost, bool>(ShopSessionLost.new);

/// The one address the API keeps, or null when it has none yet.
final FutureProvider<PostalAddress?> addressProvider = FutureProvider<PostalAddress?>((ref) async {
  if (ref.watch(apiSessionProvider) == null) return null;
  return await ref.watch(storeApiProvider).address();
});

/// The basket as the server holds it.
final FutureProvider<CustomerBasket> basketProvider = FutureProvider<CustomerBasket>((ref) async {
  if (ref.watch(apiSessionProvider) == null) return CustomerBasket.empty;
  return await ref.watch(storeApiProvider).basket();
});

/// What delivery costs, from the shop's own list.
final FutureProvider<List<DeliveryMethod>> deliveryMethodsProvider =
    FutureProvider<List<DeliveryMethod>>((ref) async {
      if (ref.watch(apiSessionProvider) == null) return <DeliveryMethod>[];
      return await ref.watch(storeApiProvider).deliveryMethods();
    });

/// The orders this account has placed.
///
/// Asked once, never retried on a timer: a provider that retries by itself goes
/// back to loading between attempts, so the screen never reaches its error
/// state and a customer watches a spinner against a host that is already
/// failing. The retry is the button on the screen.
final FutureProvider<List<PlacedOrder>> shopOrdersProvider = FutureProvider<List<PlacedOrder>>((ref) async {
  if (ref.watch(apiSessionProvider) == null) return <PlacedOrder>[];
  return await ref.watch(storeApiProvider).orders();
}, retry: (retryCount, error) => null);

/// One order by id.
// ignore: specify_nonobvious_property_types
final shopOrderProvider = FutureProvider.family<PlacedOrder?, int>((ref, id) async {
  if (ref.watch(apiSessionProvider) == null) return null;
  return await ref.watch(storeApiProvider).order(id);
});

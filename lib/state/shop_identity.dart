import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/state/cart_providers.dart';
import 'package:otlob_app/state/shop_signup_details.dart';
import 'package:otlob_app/state/store_providers.dart';

/// Signing a person into the shop as well as into the app.
///
/// The app's session is Firebase's and the shop's is the API's own account.
/// One pair of words signs into both, so a person types them once: this takes
/// the pair the app already accepted and turns it into the shop's token.
///
/// Three outcomes, each with a sentence a screen can show:
/// - the shop knows the account and accepts the pair: signed in;
/// - the shop does not know the email yet: the account is made with the same
///   pair, so there is one password for the person and not two;
/// - the shop knows the email but the pair is refused, or the password does
///   not meet the shop's own rule: not signed in, and the screen says which.
class ShopIdentity {
  ShopIdentity(this._ref);

  final Ref _ref;

  /// The shop's rule, measured against the live endpoint: six to ten
  /// characters, with a lowercase letter, an uppercase letter, a digit and a
  /// symbol. It is stricter than Firebase's, which is why it is checked here
  /// before a request is spent on a refusal.
  static bool meetsShopPasswordRule(String password) {
    if (password.length < 6 || password.length > 10) return false;
    final hasLower = password.contains(RegExp('[a-z]'));
    final hasUpper = password.contains(RegExp('[A-Z]'));
    final hasDigit = password.contains(RegExp('[0-9]'));
    final hasSymbol = password.contains(RegExp('[^A-Za-z0-9]'));
    return hasLower && hasUpper && hasDigit && hasSymbol;
  }

  Future<AccountUser> signIn({
    required String email,
    required String password,
    String? displayName,
    String? phoneNumber,
  }) async {
    // The name and the phone the person typed on the sign-up form, when this
    // call is the checkout's sign-in rather than the form's own. The shop's
    // account needs both, and the app's user carries neither.
    final typed = _ref.read(shopSignUpDetailsProvider);
    final name = (displayName ?? typed?.name ?? '').trim();
    final phone = (phoneNumber ?? typed?.phone ?? '').trim();
    final api = _ref.read(storeApiProvider);
    try {
      final user = await api.login(email: email, password: password);
      _ref.read(apiSessionProvider.notifier).adopt(user);
      await _carryTheCart();
      return user;
    } on ApiException catch (error) {
      if (error.code != 'unauthorized') rethrow;
      final known = await api.emailExists(email);
      if (known) {
        throw const ApiException(
          'unauthorized',
          'This email already has a shop account with a different password. Use that one for the shop, or reset it.',
        );
      }
      // The account is made, and the shop decides whether the pair it is given
      // is acceptable. This used to check the phone and the password rule here
      // and throw before spending the request, which is how a sign-up ended up
      // with no shop account at all and no register on the wire: the app
      // refused on the shop's behalf and then never asked. Whatever the shop
      // answers is what the form shows.
      // Nothing empty goes to the shop: an empty field is a refusal the person
      // cannot act on, so it is named here, at the form or at the sheet.
      if (name.isEmpty) {
        throw const ApiException(
          'nameRequired',
          'The shop needs a name on the account. Add one to finish setting it up.',
        );
      }
      if (phone.isEmpty) {
        throw const ApiException(
          'phoneRequired',
          'The shop needs a phone number on the account. Add one to finish setting it up.',
        );
      }
      final user = await api.register(
        displayName: name,
        email: email,
        phoneNumber: phone,
        password: password,
      );
      _ref.read(apiSessionProvider.notifier).adopt(user);
      await _carryTheCart();
      return user;
    }
  }

  /// Moves what the person put in the cart before they were signed into the
  /// shop into the shop's own basket.
  ///
  /// A GitHub session can fill a cart, and the shop only knows what is in its
  /// basket. Without this the cart would empty itself at the moment it became
  /// real, which is the worst possible moment to lose somebody's order. Each
  /// line is added by the product id the catalogue gave it; a line whose id is
  /// not the shop's number stays where it is rather than being guessed at.
  Future<void> _carryTheCart() async {
    final cart = _ref.read(cartProvider);
    if (cart.lines.isEmpty) return;
    final api = _ref.read(storeApiProvider);
    var carried = 0;
    for (final line in cart.lines) {
      final id = int.tryParse(line.product.id);
      if (id == null) continue;
      await api.addToBasket(productId: id, quantity: line.quantity);
      carried += 1;
    }
    // Every screen now fills the cart from the shop, so every line carries a
    // shop id and the replay is complete. A line that somehow did not travel
    // keeps the local cart uncleared rather than being dropped, and the notice
    // that used to explain a partial carry is gone: it described a state the
    // app can no longer reach, and a message about an impossible state is its
    // own kind of lie.
    if (carried == cart.lines.length) {
      cart.clear();
    }
    _ref.invalidate(basketProvider);
  }
}

final Provider<ShopIdentity> shopIdentityProvider =
    Provider<ShopIdentity>(ShopIdentity.new);

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the person typed on the sign-up form, for the session.
///
/// The shop's account needs a name and a phone number, and neither is on the
/// app's own Firebase user: it carries an address and nothing else. The shop
/// registration was built from that user, so it went out with an empty phone
/// and the address as the name, and the shop refused it. These are the two
/// fields the form actually collected.
class ShopSignUpDetails extends Notifier<({String name, String phone})?> {
  @override
  ({String name, String phone})? build() => null;

  ({String name, String phone})? get details => state;

  set details(({String name, String phone})? value) => state = value;
}

final NotifierProvider<ShopSignUpDetails, ({String name, String phone})?>
    shopSignUpDetailsProvider =
    NotifierProvider<ShopSignUpDetails, ({String name, String phone})?>(
      ShopSignUpDetails.new,
    );

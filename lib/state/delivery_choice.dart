import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The delivery method a person chose, for the session.
///
/// The cart screen held this in its own state, so leaving the cart and coming
/// back forgot it and the checkout asked again. The methods are the shop's; the
/// choice between them is the person's, and it lasts as long as the app is
/// open. It is not written to the device: a delivery choice belongs to one
/// basket, not to the next order a week later.
class DeliveryChoice extends Notifier<int?> {
  @override
  int? build() => null;

  int? get chosen => state;
  set chosen(int? id) => state = id;
}

final NotifierProvider<DeliveryChoice, int?> deliveryChoiceProvider =
    NotifierProvider<DeliveryChoice, int?>(DeliveryChoice.new);

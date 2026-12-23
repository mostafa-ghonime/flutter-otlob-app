import 'package:flutter_test/flutter_test.dart';

import 'package:otlob_app/services/order_placement.dart';

/// The two sides of the one branch that decides where an order's number comes
/// from. Both sides write the order; only the number differs.
void main() {
  const placement = OrderPlacement();

  test('the shop issues the number when the counter answers', () async {
    var fellBack = false;

    final number = await placement.place(
      fromTheShop: () async => '#10247',
      fromTheAccount: () async {
        fellBack = true;
        return '#10246';
      },
    );

    expect(number, '#10247');
    expect(fellBack, isFalse);
  });

  test('a refused counter still writes the order, numbered per account', () async {
    var written = false;

    final number = await placement.place(
      fromTheShop: () async =>
          throw StateError('Missing or insufficient permissions.'),
      fromTheAccount: () async {
        written = true;
        return '#10246';
      },
    );

    // The sale survives the counter: the order is written and it has a number.
    expect(written, isTrue);
    expect(number, '#10246');
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:otlob_app/core/order_number.dart';

/// One file knows what an order number looks like, so these are the only
/// numbers any screen can show.
void main() {
  test('a number the shop issued is read with its hash', () {
    expect(OrderNumber.issued(10247), '#10247');
  });

  test('the fallback counts one past the highest the account holds', () {
    expect(OrderNumber.afterExisting(const <String>[]), '#10247');
    expect(OrderNumber.afterExisting(const <String>['#10246']), '#10247');
    expect(
      OrderNumber.afterExisting(const <String>['#10246', '#10250', '#10248']),
      '#10251',
    );
    // Anything unreadable is skipped rather than allowed to win.
    expect(OrderNumber.afterExisting(const <String>['#', 'x']), '#10247');
  });

  test('an order with no shop behind it gets a provisional number', () {
    expect(OrderNumber.provisional(0), '#10247');
    expect(OrderNumber.provisional(2), '#10249');
  });
}

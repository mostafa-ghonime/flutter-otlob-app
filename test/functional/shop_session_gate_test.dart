// One gate for a session the shop no longer knows.
//
// The cart used to empty on its own when the token expired, while Profile still
// showed the person signed in. Every shop call now goes through one client that
// reports a refused token to one place, and that place clears the session once
// and raises one notice - however many calls fail, and however close together.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/store_api.dart';
import 'package:otlob_app/models/account_models.dart';
import 'package:otlob_app/state/store_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('a refused token is reported by the client, on the way to the caller', () async {
    var lost = 0;
    final api = StoreApi(
      baseUrl: 'https://shop.test',
      client: MockClient((request) async {
        return http.Response('{"statusCode":401,"message":"Unauthorized"}', 401);
      }),
    )..token = 'expired'
      ..onSessionLost = () => lost++;

    await expectLater(api.orders(), throwsA(isA<ApiException>()));
    expect(lost, 1, reason: 'the client is the one place that hears it');
  });

  test('two failures at the same moment clear the session and ask once', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final session = container.read(apiSessionProvider.notifier);
    session.adopt(
      const AccountUser(displayName: 'Reviewer', email: 'r@bite.app', token: 't'),
    );
    expect(container.read(apiSessionProvider), isNotNull);

    // The orders call and the basket call fail together, as they do when a
    // screen builds and every provider it watches asks at once.
    session.expire();
    session.expire();

    expect(container.read(apiSessionProvider), isNull);
    expect(container.read(shopSessionExpiredProvider), isTrue);

    // The notice is shown once and cleared; a second failure after that does
    // not raise it again, because there is no session left to lose.
    container.read(shopSessionExpiredProvider.notifier).clear();
    session.expire();
    expect(container.read(shopSessionExpiredProvider), isFalse);
  });
}

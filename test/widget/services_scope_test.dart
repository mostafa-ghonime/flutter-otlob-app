import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/app.dart';
import 'package:otlob_app/services/app_services.dart';
import 'package:otlob_app/services/auth_service.dart';
import 'package:otlob_app/state/auth_providers.dart';

import '../support/harness.dart';

/// The smallest FirebaseAuth the app touches while it wires the scope.
class _FakeAuth implements fb.FirebaseAuth {
  @override
  Stream<fb.User?> authStateChanges() => const Stream<fb.User?>.empty();

  @override
  fb.User? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    '${invocation.memberName} is not part of this test.',
  );
}

void main() {
  tearDown(() {
    AppServices.auth = null;
    AppServices.ready.value = false;
  });

  testWidgets(
    'the auth scope appears when Firebase answers after the first frame',
    (tester) async {
      AppServices.auth = null;
      AppServices.ready.value = false;
      useTallPhone(tester);
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(const ProviderScope(child: OtlobApp()));
      await tester.pump(const Duration(milliseconds: 300));

      // Firebase has not answered, so there is nothing to hand to the screens.
      expect(container.read(authProvider), isNull);

      // It answers now, the way it does behind the first frame of a cold load.
      AppServices.auth = AuthService(_FakeAuth());
      AppServices.ready.value = true;

      // The provider has to carry it, or every screen keeps reading null and
      // the GitHub button answers "not part of this build" on a live
      // deployment.
      expect(container.read(authProvider), isNotNull);
    },
  );
}

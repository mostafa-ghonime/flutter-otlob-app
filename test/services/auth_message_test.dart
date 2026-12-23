import 'package:flutter_test/flutter_test.dart';

import 'package:otlob_app/services/auth_service.dart';

/// Every sentence a person can read when an email sign-in fails.
///
/// The one that matters here is `invalid-credential`: with email enumeration
/// protection on, Firebase answers an unknown address and a wrong password with
/// the same code, so the sentence may not name the password. A person who typed
/// an address with no account was told their password was wrong.
void main() {
  test('an unknown address and a wrong password share one sentence', () {
    expect(
      AuthService.emailMessageFor('invalid-credential'),
      'That email and password do not match an account.',
    );
  });

  test('a code that names the password still names it', () {
    expect(
      AuthService.emailMessageFor('wrong-password'),
      'That password is not right for this account.',
    );
    expect(
      AuthService.emailMessageFor('user-not-found'),
      'No account uses that email address.',
    );
  });

  test('the other codes keep their own sentence', () {
    expect(AuthService.emailMessageFor('invalid-email'), 'That email address is not valid.');
    expect(
      AuthService.emailMessageFor('email-already-in-use'),
      'An account already uses that email address. Sign in instead.',
    );
    expect(
      AuthService.emailMessageFor('weak-password'),
      'Choose a longer password, at least six characters.',
    );
  });
}

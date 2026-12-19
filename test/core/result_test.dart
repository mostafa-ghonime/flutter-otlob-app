import 'package:flutter_test/flutter_test.dart';
import 'package:otlob_app/core/result.dart';

void main() {
  test('an ok carries its value', () {
    const Result<int> result = Ok<int>(7);

    expect(result.isOk, isTrue);
    expect(result.isFailure, isFalse);
    expect(result.valueOrNull, 7);
    expect(result.failureOrNull, isNull);
  });

  test('a failure carries its reason and no value', () {
    const Result<int> result = FailureResult<int>(
      Failure('No connection.', code: 'offline'),
    );

    expect(result.isOk, isFalse);
    expect(result.isFailure, isTrue);
    expect(result.valueOrNull, isNull);
    expect(result.failureOrNull?.code, 'offline');
    expect(result.failureOrNull?.message, 'No connection.');
  });

  test('fold runs exactly one branch', () {
    const Result<int> ok = Ok<int>(2);
    const Result<int> bad = FailureResult<int>(Failure('Nope.'));

    expect(ok.fold(ok: (v) => 'value $v', fail: (f) => 'bad'), 'value 2');
    expect(bad.fold(ok: (v) => 'value $v', fail: (f) => 'bad'), 'bad');
  });

  test('getOrElse falls back only on failure', () {
    expect(const Ok<int>(3).getOrElse(0), 3);
    expect(const FailureResult<int>(Failure('Nope.')).getOrElse(0), 0);
  });

  test('a failure prints its code and its message', () {
    expect(
      const Failure('No connection.', code: 'offline').toString(),
      'Failure(offline: No connection.)',
    );
  });
}

/// What an operation returns when it can fail in a way the caller must handle.
///
/// The app has been returning null, throwing, and returning a string that
/// happens to be an error message. This is the one shape instead: a value or a
/// [Failure], and the compiler makes the caller look at both.
sealed class Result<T> {
  const Result();

  /// The value, or null when this is a [FailureResult].
  T? get valueOrNull => switch (this) {
    Ok<T>(:final value) => value,
    FailureResult<T>() => null,
  };

  /// The failure, or null when this is an [Ok].
  Failure? get failureOrNull => switch (this) {
    Ok<T>() => null,
    FailureResult<T>(:final failure) => failure,
  };

  bool get isOk => this is Ok<T>;

  bool get isFailure => this is FailureResult<T>;

  /// Runs one of the two branches and returns what it returns. Used where a
  /// screen turns a result into a widget.
  R fold<R>({
    required R Function(T value) ok,
    required R Function(Failure failure) fail,
  }) => switch (this) {
    Ok<T>(:final value) => ok(value),
    FailureResult<T>(:final failure) => fail(failure),
  };

  /// The value, or [fallback] when this is a failure.
  T getOrElse(T fallback) => valueOrNull ?? fallback;
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final Failure failure;
}

/// What went wrong, in words a person can read, with the code kept for logs.
class Failure {
  const Failure(this.message, {this.code, this.cause});

  /// Shown to the person. Short, specific, and never a stack trace.
  final String message;

  /// For logs and for tests that need to tell two failures apart.
  final String? code;

  /// The original error, when there was one.
  final Object? cause;

  @override
  String toString() => 'Failure(${code ?? 'unknown'}: $message)';
}

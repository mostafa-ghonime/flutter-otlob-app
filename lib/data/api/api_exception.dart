/// What went wrong with a call, in a form a screen can act on.
///
/// The codes are the same ones the catalogue already uses, so a screen has one
/// vocabulary for every endpoint: `timeout`, `offline`, `notFound`, `status`,
/// `parse`, `shape`, and `unauthorized` for the account endpoints, which answer
/// 404 with a 401 body when the token is missing.
class ApiException implements Exception {
  const ApiException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'ApiException($code: $message)';
}

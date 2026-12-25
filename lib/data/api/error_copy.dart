import 'package:otlob_app/data/api/api_exception.dart';
import 'package:otlob_app/data/api/catalog_api.dart';

/// One sentence for a failure, in the words the client already knows.
///
/// The codes exist so a screen can tell a slow host from a refused one from a
/// host that is not there. A person staring at a dead screen deserves the same
/// distinction the code does: "it was slow, try again" is a different message
/// from "you are offline", and both are different from "the shop refused it".
String errorSentence(Object error, {required String subject}) {
  final code = switch (error) {
    ApiException(:final code) => code,
    CatalogApiException(:final code) => code,
    _ => '',
  };
  final said = switch (error) {
    ApiException(:final message) => message,
    _ => '',
  };
  return switch (code) {
    'timeout' => '$subject took too long to answer. Try again in a moment.',
    'offline' => 'You are offline, so $subject could not be reached.',
    'notFound' => '$subject is not there any more.',
    'unauthorized' => 'Sign in again to see $subject.',
    // The shop explained itself: print its sentence, not ours about it.
    'refused' => said,
    'status' => 'The shop refused the request for $subject. Try again in a moment.',
    'parse' || 'shape' => '$subject came back in a shape the app does not read.',
    _ => '$subject could not be loaded.',
  };
}

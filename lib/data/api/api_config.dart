/// Where the catalogue lives.
///
/// One value, and nothing else in the app knows the address. The day the
/// catalogue moves - a proxy, a worker, a different host - this is the line
/// that changes, and no screen has to be touched.
///
/// It can be overridden at build time:
///   flutter build web --dart-define=CATALOG_API=https://example.test
library;

const String catalogBaseUrl = String.fromEnvironment(
  'CATALOG_API',
  defaultValue: 'https://talabat639.runasp.net',
);

/// The largest page the API will serve. It caps PageSize at twenty, so a
/// screen that wants everything asks for twenty at a time and pages.
const int catalogMaxPageSize = 20;

/// A capture build's shop session, and nothing else.
///
/// Empty in every build that is not a screenshot harness: `String.fromEnvironment`
/// with no define is the empty string, so a release build cannot carry a
/// session, and this value is never read unless it is non-empty.
const String captureToken = String.fromEnvironment('CAPTURE_TOKEN');

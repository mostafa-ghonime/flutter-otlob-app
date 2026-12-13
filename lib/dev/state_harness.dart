/// Forces a screen into a named state for the documentation captures.
///
/// Off in every build that does not pass `--dart-define=STATE_HARNESS=true`,
/// which is only the build the state captures are taken from. With the flag
/// off, [forcedState] always returns null and nothing here can change what a
/// screen renders.
library;

const bool kStateHarness = bool.fromEnvironment('STATE_HARNESS');

/// The state named for [screen] in `?screen=<screen>&state=<state>`, or null.
String? forcedState(String screen) {
  if (!kStateHarness) {
    return null;
  }
  final Uri uri = Uri.base;
  if (uri.queryParameters['screen'] != screen) {
    return null;
  }
  return uri.queryParameters['state'];
}

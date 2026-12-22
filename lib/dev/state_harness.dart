/// Forces a screen into a named state for the documentation captures.
///
/// Off in every build that does not pass `--dart-define=STATE_HARNESS=true`,
/// which is only the build the state captures are taken from. With the flag
/// off, [forcedState] always returns null and nothing here can change what a
/// screen renders.
library;

const bool kStateHarness = bool.fromEnvironment('STATE_HARNESS');

/// On only in a recording build (`--dart-define=CAPTURE_SESSION=true`): a
/// signed-in session held in memory so the clips can open the screens behind
/// the sign-in gate without an account existing anywhere.
const bool kCaptureSession = bool.fromEnvironment('CAPTURE_SESSION');

/// A state named directly, for a capture or a test. The query string a real
/// build reads does not exist inside the test binding, so a harness that runs
/// there names the state here instead. Null in every build that does not set
/// it, which is every build.
Map<String, String>? debugForcedStates;

/// The state named for [screen] in `?screen=<screen>&state=<state>`, or null.
String? forcedState(String screen) {
  final direct = debugForcedStates?[screen];
  if (direct != null) {
    return direct;
  }
  if (!kStateHarness) {
    return null;
  }
  // The app routes on the fragment, so a capture can name the state there -
  // `#/filter/brand?screen=filter&state=noresults` - and the query before the
  // hash still works for a plain page load.
  final Uri uri = Uri.base;
  Map<String, String> params = uri.queryParameters;
  if (params['screen'] != screen) {
    final fragment = uri.fragment;
    if (fragment.isEmpty) {
      return null;
    }
    params = Uri.parse(
      fragment.startsWith('/') ? fragment : '/$fragment',
    ).queryParameters;
  }
  if (params['screen'] != screen) {
    return null;
  }
  return params['state'];
}

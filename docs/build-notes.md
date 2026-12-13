# Build notes

Things worth knowing when this repository is read or built, that are not design
differences (those live in `docs/deviations.md`) and not decisions about scope
(`docs/decisions.md`).

## `flutter analyze`

`flutter analyze` reports 67 issues, and all 67 are the same notice from the
Flutter SDK: `package:flutter/material.dart` is deprecated in favour of
`package:material_ui/material_ui.dart`. None of them is a defect in this app,
and none of them fails the build or the tests.

They are left as they are on purpose. Clearing them means renaming one import
in every file of the app and the tests, which is a large diff for a lint, on a
repository whose point is the screens. If the SDK settles on the new name, the
rename belongs in its own commit with nothing else in it.

Everything else in the analyzer is clean: no errors, no warnings, and no lints
from this project's own analysis options.

## The Android target

The repository is an Android project as well as a web one. What is set, and
why:

- **Package name** `com.mostafaghonime.otlob_app`, used for `namespace` and
  `applicationId`, so a Firebase Android registration matches what the code
  already declares.
- **Label** `OTLOB`. Flutter generates `otlob_app`, which is the folder name and
  reads as a scratch project on a home screen.
- **minSdk 24.** Not a choice of mine: Flutter 3.50 sets 24 as the default, and
  every plugin here (Firebase Auth, Firestore, shared_preferences) needs 23 or
  lower. Left on the default so an SDK upgrade keeps it current.
- **`android.permission.INTERNET` in the main manifest.** Flutter writes that
  permission into the debug and profile manifests only. A release build
  therefore installs, opens, and cannot reach Firebase at all, which reads as a
  broken app rather than a missing line.
- **Release signing** stays on the debug key. The demo has no store listing and
  no keystore, and a self-signed release build is still a working release build.

### Firebase on Android

`lib/firebase_options.dart` carries a set of values for each registered app:
the web app and the Android app, package name `com.mostafaghonime.otlob_app`,
registered in the `otlob-app-eg` project. Passing them explicitly is what lets
the same code run on both platforms with no `google-services.json` in the tree,
which is the way FlutterFire wires an app when `flutterfire configure` runs.

Anyone who prefers the gradle plugin can download `google-services.json` from
the project settings into `android/app/` and add the plugin. The options in the
Dart file take precedence when they are filled in, so the two paths cannot
disagree in a way that breaks start-up.

The app is still built to run on the bundled catalogue when Firebase is not
there: if initialization fails, every service stays null, the screens fall back
to the bundled menu and the offline line shows. That path is unchanged and is
why an unregistered platform opens instead of failing.

Sign in with GitHub on Android also needs the app's SHA-1 in the Firebase
console and on the GitHub OAuth app before the provider will answer. Email and
password sign-in needs no fingerprint.

No Android build was run from this repository. The target is configured and
documented; the captures in `docs/` come from the web build.

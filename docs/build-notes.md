# Build notes

Things worth knowing when this repository is read or built, that are not design
differences (those live in `docs/deviations.md`) and not decisions about scope
(`docs/decisions.md`).

## `flutter analyze`

`flutter analyze` reports 73 issues, and all 73 are the same notice from the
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

`lib/firebase_options.dart` carries the web app's values and leaves the
`android` block empty, because only the web app is registered in the
`otlob-app-eg` project. That is deliberate, not an oversight: the app is built
to run on the bundled catalogue when Firebase is not there, so an unregistered
Android build opens, browses, adds to the cart and reaches checkout instead of
failing at start-up.

To turn the cloud on for Android, register an app in the project with the
package name above, then run `flutterfire configure --project=otlob-app-eg`, or
drop `google-services.json` into `android/app/` and fill the `android` block by
hand. Sign in with GitHub also needs the Android SHA-1 added to the OAuth app
before the provider will answer.

No Android build was run from this repository. The target is configured and
documented; the captures in `docs/` come from the web build.

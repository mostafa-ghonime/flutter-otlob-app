# Build notes

Things worth knowing when this repository is read or built, that are not design
differences (those live in `docs/deviations.md`) and not decisions about scope
(`docs/decisions.md`).

## `flutter analyze`

`flutter analyze` reports nothing, and CI runs it with `--fatal-infos` so it
stays that way.

Getting there took three passes, each in its own commit:

1. **The import rename.** Flutter 3.47 deprecated `package:flutter/material.dart`
   in favour of `package:material_ui/material_ui.dart`. That was all 69 of the
   notices this repository used to carry: one per file, no defects. The rename
   is mechanical and the API is the same, so `pubspec.yaml` gained `material_ui`,
   every import was renamed, and the 46 tests stayed green.
2. **The rule set.** `very_good_analysis` replaced `flutter_lints`, which turned
   1193 lints into 45 real ones after `dart fix --apply` and `dart format` did
   the mechanical work: discarded futures wrapped in `unawaited`, catches given
   an `on` clause, cascades in the tests, dependencies sorted.
3. **Six rules switched off on purpose**, each with its reason in
   `analysis_options.yaml`: `public_member_api_docs` (an app has no published
   API), `lines_longer_than_80_chars` (the app is mostly UI copy, and splitting
   a sentence to satisfy a column count makes it harder to read),
   `no_adjacent_strings_in_list` (the catalog is a list of sentences),
   `cascade_invocations` (a canvas or a controller set up one statement at a
   time reads in the order it runs), `comment_references` (doc comments name
   files and fields in brackets, and the rule flags most of them), and
   `omit_local_variable_types` (the app annotates a local when the type is the
   thing being said, and removing those annotations is how this rule turned six
   compiling lines into six type errors in one pass).

The analyzer is also strict now: `strict-casts`, `strict-inference` and
`strict-raw-types` are on.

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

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

#!/usr/bin/env bash
# Prints the numbers the README quotes, so they are measured and not remembered.
# Run from anywhere:  bash tool/measure.sh
set -uo pipefail
cd "$(dirname "$0")/.."

echo "dart files in lib:    $(find lib -name '*.dart' | wc -l | tr -d ' ')"
echo "lines of dart in lib: $(find lib -name '*.dart' -print0 | xargs -0 cat | wc -l | tr -d ' ')"
echo "shared widgets:       $(find lib/widgets -name '*.dart' | wc -l | tr -d ' ')"
echo "screens:              $(find lib/screens -name '*.dart' ! -name 'shell_scaffold.dart' | wc -l | tr -d ' ')"
echo "test files:           $(find test -name '*_test.dart' | wc -l | tr -d ' ')"
echo "golden images:        $(find test/golden/goldens -name '*.png' 2>/dev/null | wc -l | tr -d ' ')"
echo "focus nodes in lib:   $(grep -rn 'FocusNode' lib | wc -l | tr -d ' ')"

printf 'analyzer:             '
flutter analyze 2>&1 | tail -1

printf 'tests:                '
flutter test --reporter json 2>/dev/null \
  | grep '"type":"testDone"' \
  | grep -vc '"hidden":true'

#!/bin/bash
# Formats the Dart files we write ourselves. Generated files keep the format of their generator.
# With --check nothing is written, and the script fails when a file needs formatting.
cd "$(dirname "$0")/.." || exit 1

ARGS=()
if [ "$1" == "--check" ]; then
  ARGS=(--output=none --set-exit-if-changed)
fi

git ls-files --cached --others --exclude-standard '*.dart' |
  grep -vE '^widgetbook/|\.(g|config|navigator|mocks)\.dart$' |
  while read -r file; do
    if [ -f "$file" ] && ! grep -qE '^// ?(GENERATED CODE|THIS FILE IS AUTO GENERATED)' "$file"; then
      echo "$file"
    fi
  done |
  xargs fvm dart format "${ARGS[@]}"

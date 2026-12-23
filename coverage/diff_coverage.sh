#!/bin/bash
# Collects the coverage of the lib files that changed since the target branch in coverage/diff-coverage.info
#
# Usage: ./coverage/diff_coverage.sh <target branch> [minimum coverage percentage]
# Run the tests with coverage and coverage/test_coverage_filter.dart first.
set -euo pipefail
cd "$(dirname "$0")/.."

target="$1"
minimum="${2:-}"
report="coverage/lcov.info"
diffReport="coverage/diff-coverage.info"
rm -f "$diffReport"

if [ ! -d test ]; then
  echo "No tests in this project - skipping diff coverage"
  exit 0
fi

changedFiles="$(git diff --name-only --diff-filter=ACMR "$target...HEAD" -- 'lib/*.dart')"
if [ -z "$changedFiles" ]; then
  echo "No changed lib files - skipping diff coverage"
  exit 0
fi

awk 'NR == FNR { changed["SF:" $0]; next } /^SF:/ { keep = $0 in changed } keep' <(echo "$changedFiles") "$report" > "$diffReport"
if [ ! -s "$diffReport" ]; then
  echo "The changed lib files are not part of the coverage report - skipping diff coverage"
  rm -f "$diffReport"
  exit 0
fi

awk -F '[:,]' -v minimum="$minimum" '
  function percentage(covered, total) { return total ? 100 * covered / total : 100 }
  /^SF:/ { file = $2; files[++count] = file }
  /^DA:/ { total[file]++; allTotal++; if ($3 > 0) { covered[file]++; allCovered++ } }
  END {
    for (i = 1; i <= count; i++) printf "%6.1f%%  %s\n", percentage(covered[files[i]], total[files[i]]), files[i]
    result = percentage(allCovered, allTotal)
    printf "\nCoverage of the changed files: %.1f%% (%d of %d lines)\n", result, allCovered, allTotal
    if (minimum != "" && result < minimum) {
      printf "This is below the required %s%%\n", minimum
      exit 1
    }
  }' "$diffReport"

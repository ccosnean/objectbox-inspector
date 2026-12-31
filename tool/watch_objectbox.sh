#!/usr/bin/env bash
# Tests the latest stable and prerelease ObjectBox versions and writes
# report.json to a new results directory. Test failures are part of the report,
# not an error.
set -euo pipefail

if [ $# -ne 1 ] || [ -e "$1" ]; then
  echo "Usage: $0 <results directory that does not exist yet>" >&2
  exit 64
fi
tool="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$1"
results="$(cd "$1" && pwd)"

cd "$tool/objectbox_watch"
dart pub get
versions="$(dart run objectbox_watch versions)"
for version in $versions; do
  echo "Testing ObjectBox $version, log: $results/$version.log"
  if "$tool/test_against_objectbox.sh" "$version" >"$results/$version.log" 2>&1; then
    touch "$results/$version.passed"
  fi
done
dart run objectbox_watch report "$tool/.." "$results"
cat "$results/report.json"

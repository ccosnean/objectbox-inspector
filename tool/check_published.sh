#!/usr/bin/env bash
# Checks that both packages have the version of a tag on pub.dev.
#
# Usage: tool/check_published.sh v3.0.0
set -euo pipefail

version="${1#v}"
attempts="${ATTEMPTS:-20}" # A new version can take some minutes to show up.

for package in objectbox_inspector objectbox_inspector_generator; do
  for ((i = 1; ; i++)); do
    if curl -fsS "https://pub.dev/api/packages/$package" |
      jq -e --arg version "$version" 'any(.versions[]; .version == $version)' >/dev/null; then
      echo "$package $version is on pub.dev"
      break
    fi
    if ((i >= attempts)); then
      echo "$package $version is not on pub.dev" >&2
      exit 1
    fi
    sleep 30
  done
done

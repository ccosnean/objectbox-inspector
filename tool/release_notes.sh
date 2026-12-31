#!/usr/bin/env bash
# Prints the GitHub release notes for a version tag, such as v2.1.2, from the
# changelogs of both packages. Fails if the packages are not ready for this
# release: both need this version in pubspec.yaml and an entry in CHANGELOG.md.
set -euo pipefail

if [ $# -ne 1 ] || [[ "$1" != v* ]]; then
  echo "Usage: $0 v<version>" >&2
  exit 64
fi
version="${1#v}"
repo="$(cd "$(dirname "$0")/.." && pwd)"
packages=(objectbox_inspector objectbox_inspector_generator)

# The changelog entry of a package, without the heading and outer blank lines.
entry() {
  awk -v heading="## $version" '
    /^## / { found = ($0 == heading); next }
    found && (NF || text) { text = text $0 "\n" }
    END { sub(/\n+$/, "", text); print text }
  ' "$repo/$1/CHANGELOG.md"
}

for package in "${packages[@]}"; do
  actual="$(sed -n 's/^version: *//p' "$repo/$package/pubspec.yaml")"
  if [ "$actual" != "$version" ]; then
    echo "$package has version $actual in pubspec.yaml, not $version." >&2
    exit 1
  fi
  if [ -z "$(entry "$package")" ]; then
    echo "$package has no entry for $version in CHANGELOG.md." >&2
    exit 1
  fi
done

if [ "$(entry "${packages[0]}")" = "$(entry "${packages[1]}")" ]; then
  entry "${packages[0]}"
else
  for package in "${packages[@]}"; do
    printf '### %s\n\n%s\n\n' "$package" "$(entry "$package")"
  done
fi

printf '\n### On pub.dev\n\n'
for package in "${packages[@]}"; do
  echo "- [$package $version](https://pub.dev/packages/$package/versions/$version)"
done

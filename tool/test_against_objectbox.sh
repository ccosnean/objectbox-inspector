#!/usr/bin/env bash
# Runs all tests against exactly the given ObjectBox version, in a temporary
# copy of the repository. Ends with "FAILED STEP: <name>" if a step fails.
set -uo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <objectbox version>" >&2
  exit 64
fi
version="$1"
repo="$(cd "$(dirname "$0")/.." && pwd)"
copy="$(mktemp -d)" || exit 1
trap 'rm -rf "${copy:?}"' EXIT

step() {
  local name="$1" dir="$2"
  shift 2
  echo "== $name"
  if ! (cd "$copy/$dir" && "$@"); then
    echo "FAILED STEP: $name"
    exit 1
  fi
}

# Without lockfiles, to resolve to the newest versions that work with this
# ObjectBox version.
copy_repo() {
  (cd "$repo" && git ls-files -z --cached --others --exclude-standard |
    tar --exclude=pubspec.lock --null -T - -cf -) | tar -xf - -C "$copy"
}

step "Copy the repository" . copy_repo
step "Get dependencies of the watcher" tool/objectbox_watch dart pub get
step "Pin ObjectBox $version" tool/objectbox_watch \
  dart run objectbox_watch pin "$version" "$copy"

step "Get dependencies of the inspector" objectbox_inspector flutter pub get
step "Get dependencies of the generator" objectbox_inspector_generator flutter pub get
step "Get dependencies of the example" example flutter pub get
step "Get the native library" example ../tool/fetch_objectbox_lib.sh
step "Generate the example code" example \
  dart run build_runner build --delete-conflicting-outputs
step "Analyze the inspector" objectbox_inspector flutter analyze --no-fatal-infos
step "Analyze the generator" objectbox_inspector_generator dart analyze
step "Analyze the example" example flutter analyze --no-fatal-infos
step "Test the inspector" objectbox_inspector flutter test
step "Test the generator" objectbox_inspector_generator dart test
step "Test the example with a real store" example flutter test
echo "All tests pass with ObjectBox $version"

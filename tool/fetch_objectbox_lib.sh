#!/usr/bin/env bash
# Downloads the native ObjectBox library that the tests in example/ need, in the
# version that the resolved objectbox_flutter_libs package expects.
# Run `flutter pub get` in example/ first.
set -euo pipefail

example="$(cd "$(dirname "$0")/../example" && pwd)"
config="$example/.dart_tool/package_config.json"
if [ ! -f "$config" ]; then
  echo "Run 'flutter pub get' in example/ first." >&2
  exit 1
fi

root="$(sed -n 's|.*"rootUri": *"file://\([^"]*/objectbox_flutter_libs-[^"]*\)".*|\1|p' "$config" | head -n 1)"
version="$(sed -n 's/^set(OBJECTBOX_VERSION \([^)]*\)).*/\1/p' "$root/linux/CMakeLists.txt")"
if [ -z "$version" ]; then
  echo "Could not read the native ObjectBox version from '$root'." >&2
  exit 1
fi

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) archive="objectbox-linux-x64.tar.gz" ;;
  Linux-aarch64) archive="objectbox-linux-aarch64.tar.gz" ;;
  Darwin-*) archive="objectbox-macos-universal.zip" ;;
  *) echo "Unsupported platform: $(uname -sm)" >&2; exit 1 ;;
esac

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp:?}"' EXIT
curl --fail --silent --show-error --location --retry 3 -o "$tmp/$archive" \
  "https://github.com/objectbox/objectbox-c/releases/download/v$version/$archive"
case "$archive" in
  *.zip) unzip -q "$tmp/$archive" -d "$tmp" ;;
  *) tar -xzf "$tmp/$archive" -C "$tmp" ;;
esac
cp "$tmp"/lib/libobjectbox.* "$example/lib/"
echo "Installed ObjectBox $version in example/lib/"

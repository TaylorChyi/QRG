#!/bin/bash
# Local signing regression. Requires an Apple Development identity, no Apple host sources.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
source "$root/native/apple/build.sh"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/qrg-sign.XXXXXX")"
trap 'rm -rf -- "$tmp"' EXIT
unset CI

printf 'int main(void) { return 0; }\n' | xcrun clang -x c - -o "$tmp/QRG"
assemble_fixture() {
  local contents="$1/Contents"
  mkdir -p "$contents/MacOS"
  cp "$tmp/QRG" "$contents/MacOS/QRG"
  plutil -create xml1 "$contents/Info.plist"
  plutil -insert CFBundleIdentifier -string com.taylorchyi.qrg "$contents/Info.plist"
  plutil -insert CFBundleExecutable -string QRG "$contents/Info.plist"
  plutil -insert CFBundlePackageType -string APPL "$contents/Info.plist"
  plutil -insert CFBundleVersion -string "$version" "$contents/Info.plist"
}

out="$tmp/Mac builds"
app="$out/QRG.app"
version=1
build_signed_mac "$out" assemble_fixture
requirement="$(codesign -dr - "$app" 2>&1 | sed -n 's/^designated => //p')"
[[ -n "$requirement" && "$requirement" != cdhash* ]]
version=2
build_signed_mac "$out" assemble_fixture
version=3
failed_fixture() { assemble_fixture "$1"; return 1; }
if build_signed_mac "$out" failed_fixture; then
  echo 'Unexpected replacement after failed assembly' >&2
  exit 1
fi
if QRG_MAC_SIGN_IDENTITY=- build_signed_mac "$out" assemble_fixture; then
  echo 'Unexpected ad hoc replacement' >&2
  exit 1
fi
[[ "$(plutil -extract CFBundleVersion raw "$app/Contents/Info.plist")" == 2 ]]
codesign --verify --deep --strict -R="$requirement" "$app"
if compgen -G "$out/.qrg-mac.*" >/dev/null; then exit 1; fi
echo 'QRG signed update and rejection checks passed.'

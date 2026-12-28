#!/bin/bash
# Source this file and call build_signed_mac OUTPUT_DIR ASSEMBLER.
# The assembler receives a fresh QRG.app path on the destination volume.
build_signed_mac() (
  set -euo pipefail
  local root output="$1" assemble="$2"
  root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)" || exit 1
  mkdir -p "$output" || exit 1
  local installed="$output/QRG.app"
  local staging
  staging="$(mktemp -d "$output/.qrg-mac.XXXXXX")" || exit 1
  trap '[[ -e "$staging/Previous.app" ]] || rm -rf -- "$staging"' EXIT
  local app="$staging/QRG.app"
  "$assemble" "$app"
  # Bash disables errexit inside functions invoked as an if condition.
  [[ $? -eq 0 ]] || exit 1
  plutil -lint "$app/Contents/Info.plist" || exit 1
  "$root/native/shared/mac-update.sh" "$app" "$installed" com.taylorchyi.qrg || exit 1
  rm -rf -- "$staging"
  trap - EXIT
)

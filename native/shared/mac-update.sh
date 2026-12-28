#!/bin/bash
set -euo pipefail

candidate="$1"
installed="$2"
identifier="$3"
previous="$(dirname "$candidate")/Previous.app"
[[ "$identifier" == local.qrg.app || "$identifier" == com.taylorchyi.qrg ]]
[[ ! -L "$installed" && ! -e "$previous" ]]
if [[ -n "${QRG_MAC_SIGN_IDENTITY:-}" ]]; then
  if [[ "$QRG_MAC_SIGN_IDENTITY" == - && -z "${CI:-}" ]]; then
    echo 'Ad hoc signing is unavailable for local QRG apps.' >&2
    exit 1
  fi
  identity="$QRG_MAC_SIGN_IDENTITY"
elif [[ -n "${CI:-}" ]]; then
  identity=-
else
  identities=$(security find-identity -v -p codesigning | \
    sed -nE '/CSSMERR_/d; s/^[[:space:]]*[0-9]+\) ([[:xdigit:]]{40}) "Apple Development: .*"$/\1/p')
  if [[ $(printf '%s\n' "$identities" | sed '/^$/d' | wc -l) -eq 1 ]]; then
    identity="$identities"
  elif [[ -n "$identities" ]]; then
    echo 'Multiple Apple Development identities found. Set QRG_MAC_SIGN_IDENTITY explicitly.' >&2
    exit 1
  else
    echo 'No usable Apple Development identity. The local QRG app was not replaced.' >&2
    exit 1
  fi
fi

codesign --force --sign "$identity" "$candidate"
codesign --verify --deep --strict -R="identifier \"$identifier\"" "$candidate"
if [[ -e "$installed" ]]; then
  codesign --verify --deep --strict -R="identifier \"$identifier\"" "$installed"
  details=$(codesign -dv "$installed" 2>&1)
  if ! grep -Fxq 'Signature=adhoc' <<< "$details"; then
    team=$(sed -n 's/^TeamIdentifier=//p' <<< "$details")
    requirement=$(codesign -dr - "$installed" 2>&1 | sed -n 's/^designated => //p')
    [[ "$team" =~ ^[A-Z0-9]{10}$ && -n "$requirement" ]] || exit 1
    codesign --verify -R="($requirement) and certificate leaf[subject.OU] = \"$team\"" "$candidate"
  fi
  if [[ -n "$(/usr/sbin/lsof -t "$installed/Contents/MacOS/QRG" 2>/dev/null)" ]]; then
    echo "QRG is running from $installed. Keeping the existing app." >&2
    exit 1
  fi
  mv "$installed" "$previous"
fi
if ! mv "$candidate" "$installed"; then
  if [[ -d "$previous" && ! -e "$installed" ]]; then mv "$previous" "$installed"; fi
  exit 1
fi

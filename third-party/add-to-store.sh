#!/usr/bin/env bash
# Add a proprietary archive to the Nix store so a `requireFile` derivation can
# find it. NAME must match the derivation's `name`; store paths can't contain
# spaces, so the file is copied under that name first.
#
#   third-party/add-to-store.sh 'third-party/Microsoft Aptos Fonts.zip' aptos-fonts.zip
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: $0 ARCHIVE NAME" >&2
  exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp "$1" "$tmp/$2"
nix-store --add-fixed sha256 "$tmp/$2"

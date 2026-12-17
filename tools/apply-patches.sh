#!/usr/bin/env bash
# Applies the patches this tree needs on top of a synced twrp-14.1 checkout.
# Usage: from the top of the TWRP source: device/motorola/cuscoi/tools/apply-patches.sh
set -euo pipefail
TOP=$PWD; P=$(cd "$(dirname "$(readlink -f "$0")")/../patches" && pwd)
[ -f "$TOP/build/envsetup.sh" ] || { echo "run this from the top of the TWRP source"; exit 1; }
while read -r dir base; do
  name=${dir//\//_}
  [ -z "$(git -C "$TOP/$dir" status --porcelain)" ] || { echo "$dir has local changes, not touching it"; exit 1; }
  git -C "$TOP/$dir" cat-file -e "$base" 2>/dev/null || git -C "$TOP/$dir" fetch --depth=1 "$(git -C "$TOP/$dir" remote | head -1)" "$base"
  git -C "$TOP/$dir" checkout -q --detach "$base"
  for f in "$P/$name"/*.patch; do git -C "$TOP/$dir" apply --index "$f"; done
  echo "patched $dir (base ${base:0:12})"
done < "$P/BASES"
mkdir -p "$TOP/.repo/local_manifests"; cp -n "$P/local_manifest.xml" "$TOP/.repo/local_manifests/cuscoi.xml" || true
echo "now run: repo sync external/guava"

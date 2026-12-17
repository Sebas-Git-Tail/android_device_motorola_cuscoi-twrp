#!/usr/bin/env bash
# Repacks the built recovery.img like the stock one: header v4, no kernel, LZ4 ramdisk, unsigned AVB footer.
# Usage: from the top of the TWRP source: device/motorola/cuscoi/tools/pack.sh <output.img>
set -euo pipefail
OUT=$1; IN=out/target/product/cuscoi/recovery.img; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
python3 system/tools/mkbootimg/unpack_bootimg.py --boot_img "$IN" --out "$T" >/dev/null
python3 system/tools/mkbootimg/mkbootimg.py --header_version 4 --ramdisk "$T/ramdisk" --output "$OUT"
python3 external/avb/avbtool.py add_hash_footer --image "$OUT" --partition_name recovery --partition_size 134217728
sha256sum "$OUT"

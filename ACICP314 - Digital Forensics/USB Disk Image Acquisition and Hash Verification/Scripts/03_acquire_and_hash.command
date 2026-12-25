#!/bin/bash
# ACICP314 USB Disk Image Acquisition and Hash Verification - examiner: Mutahar Kamran Mughal (C11/26/ACIS/17375)
cd "$(dirname "$0")/.." || exit 1; LAB="$PWD"; mkdir -p "$LAB/Acquisition/logs"
ts(){ date -u +%Y-%m-%dT%H:%M:%SZ; }
DMG="$LAB/Source_Device/MUTAHAR_USB.dmg"; IMG="$LAB/Acquisition/MUTAHAR_USB_image.dd"; DEVF="$LAB/Acquisition/source_device.txt"

exec > >(tee -a "$LAB/Acquisition/logs/03_acquire_and_hash.log") 2>&1
DEV=$(cat "$DEVF"); RDEV=${DEV/disk/rdisk}
echo "===== STEP 3: acquisition and SHA-256   $(ts)"; echo "source: $RDEV   destination: $IMG"
echo "tools: /bin/dd (BSD dd, macOS $(sw_vers -productVersion)), $(shasum --version 2>&1 | sed 's/^/shasum /')"
echo "[$(ts)] unmounting source volume (no further writes to source)"; diskutil unmountDisk "$DEV"
SIZE=$(diskutil info "$DEV" | awk -F'[()]' '/Disk Size/ {print $2}'); echo "source size: $SIZE"
echo; echo "[$(ts)] SHA-256 of ENTIRE source device $RDEV (before acquisition):"
shasum -a 256 "$RDEV" | tee "$LAB/Acquisition/source_sha256_before.txt"
echo; echo "[$(ts)] dd if=$RDEV of=$IMG bs=1m"; dd if="$RDEV" of="$IMG" bs=1m; echo "[$(ts)] dd exit code: $?"
ls -l "$IMG"
echo; echo "[$(ts)] SHA-256 of raw image:"; shasum -a 256 "$IMG" | tee "$LAB/Acquisition/image_sha256.txt"
echo; echo "[$(ts)] SHA-256 of ENTIRE source device (after acquisition):"; shasum -a 256 "$RDEV" | tee "$LAB/Acquisition/source_sha256_after.txt"
S=$(cut -d' ' -f1 "$LAB/Acquisition/source_sha256_before.txt"); I=$(cut -d' ' -f1 "$LAB/Acquisition/image_sha256.txt"); A=$(cut -d' ' -f1 "$LAB/Acquisition/source_sha256_after.txt")
echo; echo "source (before): $S"; echo "image          : $I"; echo "source (after) : $A"
if [ "$S" = "$I" ] && [ "$S" = "$A" ]; then echo "RESULT: HASHES MATCH - image is a verified bit-for-bit copy"; else echo "RESULT: HASH MISMATCH"; fi
echo "===== STEP 3 done $(ts)"

#!/bin/bash
# ACICP314 USB Disk Image Acquisition and Hash Verification - examiner: Mutahar Kamran Mughal (C11/26/ACIS/17375)
cd "$(dirname "$0")/.." || exit 1; LAB="$PWD"; mkdir -p "$LAB/Acquisition/logs"
ts(){ date -u +%Y-%m-%dT%H:%M:%SZ; }
DMG="$LAB/Source_Device/MUTAHAR_USB.dmg"; IMG="$LAB/Acquisition/MUTAHAR_USB_image.dd"; DEVF="$LAB/Acquisition/source_device.txt"

exec > >(tee -a "$LAB/Acquisition/logs/04_verify_image_readonly.log") 2>&1
DEV=$(cat "$DEVF")
echo "===== STEP 4: open acquired image read-only   $(ts)"
echo "[$(ts)] detaching source device $DEV so only the image is mounted"; hdiutil detach "$DEV" || true
echo "[$(ts)] hdiutil attach -readonly (raw image)"; hdiutil attach -readonly -imagekey diskimage-class=CRawDiskImage "$IMG"; sleep 2
echo; echo "--- hdiutil info (image-backed device)"; hdiutil info | grep -E "image-path|^/dev/"
echo; echo "--- mount flags"; mount | grep MUTAHAR_USB
echo; echo "--- contents of the image volume"; ls -la /Volumes/MUTAHAR_USB
echo "--- mutahar_mughal.txt from the image:"; cat /Volumes/MUTAHAR_USB/mutahar_mughal.txt
echo; echo "--- write test (must fail on a read-only mount)"; touch /Volumes/MUTAHAR_USB/write_test 2>&1 || echo "write refused: read-only confirmed"
open /Volumes/MUTAHAR_USB
echo; echo "[$(ts)] image SHA-256 re-check after read-only mount:"; shasum -a 256 "$IMG"; cat "$LAB/Acquisition/image_sha256.txt"
echo "===== STEP 4 done $(ts)"

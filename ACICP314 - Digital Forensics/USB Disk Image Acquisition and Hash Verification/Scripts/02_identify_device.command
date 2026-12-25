#!/bin/bash
# ACICP314 USB Disk Image Acquisition and Hash Verification - examiner: Mutahar Kamran Mughal (C11/26/ACIS/17375)
cd "$(dirname "$0")/.." || exit 1; LAB="$PWD"; mkdir -p "$LAB/Acquisition/logs"
ts(){ date -u +%Y-%m-%dT%H:%M:%SZ; }
DMG="$LAB/Source_Device/MUTAHAR_USB.dmg"; IMG="$LAB/Acquisition/MUTAHAR_USB_image.dd"; DEVF="$LAB/Acquisition/source_device.txt"

exec > >(tee -a "$LAB/Acquisition/logs/02_identify_device.log") 2>&1
echo "===== STEP 2: identify the source device   $(ts)"
DEV=$(diskutil info /Volumes/MUTAHAR_USB | awk -F': *' '/Part of Whole/ {print "/dev/"$2}')
echo "$DEV" > "$DEVF"; echo "Source whole-disk device: $DEV"; echo
diskutil list "$DEV"; echo
diskutil info "$DEV" | grep -E "Device Identifier|Device Node|Whole|Device / Media Name|Protocol|Disk Size|Device Block Size|Removable|Virtual|Partition Map|Read-Only Media"
echo; echo "--- backing image (hdiutil info)"; hdiutil info | grep -E "image-path|^/dev/"
echo; ls -l "$DEV" "${DEV/disk/rdisk}"
echo "===== STEP 2 done $(ts)"

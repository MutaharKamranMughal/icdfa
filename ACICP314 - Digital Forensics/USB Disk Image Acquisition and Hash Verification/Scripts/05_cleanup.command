#!/bin/bash
# ACICP314 USB Disk Image Acquisition and Hash Verification - examiner: Mutahar Kamran Mughal (C11/26/ACIS/17375)
cd "$(dirname "$0")/.." || exit 1; LAB="$PWD"; mkdir -p "$LAB/Acquisition/logs"
ts(){ date -u +%Y-%m-%dT%H:%M:%SZ; }
DMG="$LAB/Source_Device/MUTAHAR_USB.dmg"; IMG="$LAB/Acquisition/MUTAHAR_USB_image.dd"; DEVF="$LAB/Acquisition/source_device.txt"

exec > >(tee -a "$LAB/Acquisition/logs/05_cleanup.log") 2>&1
echo "===== STEP 5: detach image   $(ts)"; hdiutil info | grep -E "image-path|^/dev/"
for d in $(hdiutil info | awk '/image-path.*MUTAHAR/ {f=1} f && /^\/dev\/disk[0-9]+[ \t]/ {print $1; f=0}'); do hdiutil detach "$d"; done
echo "===== STEP 5 done $(ts)"

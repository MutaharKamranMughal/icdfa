#!/bin/bash
# ACICP314 USB Disk Image Acquisition and Hash Verification - examiner: Mutahar Kamran Mughal (C11/26/ACIS/17375)
cd "$(dirname "$0")/.." || exit 1; LAB="$PWD"; mkdir -p "$LAB/Acquisition/logs"
ts(){ date -u +%Y-%m-%dT%H:%M:%SZ; }
DMG="$LAB/Source_Device/MUTAHAR_USB.dmg"; IMG="$LAB/Acquisition/MUTAHAR_USB_image.dd"; DEVF="$LAB/Acquisition/source_device.txt"

exec > >(tee -a "$LAB/Acquisition/logs/01_prepare_usb.log") 2>&1
echo "===== STEP 1: prepare source drive and evidence file   $(ts)"
sw_vers; uname -a; echo "hdiutil: $(hdiutil version 2>&1 | head -1)"
[ -f "$DMG" ] || hdiutil create -size 64m -layout MBRSPUD -fs "MS-DOS FAT32" -volname MUTAHAR_USB "$DMG"
hdiutil attach "$DMG"; sleep 2
printf 'This file was created by Mutahar Kamran Mughal (C11/26/ACIS/17375) as part of the ACICP314 Digital Forensics practical "USB Disk Image Acquisition and Hash Verification". Created %s.\n' "$(ts)" > /Volumes/MUTAHAR_USB/mutahar_mughal.txt
sync; echo; echo "--- contents of /Volumes/MUTAHAR_USB"; ls -la /Volumes/MUTAHAR_USB
echo "--- mutahar_mughal.txt:"; cat /Volumes/MUTAHAR_USB/mutahar_mughal.txt
open /Volumes/MUTAHAR_USB; echo "===== STEP 1 done $(ts)"

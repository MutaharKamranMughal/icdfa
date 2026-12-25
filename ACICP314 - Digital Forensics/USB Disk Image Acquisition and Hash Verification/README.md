# ACICP314 Digital Forensics — USB Disk Image Acquisition and Hash Verification

Examiner: Mutahar Kamran Mughal (C11/26/ACIS/17375) · Acquired 25 December 2026, 15:45–15:51 UTC

**Result: HASHES MATCHED — the image is a verified bit-for-bit copy of the source drive.**

| Item | Value |
|---|---|
| Platform | macOS 26.6.2 (25G83), Apple silicon MacBook Air |
| Acquisition tool | `/bin/dd` (BSD dd, macOS 26.6.2), `bs=1m` |
| Hash tool | `shasum 6.02 -a 256` |
| Source device | `/dev/disk4` (raw `/dev/rdisk4`), 67,108,864 bytes, MBR + FAT32 volume `MUTAHAR_USB` |
| Evidence file | `mutahar_mughal.txt` (201 bytes) |
| Image | [`Acquisition/MUTAHAR_USB_image.dd`](Acquisition/MUTAHAR_USB_image.dd) — raw (dd), 67,108,864 bytes |
| SHA-256 entire source (before) | `fd1e465c6be18878f01fc956bdd8111e03c944db6e09453c94856d78748f1ba9` |
| SHA-256 raw image | `fd1e465c6be18878f01fc956bdd8111e03c944db6e09453c94856d78748f1ba9` |
| SHA-256 entire source (after) | `fd1e465c6be18878f01fc956bdd8111e03c944db6e09453c94856d78748f1ba9` |

> No physical USB flash drive was available: the source was a 64 MiB virtual removable disk created with `hdiutil`
> and attached as `/dev/disk4` (macOS: Removable, External, Virtual). The acquisition and verification method is
> identical to a physical USB. See report Sections 1 and 8.

## Contents

| Folder | Description |
|---|---|
| [`Report/`](Report/) | Lab report (PDF and Word) |
| [`Evidence_Screenshots/`](Evidence_Screenshots/) | File on source drive, device identifier and capacity (Terminal + Disk Utility), acquisition and hash logs, file inside the read-only image, Sleuth Kit verification |
| [`Acquisition/`](Acquisition/) | Raw image, hash records, timestamped logs of every step, Sleuth Kit output |
| [`Scripts/`](Scripts/) | The logged shell scripts used for each step |

Verify the image yourself: `shasum -a 256 Acquisition/MUTAHAR_USB_image.dd` (macOS) or `sha256sum` (Linux).

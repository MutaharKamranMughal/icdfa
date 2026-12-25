# ACICP314 Digital Forensics — Data Carving and Deleted File Recovery

Examiner: Mutahar Kamran Mughal (C11/26/ACIS/17375) · 25 December 2026

Report: [`ACICP314_Data_Carving_Report.pdf`](ACICP314_Data_Carving_Report.pdf) (also `.docx`)

| Task | Result |
|---|---|
| 1. Binary structure | `J_ub_law.jpg`: header `FF D8 FF E1` (Exif), footer `FF D9`; metadata NIKON D4, Adobe Photoshop 21.1, 2020-08-20, © HOWARD KORN |
| 2. Hex conversion | `xxd -p` → `tr -d "\n"` (3,384,300 hex chars) → `xxd -r -p`: reconstruction identical (MD5 `83a360ac7f7e0ca318e5bfe39f95f137`) |
| 3. Embedded extraction | `File_carving.docx`: JPEG at offset 3934 (= 3882 + 52-byte ZIP header), 85,046 B; `dd` = `binwalk -e` = `unzip` (SHA-256 `eee24864…92f24`) |
| 4. Integrity | `120M.7z` MD5 `dfe7b542…eeb3c` / SHA-1 `28107450…eeef7` (= lecture); `usb_fat_carving.001` MD5 `ba4a1d0b…e604` / SHA-1 `bcc2d49f…75ef` = FTK Imager log |
| 5. File system | FAT16 partition at sector 128; 5 allocated, 33 deleted entries; deleted `J_ub_law.jpg` recovered with `icat` (identical) |
| 6. Scalpel | 17 JPEGs carved: 10 complete deleted files (+ trailing data, SHA-256 match after trim), 6 embedded images, 1 incomplete (file > 5 MiB max carve size) |

Notable: seven deleted files named `.bmp/.gif/.tiff/.pst` are really JPEGs — identified by signature, not extension.

## Contents

| Folder | Description |
|---|---|
| [`Figures/`](Figures/) | All labelled screenshots (terminal output and images opened in ImageMagick) |
| [`Terminal_Output/`](Terminal_Output/) | Exact commands and full output of every step |
| [`Evidence/`](Evidence/) | `audit.txt` (Scalpel audit log), `scalpel.conf`, FTK Imager log, hexdump text, recovered and carved images, `SHA256SUMS.txt` |
| [`Scripts/`](Scripts/) | Lab runner, carve-completeness analysis, figure scripts |

The 120 MB USB image and the 36 MB archive are the course files (identified by the hashes above) and are not duplicated here.

# ACICP314 Digital Forensics — Evidence Search Using File Metadata

Examiner: Mutahar Kamran Mughal (C11/26/ACIS/17375) · 25 December 2026

Report: [`ACICP314_Evidence_Search_File_Metadata_Report.pdf`](ACICP314_Evidence_Search_File_Metadata_Report.pdf) (also `.docx`)

| Item | Value |
|---|---|
| Platform | Linux lab VM — Ubuntu 24.04.5 LTS; GNU findutils 4.9.0, coreutils 9.4, ntfs-3g 2022.10.3, The Sleuth Kit 4.12.1 |
| Evidence | Course USB image `NTFS.001` (slide 6), 262,694,912 bytes |
| MD5 | `fa7eecd50a691ab3245653ae91b762b2` (matches course reference) |
| SHA-256 | `779702a3506ead434a1888c912c750328e82c12142e1d6feb798f2342c4b5d9a` |
| Partition | NTFS "NEW VOLUME", start sector 128, 509,952 sectors |
| Mount | read-only loop device (RO=1) + `ntfs-3g -o ro`; write test refused; hashes unchanged after examination |

## Contents

| Folder | Description |
|---|---|
| [`Terminal_Output/`](Terminal_Output/) | Exact commands and full output for every step (image info, read-only mount, tree, name/type/pattern, permissions, size, timestamp searches, stat, istat, test-file actions, strictatime comparison, timestamp forgery, cleanup) |
| [`Figures/`](Figures/) | Labelled terminal screenshots used in the report (Figures 1–18) |
| [`Scripts/`](Scripts/) | Lab runner script and figure renderer |

## Key observations

- **Test file:** content edit → mtime + ctime; `chmod` → ctime only; read → atime only; a second read left atime unchanged (`relatime`). On a `strictatime` mount every read updated atime.
- **Image:** `hash.txt` has mtime 2018-10-02 but NTFS Created / `$FILE_NAME` times of 2018-10-08 and Dropbox attribute streams → copied onto the USB on 8 Oct; mtime alone would mislead.
- **Anti-forensics:** `touch -t` forged atime/mtime to 2035 while ctime kept the real time — timestamps must be corroborated (e.g. NTFS `$FILE_NAME`, `$UsnJrnl`, OS artifacts, external logs).

The image itself (250 MB) is not stored here; it is the course's own image from slide 6 and is identified by the hashes above.

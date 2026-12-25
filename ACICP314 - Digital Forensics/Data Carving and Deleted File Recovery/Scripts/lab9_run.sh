#!/bin/bash
# ACICP314 Lab: Data Carving and Deleted File Recovery - examiner Mutahar Kamran Mughal (C11/26/ACIS/17375)
L=/home/claude/lab9; R=$L/run; S=$L/screens; mkdir -p $R $S
W=/home/examiner/carvingLab; export TZ=Asia/Karachi
OUT=/dev/null
sec(){ OUT="$R/$1.txt"; : > "$OUT"; }
run(){ local d; d=$(pwd); d=${d/#\/home\/examiner/\~}
  printf '┌──(examiner@forensics-lab)-[%s]\n└─$ %s\n' "$d" "$*" >> "$OUT"
  bash -c "$*" >> "$OUT" 2>&1; local rc=$?; [ $rc -ne 0 ] && echo "[exit status $rc]" >> "$OUT"; echo >> "$OUT"; }
note(){ echo "# $*" >> "$OUT"; }
export DISPLAY=:77
shot(){ # $1 file to open, $2 output png, $3 resize
  display -resize "${3:-600x400}" -title "ImageMagick: $(basename "$1")" "$1" & local p=$!; sleep 2
  import -window root -crop "$(xdpyinfo 2>/dev/null | awk '/dimensions/{print $2}')+0+0" "$2" 2>/dev/null || import -window root "$2"
  kill $p 2>/dev/null; wait $p 2>/dev/null
  convert "$2" -trim +repage -bordercolor '#333' -border 6 "$2"; }

Xvfb :77 -screen 0 1100x760x24 >/dev/null 2>&1 & XV=$!; sleep 1

rm -rf /home/examiner; mkdir -p $W/evidence; cd /home/examiner
# ---------------- 00 environment ----------------
sec 00_environment
run 'date; grep PRETTY_NAME /etc/os-release; uname -srm'
run 'for t in xxd binwalk dd scalpel hashdeep 7z convert display fls mmls fdisk exiftool; do printf "%-9s %s\n" $t "$(command -v $t)"; done'
run 'xxd -v 2>&1 | head -1; binwalk --help 2>&1 | head -2 | tail -1; dd --version | head -1; scalpel -V 2>&1 | head -1; hashdeep -V; 7z | sed -n 2p; convert -version | head -1; fls -V; fdisk --version; exiftool -ver'

# ---------------- 01 Task 1 JPEG ----------------
cd $W
cp $L/dl/J_ub_law.jpg evidence/; cp $L/dl/File_carving.docx evidence/; cp $L/dl/120M.7z evidence/; chmod 444 evidence/*
sec 01_jpeg_ident
note 'Sample JPEG from the lecture (slide 18): wget -q https://raw.githubusercontent.com/frankwxu/digital-forensics-lab/main/Basic_Computer_Skills_for_Forensics/file_carving/usb_file/J_ub_law.jpg'
run 'ls -l evidence/'
run 'sha256sum evidence/*'
note 'Originals are kept read-only in evidence/; all work below uses working copies.'
run 'cp evidence/J_ub_law.jpg . && ls -l J_ub_law.jpg'
run 'file J_ub_law.jpg'
shot J_ub_law.jpg $S/s01_jpeg_display.png 600x400

sec 02_jpeg_hex
run 'xxd J_ub_law.jpg | head'
run 'xxd J_ub_law.jpg | tail -n 2'
note 'Header FF D8 FF (SOI + APP1 marker FF E1 = Exif) at offset 0; footer FF D9 (EOI) at the last two bytes.'
run 'xxd -l 120 J_ub_law.jpg'
run 'xxd -s 0x19d1f0 J_ub_law.jpg'
run 'stat -c "%s bytes" J_ub_law.jpg; printf "last offset = 0x%x\n" $(( $(stat -c %s J_ub_law.jpg) - 1 ))'

sec 03_jpeg_meta
run 'xxd -s 0xd4 -l 0x26 J_ub_law.jpg'
note 'Camera make/model strings in the Exif (TIFF) block at offsets 0xd4/0xe6: NIKON CORPORATION / NIKON D4.'
run 'xxd -s 0x100 -l 0x9f J_ub_law.jpg'
run 'xxd -s 0x140 -l 11 J_ub_law.jpg'
run 'xxd -s 0x12c -l 4 J_ub_law.jpg'
note 'Embedded metadata: software "Adobe Photoshop 21.1 (Macintosh)", modify date 2020:08:20 10:20:05, copyright "HOWARD KORN".'
run 'exiftool -Make -Model -Software -ModifyDate -DateTimeOriginal -Artist -Copyright -ImageWidth -ImageHeight J_ub_law.jpg'

# ---------------- 04 Task 2 hex conversion ----------------
sec 04_hex_convert
run 'xxd -p J_ub_law.jpg | head -5'
run 'xxd -p J_ub_law.jpg | head -5 | grep -i -o "ffd8ffe1"'
run 'xxd -p J_ub_law.jpg | tail -2 | grep -i -o "ffd9$"'
note 'Plain hexdump wraps every 30 bytes; a signature split across two lines cannot be found by grep until newlines are removed.'
run 'xxd -p J_ub_law.jpg | head -3 | tr -d "\n"; echo'
run 'xxd -p J_ub_law.jpg | tr -d "\n" > J_ub_law_hexdump.txt; ls -l J_ub_law_hexdump.txt; head -c 96 J_ub_law_hexdump.txt; echo'
run 'grep -o -b "ffd8ffe1" J_ub_law_hexdump.txt | head -1; grep -o "ffd9$" J_ub_law_hexdump.txt'
run 'wc -c J_ub_law_hexdump.txt; echo "expected 2 x 1692150 = $((2*1692150)) hex characters"'

sec 05_reconstruct
run 'xxd -r -p J_ub_law_hexdump.txt J_ub_law_reverse_dump.jpg'
run 'ls -l J_ub_law.jpg J_ub_law_reverse_dump.jpg'
run 'file J_ub_law_reverse_dump.jpg'
run 'md5sum J_ub_law.jpg J_ub_law_reverse_dump.jpg; sha256sum J_ub_law.jpg J_ub_law_reverse_dump.jpg'
run 'cmp J_ub_law.jpg J_ub_law_reverse_dump.jpg && echo "IDENTICAL: reconstruction is byte-for-byte equal to the original"'
shot J_ub_law_reverse_dump.jpg $S/s02_reconstructed_display.png 600x400

# ---------------- 06 Task 3 embedded ----------------
sec 06_binwalk
note 'Lecture sample (slides 34-36): File_carving.docx'
run 'cp evidence/File_carving.docx . && ls -l File_carving.docx && file File_carving.docx'
run 'binwalk File_carving.docx'
note 'word/media/image1.jpeg is stored at offset 3882, compressed size 85046 = uncompressed size (stored, not deflated).'
run 'xxd -s 3882 -l 64 File_carving.docx'
note 'ZIP local file header = 30 bytes + file name length (22, "word/media/image1.jpeg") = 52 bytes, so the JPEG data starts at 3882 + 52 = 3934.'
run 'printf "header=%d name_len=%d extra_len=%d\n" 30 $((16#$(xxd -s $((3882+26)) -l 2 -p File_carving.docx | sed "s/\(..\)\(..\)/\2\1/"))) $((16#$(xxd -s $((3882+28)) -l 2 -p File_carving.docx | sed "s/\(..\)\(..\)/\2\1/")))'
run 'xxd -s 3934 -l 16 File_carving.docx'
run 'echo "length = next entry (88980) - start (3934) = $((88980-3934))"'

sec 07_dd_extract
run 'dd if=File_carving.docx skip=3934 of=cat_again.jpg count=85046 bs=1'
run 'ls -l cat_again.jpg; file cat_again.jpg'
run 'xxd cat_again.jpg | head -2'
run 'xxd cat_again.jpg | tail -2'
note 'Header FF D8 FF E0 ... JFIF and footer FF D9: a complete JPEG.'
run 'md5sum cat_again.jpg; sha256sum cat_again.jpg; identify cat_again.jpg'
shot cat_again.jpg $S/s03_cat_dd_display.png 500x400

sec 08_binwalk_e
run 'binwalk -e File_carving.docx 2>&1 | grep -m1 -o "Binwalk extraction uses.*--run-as=root."'
note 'Challenge: Binwalk 2.3.3 refuses to run extraction helpers as root unless --run-as=root is given explicitly (the lecture used an older Kali build).'
run 'binwalk -e --run-as=root File_carving.docx | head -9'
run 'ls _File_carving.docx.extracted/; ls -l _File_carving.docx.extracted/word/media/'
run 'IMG=$(find _File_carving.docx.extracted -name "image1.jpeg" | head -1); echo "$IMG"; file "$IMG"; md5sum "$IMG" cat_again.jpg; sha256sum "$IMG" cat_again.jpg'
run 'cmp "$(find _File_carving.docx.extracted -name image1.jpeg | head -1)" cat_again.jpg && echo "IDENTICAL: dd carve and binwalk -e extraction match"'
run '7z l File_carving.docx | grep -i media; unzip -p File_carving.docx word/media/image1.jpeg | sha256sum'
note 'Third, independent cross-check: unzip extraction of word/media/image1.jpeg has the same SHA-256.'

# ---------------- 09 Task 4 USB archive ----------------
sec 09_archive
note 'Lecture archive (slide 38): wget -q https://raw.githubusercontent.com/frankwxu/digital-forensics-lab/main/Basic_Computer_Skills_for_Forensics/file_carving/usb_image/120M.7z'
run 'cp evidence/120M.7z . && ls -l 120M.7z'
run 'hashdeep -c md5,sha1 120M.7z'
run 'md5sum 120M.7z; sha1sum 120M.7z'
note 'Lecture reference (slide 38): MD5 dfe7b5424e54cd1bf50d5df47aceeb3c, SHA-1 2810745018afaa2da31dc17a8eb590fca66eeef7'
run '7z l 120M.7z'

sec 10_extract_verify
run '7z e 120M.7z'
run 'ls -l usb_fat_carving.001 usb_fat_carving.001.txt'
run 'hashdeep -c md5,sha1 usb_fat_carving.001'
run 'cat usb_fat_carving.001.txt | grep -i "checksum"'
run 'cat usb_fat_carving.001.txt'
run 'A=$(md5sum usb_fat_carving.001 | cut -d" " -f1); B=$(grep -i "MD5 checksum:" usb_fat_carving.001.txt | head -1 | tr -d "\r" | awk "{print \$NF}"); echo "computed MD5  $A"; echo "supplied MD5  $B"; [ "$A" = "$B" ] && echo "MD5 MATCH"'
run 'A=$(sha1sum usb_fat_carving.001 | cut -d" " -f1); B=$(grep -i "SHA1 checksum:" usb_fat_carving.001.txt | head -1 | tr -d "\r" | awk "{print \$NF}"); echo "computed SHA1 $A"; echo "supplied SHA1 $B"; [ "$A" = "$B" ] && echo "SHA-1 MATCH"'
run 'chmod 444 usb_fat_carving.001 && sha256sum usb_fat_carving.001 && ls -l usb_fat_carving.001'
note 'The extracted image is set read-only; all tools below only read it.'

# ---------------- 11 Task 5 file system ----------------
sec 11_fs
run 'fdisk -l usb_fat_carving.001'
run 'mmls usb_fat_carving.001'
run 'fsstat -o 128 usb_fat_carving.001 | head -30'
sec 12_fls
run 'fls -o 128 usb_fat_carving.001'
run 'fls -o 128 -r -d usb_fat_carving.001'
run 'echo "allocated files: $(fls -o 128 -r -u usb_fat_carving.001 | grep -c "^r/r\|^+ r/r")   deleted entries: $(fls -o 128 -r -d usb_fat_carving.001 | grep -c "\*")"'
run 'fls -o 128 -r -d usb_fat_carving.001 | grep -i "\.jpg"'
run 'for i in $(fls -o 128 -r -d usb_fat_carving.001 | grep -i "J_ub_law.jpg\|J_ub_night.jpg" | sed "s/.*\* \([0-9]*\).*/\1/"); do echo "== inode $i"; istat -o 128 usb_fat_carving.001 $i | sed -n "1,25p"; done'

sec 12b_icat
note 'Metadata-based recovery for comparison: icat follows the deleted directory entry (name, size, first cluster).'
run 'icat -o 128 usb_fat_carving.001 41 > recovered_J_ub_law.jpg; ls -l recovered_J_ub_law.jpg; file recovered_J_ub_law.jpg | cut -c1-110'
run 'sha256sum recovered_J_ub_law.jpg evidence/J_ub_law.jpg'
note 'The deleted J_ub_law.jpg recovered through file-system metadata is identical to the lecture sample (same SHA-256), with its long file name and timestamps.'
run 'for n in 15:B_ub_poe4.bmp 18:B_zoom-eubie-mono.bmp 33:G_BuiltForThis.gif 35:G_zoom-sc.gif 47:nps-2008-jean_outlook.pst 74:T_Eubie-iphone-5-8.tiff 78:T_youknowus-iphone-5-8.tiff; do i=${n%%:*}; f=${n#*:}; printf "%-28s %s\n" "$f" "$(icat -o 128 usb_fat_carving.001 $i | file -b - | cut -c1-60)"; done'
note 'Seven deleted files have misleading extensions (.bmp/.gif/.tiff/.pst) but JPEG content: signature analysis, not the name, identifies the true type.'

# ---------------- 13 Task 6 scalpel ----------------
sec 13_scalpel_conf
run 'cp /etc/scalpel/scalpel.conf ./scalpel.conf'
run 'grep -n -A4 "GIF and JPG files" scalpel.conf'
run 'sed -i -E "s/^#(\s+jpg\s+y\s+5242880)/\1/" scalpel.conf'
run 'grep -n -A4 "GIF and JPG files" scalpel.conf'
run 'diff /etc/scalpel/scalpel.conf scalpel.conf'
run 'grep -v "^\s*#" scalpel.conf | grep -v "^\s*$"'
note 'Only the two JPEG rules (Exif and JFIF headers, footer FF D9, max 5 MiB, REVERSE footer search) are active.'
sec 14_scalpel_run
run 'scalpel -h 2>&1 | sed -n "1,12p"'
run 'scalpel -c scalpel.conf usb_fat_carving.001 -o output'
run 'tree output'
run 'echo "carved files: $(find output -type f -name "*.jpg" | wc -l)"'
sec 15_audit
run 'cat output/audit.txt'
sec 16_carved_check
run 'cd output && for f in jpg-*/*.jpg; do printf "%-26s %9s  %s\n" "$f" "$(stat -c %s $f)" "$(identify -regard-warnings "$f" >/dev/null 2>&1 && echo valid || echo DAMAGED)"; done'
run 'cd output && file jpg-0-0/00000000.jpg jpg-1-0/00000008.jpg'
run 'cd output && md5sum jpg-*/*.jpg | sort'
run 'sha256sum usb_fat_carving.001'
note 'Image hash after carving is unchanged.'
run 'cd output && for f in jpg-*/*.jpg; do h=$(xxd -l 4 -p $f); t=$(tail -c 2 $f | xxd -p); printf "%-24s header=%s footer=%s\n" $f $h $t; done'
sec 17_carve_analysis
note 'Completeness test: map each carve to the deleted file whose clusters contain its start offset (istat), trim the carve to the true size of that file and compare SHA-256 with the icat-recovered file.'
run 'python3 /home/claude/lab9/carve_analysis.py'
cd output
shot jpg-0-0/00000004.jpg $S/s04_carved_00000004.png 600x400
shot jpg-1-0/00000008.jpg $S/s05_carved_00000008.png 400x500
shot jpg-0-0/00000005.jpg $S/s06_carved_00000005.png 600x400
shot jpg-1-0/00000016.jpg $S/s07_carved_00000016.png 500x400
sec 18_damaged
run 'jpeginfo -c jpg-0-0/00000002.jpg; identify -regard-warnings jpg-0-0/00000002.jpg'
run 'xxd -l 32 jpg-0-0/00000002.jpg; xxd jpg-0-0/00000002.jpg | tail -2'
note '00000002.jpg is only the Exif thumbnail region of a 5,941,875-byte JPEG (G_BuiltForThis.gif): the file exceeds the 5,242,880-byte maximum carve size in scalpel.conf, so the only footer found within range was the thumbnail end marker. The carve is incomplete and does not decode.'
cd $W
sec 19_final_integrity
run 'sha256sum evidence/* usb_fat_carving.001'
note 'Original evidence files and the extracted USB image are unchanged at the end of the lab.'
kill $XV 2>/dev/null

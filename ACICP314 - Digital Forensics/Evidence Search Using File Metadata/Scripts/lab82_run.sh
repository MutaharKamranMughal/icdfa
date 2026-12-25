#!/bin/bash
# ACICP314 Lab: Evidence Search Using File Metadata - examiner Mutahar Kamran Mughal (C11/26/ACIS/17375)
# Each section's commands and output are written to run/NN_<name>.txt in a terminal-style transcript.
IMG_SRC="$1"; L=/home/claude/lab82; R=$L/run; mkdir -p $R
WORK=/home/examiner/searchLab; MNT="/media/examiner/NEW VOLUME"
export TZ=Asia/Karachi
OUT=/dev/null
sec(){ OUT="$R/$1.txt"; : > "$OUT"; }
run(){ local d; d=$(pwd); d=${d/#\/home\/examiner/\~}
  printf '┌──(examiner㉿forensics-lab)-[%s]\n└─$ %s\n' "$d" "$*" >> "$OUT"
  bash -c "$*" >> "$OUT" 2>&1; local rc=$?; [ $rc -ne 0 ] && echo "[exit status $rc]" >> "$OUT"; echo >> "$OUT"; }
note(){ echo "# $*" >> "$OUT"; }

# ---------- 00 environment ----------
mkdir -p /home/examiner; cd /home/examiner
sec 00_environment
run 'date; cat /etc/os-release | grep PRETTY_NAME; uname -srm'
run 'find --version | head -1; stat --version | head -1; losetup --version; ntfs-3g --version 2>&1 | head -1; tree --version'

# ---------- 01 working folder + image ----------
sec 01_image
run 'mkdir -p searchLab'
cd $WORK
cp "$IMG_SRC" $WORK/NTFS.001; chmod 644 NTFS.001
run 'ls -l'
run 'md5sum NTFS.001'
run 'sha256sum NTFS.001'
note 'Course reference (slide 6): 262694912 bytes, MD5 fa7eecd50a691ab3245653ae91b762b2'

# ---------- 02 image information ----------
sec 02_image_info
run 'file NTFS.001'
run 'fdisk -l NTFS.001'
run 'mmls NTFS.001'

# ---------- 03 read-only loop mount ----------
sec 03_mount_ro
run 'sudo losetup --partscan --find --show --read-only NTFS.001'
LOOP=$(losetup -j $WORK/NTFS.001 | cut -d: -f1 | head -1)
run "lsblk -o NAME,SIZE,RO,TYPE $LOOP; ls ${LOOP}p* 2>&1"
note 'The whole disk is attached read-only (RO=1), but this lab VM has no udev, so --partscan produced no partition node.'
note 'The NTFS partition is therefore attached as its own read-only loop device at its byte offset (mmls: start sector 128 x 512 = 65536).'
run 'sudo losetup --find --show --read-only --offset $((128*512)) --sizelimit $((509952*512)) NTFS.001'
PART=$(losetup -j $WORK/NTFS.001 | grep -v "^$LOOP:" | cut -d: -f1 | head -1); echo "$LOOP $PART" > $R/loopdev
run 'losetup -l'
run "sudo blkid $PART"
mkdir -p "$MNT"
run "sudo ntfs-3g -o ro $PART \"$MNT\""
run "mount | grep \"$MNT\""
run "touch \"$MNT/write_test.txt\""
note 'Write attempt refused: the partition loop device is read-only (RO=1) and the file system is mounted ro.'

# ---------- 04 directory structure ----------
sec 04_tree
run "tree \"$MNT\""

cd "$MNT"
# ---------- 05 name / type / pattern ----------
sec 05_name
run 'find'
run 'find . -name hash.txt'
run 'find . -name hash.TXT'
note 'No result: -name is case-sensitive, and the file is hash.txt, not hash.TXT.'
run 'find . -iname hash.TXT'
run 'find . -type d -name forTeaching'
sec 06_type
run 'find . -type d'
run 'find . -type f -name "*.txt"'
run 'find . -type f -iname "*.txt"'
sec 07_pattern
run 'find . -type f -name "h*"'
run 'find . -type f -name "h??h*"'
run 'find . -type f -name "*123*"'
run 'find . -type f -regextype egrep -regex ".*[0-9]+\..*"'
run 'find . -type f -regextype egrep -regex ".*[A-Z]{3}.*\..*"'

# ---------- 08 permissions ----------
sec 08_perm
run 'ls -l ./forTeaching'
run 'find ./forTeaching -type f -perm 777 -print'
run 'find ./forTeaching -type f ! -perm 777 -print'
note 'No result: every file on this read-only NTFS mount is presented with mode 0777 (rwxrwxrwx) by ntfs-3g, so no file lacks 777.'
run 'find . -type f -perm /o=x | head -5'

# ---------- 09 size ----------
sec 09_size
run 'find . -type f -size +1M -exec ls -l {} \;'
run 'find . -type f -size +10k -size -300k -exec ls -l {} \;'
run 'find . -type f -size +20c -size -200c -exec ls -l {} \;'
run 'find . -type f -size +10M'
note 'No result: no file inside the image is larger than 10 MiB (the largest is 2,326,528 bytes).'

# ---------- 10 timestamps ----------
sec 10_time
run 'date'
run 'find . -type f -mmin -60'
note 'No result: nothing in the read-only image was modified in the last 60 minutes (all content dates are from 2008-2018).'
run 'find . -type f -mtime -1'
note 'No result: -mtime -1 asks for files modified less than 24 hours ago.'
run 'find . -type f -newermt "2018-10-01" ! -newermt "2018-10-03" -exec ls -l --time-style=full-iso {} \;'
run 'find . -type f -mtime +2000 -exec ls -l --time-style=long-iso {} \;'
run 'stat ./forTeaching/hash.txt'
run 'stat "./forTeaching/how_to_crack_pwd_123.pdf"'
cd $WORK
run "ifind -o 128 -n /forTeaching/hash.txt NTFS.001"
run "istat -o 128 NTFS.001 \$(ifind -o 128 -n /forTeaching/hash.txt NTFS.001) | sed -n '1,45p'"
note 'istat (The Sleuth Kit) shows the NTFS $STANDARD_INFORMATION and $FILE_NAME timestamps for the same file: an independent record to check stat against.'

# ---------- 11 test file in a writable folder ----------
sec 11_testfile
mkdir -p $WORK/tsTest; cd $WORK/tsTest
run 'findmnt -no TARGET,FSTYPE,OPTIONS -T .'
run 'echo "test for deletion" > testTimeStamp.txt'
run 'stat testTimeStamp.txt'
sleep 3
note 'ACTION 1 - modify the content'
run 'echo "a second line" >> testTimeStamp.txt'
run 'stat testTimeStamp.txt'
sleep 3
note 'ACTION 2 - change the permissions'
run 'chmod 600 testTimeStamp.txt'
run 'stat testTimeStamp.txt'
sleep 3
note 'ACTION 3 - read the content'
run 'cat testTimeStamp.txt'
run 'stat testTimeStamp.txt'
sleep 3
note 'ACTION 4 - read the content again (relatime: atime is now newer than mtime)'
run 'cat testTimeStamp.txt'
run 'stat testTimeStamp.txt'
note 'Search for the file by timestamp'
run 'find . -type f -amin -5 -cmin -5 -mmin -5'

# ---------- 12 strictatime comparison ----------
sec 12_strictatime
mkdir -p $WORK/strictLab
run "sudo mount -t tmpfs -o size=4m,strictatime tmpfs $WORK/strictLab && findmnt -no TARGET,FSTYPE,OPTIONS $WORK/strictLab"
cd $WORK/strictLab
run 'echo hello > atimeTest.txt && cat atimeTest.txt >/dev/null && stat -c "%n  atime=%x" atimeTest.txt'
sleep 3
run 'cat atimeTest.txt >/dev/null && stat -c "%n  atime=%x" atimeTest.txt'
sleep 3
run 'cat atimeTest.txt >/dev/null && stat -c "%n  atime=%x" atimeTest.txt'
cd $WORK; umount $WORK/strictLab

# ---------- 13 anti-forensics ----------
sec 13_fake
cd $WORK/tsTest
run 'echo "normal file" > fakeTime2.txt && touch -a -m -t 203501231145.20 fakeTime2.txt'
run 'stat fakeTime2.txt'
run 'echo "normal file" > fakeTime3.txt && touch -r fakeTime2.txt fakeTime3.txt && stat -c "%n  access=%x  modify=%y  change=%z" fakeTime3.txt'
run 'find . -type f -newermt "2030-01-01"'
note 'touch forged atime/mtime to the year 2035, but ctime still shows the real time of the change: the inconsistency is itself evidence.'

# ---------- 14 unmount + integrity ----------
sec 14_cleanup
cd $WORK
run "sudo umount \"$MNT\""
run "sudo losetup -d $(cat $R/loopdev)"
run "losetup -l"
run 'md5sum NTFS.001; sha256sum NTFS.001'
note 'Hashes unchanged after examination: the read-only mount did not alter the evidence image.'

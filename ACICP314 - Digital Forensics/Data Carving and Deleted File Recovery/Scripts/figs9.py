import re,json,sys
sys.path.insert(0,'/home/claude/lab82'); 
exec(open('/home/claude/lab82/figs.py').read().split("L=lambda")[0])   # reuse render()
def load(n):
    ls=open(f'run/{n}.txt',encoding='utf-8',errors='replace').read().rstrip('\n').split('\n')
    ls=[l.split('\r')[-1] for l in ls]
    out=[];sec=0
    for l in ls:
        if l.startswith('Sectors:'): sec=1; out.append(l); continue
        if sec:
            if re.match(r'^[\d ]+$',l):
                sec+=1
                if sec<=3: out.append(l)
                elif sec==4: out.append('   ... (sector list truncated; full list in transcript)')
                continue
            sec=0
        out.append(l)
    return out
S={}
def fig(n,title,lines=None,maxl=56):
    ls=lines if lines is not None else load(n)
    parts=[ls[i:i+maxl] for i in range(0,len(ls),maxl)] or [[]]
    keys=[]
    for k,p in enumerate(parts):
        key=n if len(parts)==1 else f'{n}_{k+1}'
        t=title if k==0 else title+' (continued)'
        S[key]=render(p,t,f'figs/{key}.png',W=1180,maxc=148); keys.append(key)
    return keys
T={'00_environment':'Laboratory environment and required tools',
'01_jpeg_ident':'Task 1 – evidence copies, hashes and JPEG identification (file)',
'02_jpeg_hex':'Task 1 – JPEG header and footer signatures (xxd, first 120 bytes, offset 0x19d1f0)',
'03_jpeg_meta':'Task 1 – embedded metadata in the file header (xxd -s / -l, exiftool)',
'04_hex_convert':'Task 2 – plain hexdump, signature search, newline removal (xxd -p, grep, tr)',
'05_reconstruct':'Task 2 – binary reconstruction (xxd -r -p) and verification',
'06_binwalk':'Task 3 – embedded file identification with binwalk; offset and length calculation',
'07_dd_extract':'Task 3 – extraction of the embedded JPEG with dd; header/footer check',
'08_binwalk_e':'Task 3 – alternative extraction with binwalk -e and comparison',
'09_archive':'Task 4 – USB image archive: MD5/SHA-1 (hashdeep) and 7-Zip listing',
'10_extract_verify':'Task 4 – archive extraction and checksum verification against the FTK Imager log',
'11_fs':'Task 5 – partition and file system examination (fdisk, mmls, fsstat)',
'12_fls':'Task 5 – allocated and deleted entries (fls) and deleted-file metadata (istat)',
'12b_icat':'Task 5 – metadata-based recovery (icat) and true file types of deleted files',
'13_scalpel_conf':'Task 6 – Scalpel configuration: JPEG rules enabled',
'14_scalpel_run':'Task 6 – carving run, output directory structure and file count',
'15_audit':'Task 6 – Scalpel audit log (output/audit.txt)',
'16_carved_check':'Task 6 – carved file validity, hashes, headers and footers',
'17_carve_analysis':'Task 6 – completeness analysis: carved files vs deleted files (trim + SHA-256)',
'18_damaged':'Task 6 – the incomplete carve 00000002.jpg',
'19_final_integrity':'Evidence integrity at the end of the laboratory'}
M={}
for n,t in T.items(): M[n]=fig(n,t)
json.dump({'sizes':S,'map':M},open('figs/sizes.json','w'))
print(M)

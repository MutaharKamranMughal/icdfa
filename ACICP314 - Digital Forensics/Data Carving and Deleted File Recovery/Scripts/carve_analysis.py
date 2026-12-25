import subprocess,re,glob,hashlib
img='usb_fat_carving.001'; sh=lambda b: hashlib.sha256(b).hexdigest()
fl=subprocess.run(['fls','-o','128','-r','-d',img],capture_output=True,text=True).stdout
ents=[]
for line in fl.splitlines():
    m=re.match(r'.*r/r \* (\d+):\s+(.*)',line)
    if not m: continue
    ino,name=m.groups(); st=subprocess.run(['istat','-o','128',img,ino],capture_output=True,text=True).stdout
    sz=int(re.search(r'Size: (\d+)',st).group(1)); secs=re.findall(r'\b(\d+)\b',st.split('Sectors:')[1]) if 'Sectors:' in st else []
    if secs: a=(int(secs[0])+128)*512; ents.append((a,a+sz,name.split('/')[-1],sz,ino))
aud=open('output/audit.txt').read()
print(f"{'carved file':13} {'start':>9} {'carved len':>10}  {'owner (deleted entry)':30} {'offset':>7} {'true len':>8}  result")
for f,s,l in sorted(re.findall(r'(\d{8}\.jpg)\s+(\d+)\s+NO\s+(\d+)',aud)):
    s=int(s); l=int(l); d=open(glob.glob('output/*/'+f)[0],'rb').read()
    own=[e for e in ents if e[0]<=s<e[1]]
    if not own: print(f"{f:13} {s:9} {l:10}  {'(none)':30}"); continue
    a,b,name,sz,ino=own[0]; rel=s-a
    orig=subprocess.run(['icat','-o','128',img,ino],capture_output=True).stdout
    if rel==0:
        ok=sh(d[:sz])==sh(orig); trail=l-sz
        res=(f"COMPLETE: SHA-256 match after trim; +{trail} B trailing" if ok and trail>0 else
             ("COMPLETE: exact" if ok else ("INCOMPLETE: carve shorter than file" if l<sz else "MISMATCH")))
        print(f"{f:13} {s:9} {l:10}  {name[:30]:30} {rel:7} {sz:8}  {res}")
    else:
        print(f"{f:13} {s:9} {l:10}  {name[:30]:30} {rel:7} {'?':>8}  EMBEDDED image (decodes); true end unknown")

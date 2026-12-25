from PIL import Image, ImageDraw, ImageFont
import re
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf',13)
FB=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf',13)
FT=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',14)
def render(lines,title,path,W=1180,maxc=150):
    out=[]
    for l in lines:
        l=l.replace('\t','    ')
        while len(l)>maxc: out.append(l[:maxc]); l='    '+l[maxc:]
        out.append(l)
    lh=17; H=40+lh*len(out)+12
    im=Image.new('RGB',(W,H),'#111827'); d=ImageDraw.Draw(im)
    d.rectangle([0,0,W,30],fill='#1F2937'); d.text((12,7),title,font=FT,fill='#E5E7EB')
    y=40
    for l in out:
        if l.startswith('┌──'):
            m=re.match(r'┌──\((.*?)\)-\[(.*)\]',l); x=10
            for txt,col in (('┌──(','#3B82F6'),(m.group(1),'#3B82F6'),(')-[','#3B82F6'),(m.group(2),'#F9FAFB'),(']','#3B82F6')):
                d.text((x,y),txt,font=FB,fill=col); x+=d.textlength(txt,font=FB)
        elif l.startswith('└─$'):
            d.text((10,y),'└─$ ',font=FB,fill='#3B82F6'); d.text((10+d.textlength('└─$ ',font=FB),y),l[4:],font=FB,fill='#FDE047')
        elif l.startswith('# '): d.text((10,y),l,font=F,fill='#86EFAC')
        elif l.startswith('[exit status'): d.text((10,y),l,font=F,fill='#FCA5A5')
        else: d.text((10,y),l,font=F,fill='#D1D5DB')
        y+=lh
    im.save(path); return im.size
L=lambda n: open(f'run/{n}.txt').read().rstrip('\n').split('\n')
S={}
for n,t in [('00_environment','Figure 1 – Lab platform and tool versions'),
 ('01_image','Figure 2 – Working folder, image size and hashes (MD5 matches the course reference)'),
 ('02_image_info','Figure 3 – USB image information: file, fdisk -l, mmls'),
 ('03_mount_ro','Figure 4 – Read-only loop attachment and read-only mount (write refused)'),
 ('04_tree','Figure 5 – Directory structure of the mounted image'),
 ('05_name','Figure 6 – Name searches: case-sensitive vs case-insensitive (-name / -iname)'),
 ('06_type','Figure 7 – Type searches: directories and regular .txt files'),
 ('07_pattern','Figure 8 – Wildcard and regular-expression searches'),
 ('08_perm','Figure 9 – Permission searches (-perm 777, ! -perm 777, -perm /o=x)'),
 ('09_size','Figure 10 – Size searches (-size)'),
 ('13_fake','Figure 17 – Anti-forensics: forged atime/mtime with touch -t and touch -r'),
 ('12_strictatime','Figure 16 – Comparison on a strictatime file system: every read updates atime'),
 ('14_cleanup','Figure 18 – Unmount, detach and image hash re-check')]: S[n]=render(L(n),t,f'figs/{n}.png')
t=L('10_time'); i=next(k for k,l in enumerate(t) if 'stat ./forTeaching/hash.txt' in l)-1; j=next(k for k,l in enumerate(t) if 'ifind -o 128' in l)-1
S['10a_time']=render(t[:i],'Figure 11 – Timestamp searches (-mmin, -mtime, -newermt)','figs/10a_time.png')
S['10b_stat']=render(t[i:j],'Figure 12 – stat verification of matching files','figs/10b_stat.png')
S['10c_istat']=render(t[j:],'Figure 13 – Independent NTFS record of the same file (Sleuth Kit istat: $STANDARD_INFORMATION vs $FILE_NAME)','figs/10c_istat.png')
t=L('11_testfile'); k=next(x for x,l in enumerate(t) if 'ACTION 2' in l)
S['11a_test']=render(t[:k],'Figure 14 – Test file: baseline stat and after modifying the content','figs/11a_test.png')
S['11b_test']=render(t[k:],'Figure 15 – Test file: after chmod, after reading (twice) and timestamp search','figs/11b_test.png')
import json; json.dump(S,open('figs/sizes.json','w')); print(S)

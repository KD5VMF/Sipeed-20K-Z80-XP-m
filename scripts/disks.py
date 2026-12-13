if not __debug__: raise SystemExit("Run with Python assertions enabled")
if __import__("pathlib").Path("build").is_symlink(): raise SystemExit("Use a local build directory")
from pathlib import Path as P
import subprocess,struct
def run(*args):subprocess.run(args,check=True)
if P("build/figtronix.img").exists(): raise SystemExit("Move build/figtronix.img before rebuilding")
P("build").mkdir(exist_ok=True)
if any(P("build",x+".img").exists() for x in "ABCD"): raise SystemExit("Move existing drive images before rebuilding")
dri=P('build/dri')
dri.mkdir(exist_ok=True)
lib=P('tools/z80pack/cpmsim/disks/library')
apps='asm load ddt dump ed mac rmac link lib pip stat submit xsub zsid sid'.split()
for name in apps:
 dest=dri/(name+'.com')
 dest.unlink(missing_ok=True)
 run('cpmcp','-f','ibm-3740',lib/'cpm22-1.dsk','0:'+dest.name,dest)
 assert dest.stat().st_size>0
run('pasmo','--bin','apps/HELP.ASM','build/help.com')
extra={'help.com':P('build/help.com'),'basic.com':P('tools/bbc/bin/cpm/BBCBASIC.COM'),'zsm4.com':P('tools/zsm/bin/zsm4.com')}
for p in sorted(P('apps').iterdir()):
 out=P('build')/p.name
 out.write_bytes(p.read_text().replace('\n','\r\n').encode()+b'\x1a')
 extra[p.name.lower()]=out
osdata=(lib/'cpm22-62khd.dsk').read_bytes()[128:128+5632]
assert osdata[:3]==bytes.fromhex('c35cdf')
for i,letter in enumerate('ABCD'):
 p=P('build')/(letter+'.img')
 p.unlink(missing_ok=True)
 run('mkfs.cpm','-f','fig',p)
 with p.open('r+b') as f:
  f.truncate(8388608)
  f.write(b'FIGZ80V1'+bytes([i]))
  if i==0:f.seek(512);f.write(osdata)
 names=[apps,'asm load ed ddt link pip stat'.split(),'ed pip stat'.split(),[]][i]
 extras=[list(extra),'help.com hello.asm zhello.mac zsm4.com'.split(),'help.com basic.com demo.txt'.split(),[]][i]
 for n in names:run('cpmcp','-f','fig',p,dri/(n+'.com'),'0:'+n+'.com')
 for n in extras:run('cpmcp','-f','fig',p,extra[n],'0:'+n)
 run('cpmls','-f','fig',p)
 run('fsck.cpm','-n','-f','fig',p)
run('python3','scripts/extras.py')
for letter in 'ABCD':
 run('fsck.cpm','-n','-f','fig',f'build/{letter}.img')
# A regular sparse file for an image writer. Never open a block device.
base=12582912
volume=16384
card=P('build/figtronix.img')
if card.exists():
 raise SystemExit('Move build/figtronix.img out of the way before rebuilding')
mbr=bytearray(512)
mbr[446:462]=struct.pack('<B3sB3sII',0,b'\xfe\xff\xff',0xda,b'\xfe\xff\xff',base,volume*4)
mbr[510:]=b'\x55\xaa'
with card.open('xb') as f:
 f.write(mbr)
 f.seek(base*512)
 for letter in 'ABCD':
  f.write(P('build/'+letter+'.img').read_bytes())
with card.open('rb') as f:
 assert f.read(512)==mbr
 f.seek(base*512)
 for i,letter in enumerate('ABCD'):
  payload=f.read(volume*512)
  assert payload[:9]==b'FIGZ80V1'+bytes([i])
  assert payload==P('build/'+letter+'.img').read_bytes()
 assert not f.read(1)
print('Verified all four volumes in',card,card.stat().st_size,'bytes')

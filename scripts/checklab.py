"""Read-only catalog check from A> after installation."""
from lab import *
for f in sorted(P('lab/asm').glob('*.MAC')):
 out=cmd('TYPE B:'+f.name,b'A>')
 assert f.read_bytes().replace(b'\n',b'\r\n') in out,f
 print('Verified',f,flush=True)
out=cmd('DIR C:',b'A>')
for f in P('lab/basic').glob('*.BAS'):
 assert (f.stem.ljust(8)+' BBC').encode() in out
assert b'NO FILE' in cmd('DIR D:FTXBENCH.TMP',b'A>')
assert P('lab/LAB.TXT').read_bytes().replace(b'\n',b'\r\n') in cmd('TYPE LAB.TXT',b'A>')
print('PASS')

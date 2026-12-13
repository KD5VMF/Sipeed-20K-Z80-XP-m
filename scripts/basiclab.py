from bench import measure
from lab import *
if not __debug__: raise SystemExit("Enable Python assertions")
names=sys.argv[1:]
if not names or any(n not in ("SIEVE","PI","SORT","CRYSTAL","SCOPE") for n in names): raise SystemExit("Specify BASIC lab names")
for name in names:
 assert b'NO FILE' in cmd('DIR '+name+'.BBC',b'C>')
assert b'BBC' in cmd('BASIC',b'>')
for name in names:
 cmd('NEW',b'>')
 for line in P('lab/basic/'+name+'.BAS').read_text().splitlines():
  out=cmd(line,b'>')
  assert line.encode() in out
 measure(name,'RUN',b'>',b'PASS')
 cmd('SAVE "'+name+'.BBC"',b'>')
 cmd('NEW',b'>')
 cmd('LOAD "'+name+'.BBC"',b'>')
 measure(name,'RUN',b'>',b'PASS')
cmd('QUIT',b'C>')

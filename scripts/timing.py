from pathlib import Path
import re
d=Path('impl/pnr')
s=' '.join(re.sub('<[^>]*>',' ',(d/'board_tr_content.html').read_text()).split())
for k in ('Setup','Hold'):
 n=int(re.search('Numbers of '+k+' Violated Endpoints ([0-9]+)',s)[1])
 print(k,n)
 if n:raise SystemExit(1)
print(re.findall(r'(\S+ [\d.]+\(MHz\) [\d.]+\(MHz\))',s)[:8])
for l in (d/'board.rpt.txt').read_text().splitlines():
 if l.strip().startswith(('BSRAM ','Logic ','rPLL ')):print(l.strip())

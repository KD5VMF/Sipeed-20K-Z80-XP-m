"""Build native lab COM files and line-numbered source listings."""
from pathlib import Path
import re
import subprocess

def install(drive, path):
    subprocess.run(['cpmcp','-f','fig',f'build/{drive}.img',str(path),'0:'+path.name],check=True)

for folder, drive, pattern in [('lab','A','*.TXT'), ('lab/asm','B','*.MAC'), ('lab/basic','C','*.BAS')]:
    for f in sorted(Path(folder).glob(pattern)):
        out = Path('build') / f.name
        text = f.read_text(encoding='ascii')
        out.write_bytes(text.replace('\n','\r\n').encode('ascii')+b'\x1a')
        install(drive,out)
        if drive == 'B':
            # These examples have a single CSEG with entry at its first byte.
            flat = re.sub(r'(?m)^ +CSEG$', '        ORG 100H', text)
            assert 'ORG 100H' in flat
            asm = out.with_suffix('.asm')
            asm.write_text(flat)
            com = out.with_suffix('.COM')
            subprocess.run(['pasmo','--bin',str(asm),str(com)],check=True)
            install(drive,com)

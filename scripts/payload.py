"""Compare the Gowin configuration bits with the reference hardware release."""
from hashlib import sha256
from pathlib import Path

lines=Path('build/dock/impl/pnr/board.fs').read_bytes().splitlines()
bits=b''.join(line for line in lines if line and not line.startswith(b'//'))
if len(bits)!=7259344 or set(bits)!=set(b'01'):
    raise SystemExit('Unexpected device or bitstream format')
digest=sha256(int(bits,2).to_bytes(len(bits)//8,'big')).hexdigest()
print('Configuration SHA256',digest)
if digest!='d88664a496bf134a3ca66d4d87430e6d03700ff3653b3f6a1249e2467c85318e':
    raise SystemExit('Different configuration. Check tool version, sources and timing before using it.')

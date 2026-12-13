#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build logs
d=build/dock
mkdir -p "$d"
cp rtl/*.sv constraints/{pins.cst,timing.sdc} "$d/"
sed '/^[[:space:]]*setloc/d' tools/font/src/fnt{00-7F,80-FF}.inc >build/font.asm
nasm -f bin build/font.asm -o build/font.bin
xxd -p -c1 build/font.bin >"$d/font.hex"
echo "c58995c5b7935a48842b6067fd0c4da7ccf0c984290059ceef19d92249d255e2  $d/font.hex" | sha256sum -c -
cp tools/tv80/rtl/core/tv80{_core,_reg,_alu,_mcode,s}.v $d/
sed -i '1i`define TV80_REFRESH' "$d/tv80_core.v"
sed -i '758,767{s/(I == 0)/(R == 0)/;s/<= I[7]/<= R[7]/;}' "$d/tv80_core.v"
sed -i 's/reset_n, clk, wait_n/reset_n, clk, cen, wait_n/;s/wire          cen;/input         cen;/;s/assign    cen = 1;//;0,/^      else$/s//      else if (cen)/' "$d/tv80s.v"
cp tools/examples/USB/usb_serial/src/usb_wrapper.v "$d/"
pasmo --bin firmware/bios.asm $d/bios.bin $d/bios.sym
python3 - "$d" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1])
b=(p/'bios.bin').read_bytes()
assert len(b)<0xdd0
ram=bytearray(65536)
ram[:3]=bytes.fromhex('c300f2')
ram[0xf200:0xf200+len(b)]=b
(p/'ram.hex').write_text(ram.hex(' ').replace(' ','\n')+'\n')
PY

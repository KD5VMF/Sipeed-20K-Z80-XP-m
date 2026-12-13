#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/prepare.sh
cd build/dock
sed '/ usb_wrapper usb/,$d' top.sv >../simtop.sv
echo " assign usbvalid=0; assign usbdata=0; assign txspace=1; endmodule" >>../simtop.sv
python3 - <<'PY'
from pathlib import Path as P
b=b''.join(P('../'+x+'.img').read_bytes()[:524288] for x in 'ABCD')
P('testdisk.hex').write_text(b.hex(' ').replace(' ','\n')+'\n')
PY
verilator -j 12 --binary --timing -Wno-fatal --top-module tb ../simtop.sv tv80*.v disk.sv serial.sv hdd_led.sv ../../tests/model.sv >../../logs/verilator 2>&1
ulimit -c 0
obj_dir/Vtb | tee ../../logs/sim.log
grep -q "A>" ../../logs/sim.log
grep -q "48 KiB checked" ../../logs/sim.log

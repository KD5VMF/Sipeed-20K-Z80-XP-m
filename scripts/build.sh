#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/prepare.sh
cp scripts/build.tcl build/dock/run.tcl
cd build/dock
export QT_QPA_PLATFORM=${QT_QPA_PLATFORM:-offscreen}
"${GW_SH:-gw_sh}" run.tcl 2>&1 | tee ../../logs/gowin.log
python3 ../../scripts/timing.py | tee ../../logs/timing.txt
test -s impl/pnr/board.fs
sha256sum impl/pnr/board.fs

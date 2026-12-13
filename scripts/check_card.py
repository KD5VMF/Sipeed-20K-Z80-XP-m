"""Read only the MBR and four volumes from an image or a verified reader."""
import sys
from pathlib import Path

expected = Path("build/figtronix.img")
if len(sys.argv) != 2:
    raise SystemExit("Usage: python3 scripts/check_card.py IMAGE_OR_WHOLE_CARD")
with expected.open("rb") as src, open(sys.argv[1], "rb") as dst:
    for label, sector, size in [('MBR',0,512)] + [
        (drive,12582912+16384*i,8388608) for i,drive in enumerate("ABCD")
    ]:
        src.seek(sector*512)
        dst.seek(sector*512)
        data = src.read(size)
        if len(data) != size or dst.read(size) != data:
            raise SystemExit(f"Mismatch at {label}, starting LBA {sector}")
        print(label, "matches", size, "bytes")

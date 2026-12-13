# Four CP/M drives on a dedicated MicroSD

[Build guide](build.md) · [Disk geometry](../diskdefs) · [Controller](../rtl/disk.sv)

> [!WARNING]
> **Use a spare SDHC card.** Restoring this whole-card image replaces the partition table and can destroy all existing files. Never apply it to the original dual-system card, a system disk, an SSD or a RAID device. Back up the entire card before changing it.

## Build and inspect

After `make fetch`, run `make card` once. If you already ran `make all`, the image is ready. The generator refuses to replace existing drive images. For a fresh set, preserve the whole build directory under another name first.

```bash
ls -lh build/*.img
du -h build/figtronix.img
cpmls -f fig build/A.img
cpmls -f fig build/B.img
cpmls -f fig build/C.img
fsck.cpm -n -f fig build/D.img
```

The four small files are independent 8 MiB CP/M volumes. The file to restore is **build/figtronix.img**, exactly **6,476,005,376 bytes**. It is sparse on filesystems that support holes. Keep at least 7 GB free if copying it elsewhere. Its logical length preserves the original controller’s fixed 6 GiB offset. Only 32 MiB belongs to CP/M.

| Drive | First 512-byte LBA | Last LBA | Initial contents |
|---|---:|---:|---|
| A | 12,582,912 | 12,599,295 | Operating system, DRI tools, ZSM4, BASIC, HELP and LAB.TXT |
| B | 12,599,296 | 12,615,679 | Assembly workspace, examples and five native programs |
| C | 12,615,680 | 12,632,063 | BBC BASIC, editor, PIP, STAT and source listings |
| D | 12,632,064 | 12,648,447 | Empty formatted workspace |

## Write and verify

1. Identify a dedicated 8–32 GB SDHC card by comparing `lsblk -o NAME,PATH,SIZE,MODEL,SERIAL,TRAN,RM,MOUNTPOINTS` before and after insertion. Stop if the target is uncertain.
2. In **GNOME Disks** select the card by model and size. Unmount any mounted volumes. Choose **Restore Disk Image** for the entire card and select `build/figtronix.img`. Review the target again before authorizing the write. Wait for completion, safely eject, then reinsert it in the reader. Decline any format prompts.
3. Before first boot, set CARD to the verified **whole-card** device, preferably a stable by-id path. From the checkout, use the read-only comparison below. It compares the MBR and every byte of all four volumes. It skips unused space. If access is denied, use an account with read access to that removable device.

```bash
python3 scripts/check_card.py "${CARD:?set CARD to the verified whole card}"
```

4. Expect five matches. Eject safely and insert the card into the powered-down Dock. Continue with [SRAM loading](build.md#bring-up-the-dock).

The comparison is for initial provisioning. Once CP/M writes files the volumes will differ. Back up your working card before upgrading. Do not accept a desktop offer to repair, expand, initialize or format the volume.

## How boot works

The generated MBR marks the aggregate 32 MiB extent with type 0xDA. The controller addresses it directly. There is no FAT lookup. Each volume begins with the eight ASCII bytes `FIGZ80V1` and a zero-based drive byte. A’s offset 512 contains 5,632 bytes of CCP and BDOS. All four signatures must pass before the BIOS loads those 44 records.

Each drive has 512 tracks × 128 records × 128 bytes. One track is reserved. The allocation block is 4 KiB, with 512 directory entries. A normal write updates one quarter of a 512-byte sector. The disk engine requires a matching read and rejects writes to track zero. The SD engine checks the write response, waits for completion and verifies by reading back. A power cut during a directory update can still lose files.

The original machine placed these drives beyond existing DOS partitions. This guide creates a dedicated card so it never needs to infer another card’s free space. The physical Dock used the original layout. The new whole-card packaging has been tested at file level and through the simulated volume data.

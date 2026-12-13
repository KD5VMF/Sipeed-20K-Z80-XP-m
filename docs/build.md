# From a Linux checkout to the first prompt

[Home](../README.md) · [Card layout](card.md) · [Hardware notes](design.md) · [Lab](../lab/)

## What to put on the bench

- Sipeed Tang Primer 20K **Dock** and GW2A-LV18PG256C8/I7 core board. Confirm the board label, orientation and [pin constraints](../constraints/pins.cst) against your [Dock documentation](https://wiki.sipeed.com/hardware/en/tang/tang-primer-20k/primer-20k.html).
- A data cable for the Dock programmer. For native USB serial, use a second data cable to a USB host and set **OTG to DEVICE** before connecting it.
- An HDMI monitor that accepts 1280 × 720 at 60 Hz. HDMI displays text. Input comes from either serial interface.
- A dedicated 8–32 GB SDHC card, a card reader and a backup of anything you need from the card. See [media preparation](card.md).
- A Linux x86-64 machine for the build. You can simulate before buying hardware.

## Install the tools

The reference build used Ubuntu 24.04, Gowin Education **V1.9.11.03 (81398)**, Verilator 5.020, Pasmo 0.5.3, cpmtools 2.23 and openFPGALoader 0.12.0.

```bash
sudo apt update
sudo apt install git make build-essential python3 python3-serial nasm xxd \
  pasmo cpmtools verilator openfpgaloader usbutils
git clone https://github.com/KD5VMF/Sipeed-20K-Z80-XP-m.git
cd Sipeed-20K-Z80-XP-m
make fetch
```

The fetcher installs detached, pinned Git checkouts under `tools/`. Inspect [sources.lock](../sources.lock) and [the terms of the upstream software](sources.md) first. If a checkout differs, the script stops. Preserve your changes by moving that directory aside.

For hardware compilation, install the Linux Education edition from [Gowin](https://www.gowinsemi.com/en/support/download_eda/) under its license. The supplied USB wrapper contains encrypted IP. The open-source simulation substitutes a test interface for it.

```bash
# Adjust this one path to your installation. Use an absolute path.
export GW_SH="$HOME/Gowin/IDE/bin/gw_sh"
test -x "$GW_SH"
```

If `gw_sh` is on PATH, leave GW_SH unset. The script sets Qt to offscreen mode by default. On the reference Ubuntu installation, the following per-command workaround resolved a bundled FreeType conflict.

```bash
LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libfreetype.so.6 make fpga
```

## Simulate the boot

From the project root after `make fetch`, run

```bash
make card
make sim
```

This builds **local** files only. Expect the BIOS banner, 24 progress marks, `48 KiB checked`, the drive summary and `A>`. Verilator prints its finish message immediately after the prompt. Check `logs/verilator` for compilation errors and `logs/sim.log` for the transcript.

The test uses the synthesized design’s Z80 source, BIOS and record controller with a behavioral sector model containing the first 512 KiB of each volume. The testbench shortens the initial counter delay, observes console writes and skips physical HDMI, USB and SPI. It stops on a storage error or timeout.

## Build and compare

```bash
make fpga
make verify
```

The first command assembles the BIOS, initializes RAM, copies patched TV80 sources, generates the character ROM, and invokes Gowin synthesis, placement and routing. Review `logs/gowin.log`, `logs/timing.txt` and `build/dock/impl/pnr/board.rpt.txt`. The timing check fails if reported setup or hold violations remain.

The second command compares the binary configuration payload against the deployed reference, ignoring textual .fs comments. A different tool release or design change may yield another hash. Investigate a difference before using the output. See [verification details](design.md#verification).

On a fresh checkout, `make all` performs fetch, card, sim, fpga and verify in order. Use individual targets for subsequent builds. Rebuilding the FPGA never requires recreating your working disk.

## Bring up the Dock

1. [Prepare and verify the dedicated MicroSD](card.md), then insert it with the board powered down. Connect HDMI and the programmer. Disconnect unrelated FPGA programmers for the first test.
2. Identify the programmer and its interfaces. Check access permissions before proceeding. Use the serial number from **your** device.
3. Confirm a single matching JTAG device. The reference reports Gowin GW2A(R)-18(C), ID `0x81b`, instruction register length 8. The ID alone cannot distinguish Dock wiring. Stop if the hardware or target is ambiguous.

```bash
lsusb
ls -l /dev/serial/by-id/
openFPGALoader --list-boards | grep -w tangprimer20k
# Set PORT to the programmer UART symlink you identified above.
udevadm info -q property -n "${PORT:?set PORT first}" | grep '^ID_SERIAL'
# Set SERIAL to its exact ID_SERIAL_SHORT value, retaining spaces.
openFPGALoader -b tangprimer20k --ftdi-serial "${SERIAL:?set SERIAL first}" --detect
```

4. Open the identified debugger UART or OTG serial device at **115200 8N1**, local echo off, flow control off, Enter sending CR. The debugger UART was the second FTDI interface on the reference board. The OTG cable goes to a PC or phone running a terminal with ANSI color support.
5. With the board idle, load volatile SRAM. This resets the current session.

```bash
openFPGALoader -b tangprimer20k --ftdi-serial "${SERIAL:?}" -m build/dock/impl/pnr/board.fs
```

6. Wait about five seconds. Look for the green POST and the prompt. Type `DIR`, `STAT DSK:` and `HELP`. Try the [assembly example](../README.md#your-first-five-minutes). To test persistence, use a fresh name on D, copy a file with PIP, wait for activity to stop, reload SRAM and read it back with TYPE.

## Persistent use and recovery

SRAM configuration is temporary. After power loss, the previous flash configuration loads. Keep a known-good .fs, the original flash backup and the verified recovery procedure for your exact flash chip before committing a new image.

The development Dock used an XT25F64 with ID `0b4017` and a separate board-specific SPI programmer. The original flash was read twice, the configuration area programmed and the entire 8 MiB independently compared before reset. That programmer depends on a specific chip, board and prior image. This public workflow ends at SRAM. For permanent installation, use a flash method explicitly supported for your exact board and chip, verify the resulting contents, then check cold boot with the card inserted. The [official examples](https://github.com/sipeed/TangPrimer-20K-example) provide board references. An SRAM load of a known-good build remains the first recovery step if JTAG is accessible.

## Troubleshooting

| Symptom | Check |
|---|---|
| No HDMI signal | Try direct 720p60 input, a known-good cable and the debugger console. Verify the exact Dock pin list and PLL report. |
| USB port went away | FPGA reload can force re-enumeration. Check DEVICE mode and a data cable, reopen the new port and press Enter. |
| Escape codes or wrong color | Choose ANSI true color, foreground #24FF52 on black. Local echo causes doubled characters. |
| SD error | Power off, check insertion and compare the four signatures. A file copied to FAT cannot satisfy the raw LBA mapping. |
| The prior design returns | Expected after an SRAM-only load and power cycle. |
| BASIC cannot load a .BAS file | These are numbered text listings. LOAD expects a tokenized .BBC file. See the [lab guide](../lab/). |

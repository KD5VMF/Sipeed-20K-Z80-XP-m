# How the Dock becomes a Z80 computer

[Top level](../rtl/top.sv) · [BIOS](../firmware/bios.asm) · [Constraints](../constraints/) · [Lab](../lab/)

## From reset to A>

1. **Start video.** A counter on the 27 MHz oscillator releases the display PLL and USB3317 RESETB after approximately 2.43 ms. Generating this pulse independently of the PHY clock allows the PHY to start even when its own clock is stopped.
2. **Release the interfaces.** The USB wrapper leaves reset around 155 ms. At about 311 ms the CPU starts with an instruction at 0000h that jumps to F200h. Its clock enable pulses every fourth board clock.
3. **Start the console.** The cold BIOS gives the host roughly 2.5 seconds to reopen serial, sends an ANSI color request and clears the screen. HDMI receives ordinary characters through a separate path. Enter reapplies the serial palette.
4. **Test memory.** Two passes write and verify the high address byte XOR the low byte, then the complement. Each progress mark means 4 KiB checked. The 48 KiB test region excludes low memory, upper system space and the stack. A mismatch halts boot.
5. **Load CP/M.** The BIOS checks disk status, reads the system records, installs the warm-start and BDOS vectors and enters the command processor. Warm starts reload the system without clearing the console or running POST again.

## Programmer’s map

| Address | Role |
|---|---|
| 0000h / 0005h | Warm start / BDOS entry jump |
| 0080h | Default DMA buffer and command tail |
| 0100h | Transient .COM entry |
| 1000h–CFFFh | Cold-test range, reusable by applications |
| DC00h | Console command processor |
| E406h | BDOS entry |
| F200h–FFFFh | Custom BIOS, drive tables, buffers and high stack |

The 62K CP/M system distribution runs in 64 KiB physical RAM. The 64 KiB array is initialized by the FPGA configuration, with the firmware in its high addresses. There is no DDR3 controller in this build.

| Decimal port | BIOS contract |
|---|---|
| 0 | Read bit 0 for input pending and bit 1 for debugger TX ready |
| 1 | Read a character or write mirrored console text |
| 2 | Write terminal controls to serial only |
| 10 | Select drive 0–3 |
| 11, 12 | Track low byte and high bit |
| 13 | Record within track, 0–127 |
| 14 | Write 1 for read or 2 for commit. Read 0 ready, 1 busy or FFh error |
| 15 | Transfer the selected 128-byte record |

Use CP/M file services to manipulate files. Raw port writes bypass the filesystem.

## Video and serial

The [terminal](../rtl/terminal.sv) renders 80 × 25 characters. Each 8 × 8 glyph expands to 16 × 24 pixels. The resulting 1280 × 600 text area sits between two 60-line margins in 720p60. The 74.25 MHz pixel domain uses a 5× fast clock for 10-bit serialization. The color is RGB 36, 255, 82 on black.

The two serial receivers share a 255-byte usable input queue. The debugger wins simultaneous input. Use one keyboard at a time. Output goes to the debugger, OTG when its FIFO has space, and the hardware terminal for text. A stalled USB client can miss output. The HDMI parser supports a small set of terminal controls.

## Verification

| Check | Result and scope |
|---|---|
| Reference hardware | [Physical HDMI capture](../evidence/flash11-hdmi.png) after flash reload. The operator also confirmed automatic OTG display in the approved SRAM build. |
| Independent flash read | Full 8 MiB SHA-256 `2cb6965782a2d3192c469eaddf53aad9d5e05e0261b76b8f623afb06afeffe1d` including erased padding |
| Source rebuild | With Gowin Education V1.9.11.03, all 907,418 configuration bytes match the tested .fs after removing comments. [Verify locally](../scripts/payload.py). |
| Static timing | [Reference report](../evidence/green11c-timing.txt) covers 27 MHz system, 60 MHz USB and 74.25 MHz pixel domains. The asynchronous clock groups exclude cross-domain paths. |
| Simulation | The new disk data reaches A> using the TV80 and BIOS with a reduced SD model. No physical I/O is inferred from this test. |
| Lab | [Measured times](../evidence/times.txt) came from the original CP/M hardware sessions. The native programs there were built with ZSM4 and LINK. The new image assembles equivalent flat binaries with Pasmo. |

The independent flash read and reset are separate from a full power-off test. Retest after changing the toolchain, board revision, storage device or clock constraints.

### Routing caveat

Gowin reported PR1014 for `ulpi_clk_d`, which uses generic routing. The tested configuration worked on the reference Dock, but the warning identifies possible clock skew. Inspect the timing report and verify USB reconnects on your own board, particularly after changes to placement. The design uses 44 of 46 block RAMs, so check memory inference before adding larger buffers.

### Reproduce the checks

Run `make verify` on the routed build. The expected SHA-256 over the binary .fs payload, without comment lines or NOR padding, is `d88664a496bf134a3ca66d4d87430e6d03700ff3653b3f6a1249e2467c85318e`. Different timestamps in vendor comments can change the whole-file hash while the bits remain identical. [Physical boot text](../evidence/boot.txt) is the debugger transcript with ANSI escapes removed. The [simulation transcript](../evidence/simulation.txt) is recorded separately.

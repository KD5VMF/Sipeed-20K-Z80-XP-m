# Sources and credits

[Exact commits](../sources.lock) · [Fetcher](../scripts/fetch.sh) · [Build transformations](../scripts/prepare.sh)

The repository contains the integration source and fetches the components below from their upstream repositories. Generated images, proprietary tools, the encrypted USB wrapper, application binaries and private flash dumps are excluded from Git. Read the notices at the pinned revisions before building or sharing derived files.

| Input | What the build uses | Attribution and changes |
|---|---|---|
| [TV80](https://github.com/hutch31/tv80/tree/66a131c38d05ef58b3d8c4f1507a72e6e4aa5d65) | Five Verilog core files | Guy Hutchison, based on Daniel Wallner’s T80. MIT-style notice in source. Enable refresh, correct LD A,R sign and zero flags, and gate the wrapper with the CPU enable. |
| [8088 BIOS fonts](https://github.com/skiselev/8088_bios/tree/ce2ac99f7622853ade69ae26fdf27fe3c27a9a5d/src) | fnt00-7F.inc and fnt80-FF.inc only | Sergey Kiselev’s project credits kbd alt-8x8. GPL-3.0-or-later notices in the font files. Remove the setloc directive and assemble the glyph data with NASM. |
| [Sipeed examples](https://github.com/sipeed/TangPrimer-20K-example/tree/e469df4c0c9c41824f405a8515decf24ef1e8e6f/USB/usb_serial) | USB serial wrapper and ULPI wiring reference | Sipeed and upstream IP owners. Encrypted vendor modules remain in the upstream wrapper. The top level drives F10 independently to reset the PHY. |
| [z80pack disk library](https://github.com/udo-munk/z80pack/tree/91fd28eb04e675c2127df88ed3f40675e15282e2/cpmsim/disks/library) | cpm22-62khd.dsk and cpm22-1.dsk | CP/M system records and utilities from Digital Research. The original disk BIOS is replaced by this project’s BIOS. See the [CP/M license notice](https://www.cpm.z80.de/license.html) and applicable application notices. |
| [ZSM4](https://github.com/hperaza/ZSM4/tree/96a9ac1081172e1c08291521b77d2a715ec59c8b) | bin/zsm4.com | Hector Peraza and earlier authors. GPL-2.0-or-later, unchanged executable. |
| [BBCZ80](https://github.com/rtrussell/BBCZ80/tree/1e932b5ad88e13edda54c785d0ce26ff6fa42089) | bin/cpm/BBCBASIC.COM | Richard T. Russell, [license](https://github.com/rtrussell/BBCZ80/blob/1e932b5ad88e13edda54c785d0ce26ff6fa42089/licence.txt). Unmodified interpreter installed as BASIC.COM. See the upstream naming notice. |

The HDMI work builds on [Terence Ang’s Tang Primer 20K starter](https://github.com/terenceang/tang-primer-20k-starter) via the earlier FigTroniX XT project. The [MIT notice](../rtl/VIDEO-LICENSE) accompanies the video code. The CP/M version adds the scrolling text terminal, green palette and startup sequencing. [tang_computer](https://github.com/kami4ka/tang_computer) was a reference for the USB3317 RESETB pin and oscillator-based reset pulse.

The upstream licenses apply to their respective components. No new blanket license is assigned here.

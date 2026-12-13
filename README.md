![FigTroniX Z80 • CP/M 2.2 on the Sipeed Tang Primer 20K Dock](docs/masthead.svg)

<p align="center"><b>6.75 MHz TV80 &nbsp; · &nbsp; 64 KiB BRAM &nbsp; · &nbsp; 720p HDMI &nbsp; · &nbsp; USB serial &nbsp; · &nbsp; 4 × 8 MiB</b></p>
<p align="center"><a href="docs/build.md">Build the computer</a> &nbsp; / &nbsp; <a href="docs/card.md">Prepare the card</a> &nbsp; / &nbsp; <a href="lab/">Run the lab</a> &nbsp; / &nbsp; <a href="docs/design.md">Explore the hardware</a></p>

**Build a CP/M computer that fits in a single FPGA.** Turn it on, watch a real memory test run in green phosphor colors, then assemble a Z80 program or write BASIC at the console. The CPU, 64 KiB memory, disk controller and video terminal live on the Dock. A PC or phone provides the keyboard through a USB serial terminal. Once configured, the FPGA runs the operating system itself.

![Actual HDMI capture after reloading the verified BIOS 1.1 flash image](evidence/flash11-hdmi.png)

*Physical HDMI capture from KD5VMF’s Dock after a verified flash reload. BIOS 1.1 checks 48 KiB of transient RAM in two passes before entering CP/M.*

## Start here

| If you want to… | Start with |
|---|---|
| Build from a clean Linux checkout | [Tools, dependencies and exact build commands](docs/build.md) |
| Inspect the system without a board | [Verilator boot test](docs/build.md#simulate-the-boot) |
| Create the four drives | [Dedicated MicroSD image and verification](docs/card.md) |
| See your first green prompt | [SRAM loading and serial setup](docs/build.md#bring-up-the-dock) |
| Write code | [Five assembly projects and five BASIC programs](lab/README.md) |
| Modify the BIOS or RTL | [Memory map, I/O, clocks and reset path](docs/design.md) |
| Track the dependencies | [Sources, credits and licensing](docs/sources.md) |

> [!IMPORTANT]
> Target **Tang Primer 20K with Dock**, GW2A-LV18PG256C8/I7. Use a spare **8–32 GB SDHC** card. Writing the whole-card image replaces the card’s partition table and data. The build commands only create files.

## Quick build

On Ubuntu with the [prerequisites](docs/build.md#install-the-tools) installed and Gowin Education configured, run

```bash
git clone https://github.com/KD5VMF/Sipeed-20K-Z80-XP-m.git
cd Sipeed-20K-Z80-XP-m
make all
```

A fresh build fetches six pinned inputs, creates the CP/M volumes, boots the simulation, routes the FPGA design, checks timing and compares its configuration payload with the hardware reference.

| Output | Use |
|---|---|
| `build/figtronix.img` | Write this **whole-card image** to the spare MicroSD |
| `build/dock/impl/pnr/board.fs` | Load this configuration into FPGA SRAM |
| `logs/sim.log` and `logs/timing.txt` | Check the simulated prompt and routing results |

[Follow the bring-up guide](docs/build.md#bring-up-the-dock) before programming. No XT checkout or pre-existing DOS partition is required.

## Your first five minutes

| Drive | Contents | Try it |
|---|---|---|
| **A** · System | CP/M utilities, help, assemblers, editors and debuggers | `HELP` or `TYPE LAB.TXT` |
| **B** · Assembly | ZSM4, ASM, LINK, LOAD and native benchmarks | `B:` then `RAMSCAN` |
| **C** · BASIC | BBC BASIC V5 and five numbered source listings | `C:` then `BASIC` |
| **D** · Workspace | A fresh volume for your files | `A:` then `PIP D:=B:HELLO.ASM` |

<table><tr><th>Assemble and link on B</th><th>Write a program on C</th></tr><tr><td valign="top"><pre>B:
ZSM4 =ZHELLO
LINK ZHELLO
ZHELLO</pre></td><td valign="top"><pre>C:
BASIC
10 FOR I=1 TO 5
20 PRINT I,I*I
30 NEXT I
RUN
SAVE "SQUARES.BBC"
QUIT</pre></td></tr></table>

The five BASIC examples ship as editable `.BAS` listings. [Create the tokenized .BBC files](lab/README.md#install-the-basic-examples) before using LOAD.

## Inside the machine

```mermaid
flowchart LR
  CPU[TV80 Z80] <--> RAM[64 KiB BRAM]
  CPU <--> IO[BIOS I/O ports]
  IO <--> SD[Sector buffer] <--> CARD[MicroSD A through D]
  IO <--> UART[Debugger UART]
  IO <--> PHY[USB3317 OTG serial]
  IO --> TEXT[80 x 25 terminal] --> HDMI[HDMI 720p]
```

| Measured on the reference build | Result |
|---|---|
| Logic | 4,419 / 20,736 |
| Block RAM | 44 / 46 |
| PLLs | 1 / 4 |
| Constrained setup / hold violations | 0 / 0 |
| Cold start to prompt after SRAM loader returned | About 4.7 seconds |

[Timing summary](evidence/green11c-timing.txt) · [Hardware benchmarks](lab/README.md#results-on-the-675-mhz-dock) · [Verification scope](docs/design.md#verification)

Built by **KD5VMF** with the [upstream projects credited here](docs/sources.md).

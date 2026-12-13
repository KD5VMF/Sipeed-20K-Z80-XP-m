# FigTroniX Z80 test lab

Type `TYPE A:LAB.TXT` from CP/M. The five native executables on B have matching ZSM4 source (.MAC) and flat executables. To work on your own copy without changing the originals, use the following sequence from B with a new name.

    PIP MYBLIT.MAC=BLIT.MAC
    ED MYBLIT.MAC
    ZSM4 =MYBLIT
    LINK MYBLIT
    MYBLIT

## Install the BASIC examples

C contains **numbered .BAS text files**. The interpreter saves tokenized **.BBC files**. Here are two ways to get from one to the other.

### By hand

1. Read the [CRYSTAL listing](basic/CRYSTAL.BAS) or type `TYPE C:CRYSTAL.BAS` at the CP/M prompt.
2. Switch to `C:`, run `BASIC`, then type `NEW` and enter each numbered line. If pasting, send CR at the end of each line and wait for the prompt. Keep local echo off.
3. Enter `RUN`. Expect a triangle and **99 lit cells**. Use `SAVE "CRYSTAL.BBC"` with a fresh name, then `NEW`, `LOAD "CRYSTAL.BBC"` and `RUN` to verify. Use `LIST` to edit and `QUIT` to exit.

### Upload all five over the debugger

Use the debugger UART identified during [bring-up](../docs/build.md#bring-up-the-dock). First switch CP/M to **C>**, close your serial client and leave OTG input idle. From the Linux checkout, set FIG_PORT to the exact UART symlink on your machine. The following command sends keystrokes to that port. Check its identity before running it.

```bash
export FIG_PORT="${PORT:?set PORT to your verified debugger UART}"
python3 scripts/basiclab.py SIEVE PI SORT CRYSTAL SCOPE
```

The script checks for existing names, enters BASIC, sends each line, tests RUN, saves to C, reloads and runs again. It expects a fresh workspace with no .BBC files of the requested names. To resume after interruption, return to C> and specify only the missing programs. Keep Python assertions enabled. Logs are stored locally in logs/.

| Source | What to look for |
|---|---|
| [SCOPE](basic/SCOPE.BAS) | Sine and cosine traces and a unit-circle error check |
| [CRYSTAL](basic/CRYSTAL.BAS) | Rule 90 with two alternating rows |
| [SIEVE](basic/SIEVE.BAS) | Count and largest prime through 2000 |
| [PI](basic/PI.BAS) | 1,000 floating-point corrections |
| [SORT](basic/SORT.BAS) | A permutation of 257 integers sorted and checked |

## Run native benchmarks

Switch to B and type a program name. The generated card already includes the .COM programs, so no upload is required. After closing your terminal at **B>**, the following optional host command runs all five and measures the intervals. DISKTEST creates and removes a temporary file on D.

```bash
python3 scripts/bench.py RAMSCAN BLIT CRC16 DISKTEST SPRINT
```

## Measurement

The host records monotonic time between ASCII brackets on the debugger UART. The FPGA performs the workload. Serial and host scheduling introduce uncertainty, especially for short intervals. Launch, initial loading and warm boot are outside the interval. Plotting includes text output. BASIC timings below use the reloaded files.

RAMSCAN writes 4000h through BFFFh in the transient area twice. Only use it on this dedicated 62K CP/M layout. BLIT checks only the last destination block. SPRINT checks the final accumulator after a wrapping addition loop, so it cannot detect every fault. CRC16 checks each independent vector. DISKTEST uses CP/M user space on D, checks for an existing FTXBENCH.TMP and skips it. An interrupted test may leave the file. Inspect before removing. Its interval includes close, reopen, readback and deletion, excluding initial creation. These are functional samples, not exhaustive diagnostics.

## Results on the 6.75 MHz Dock

|Program|Seconds|Check|
|---|---:|---|
|RAMSCAN|1.003|Both 32 KiB passes matched|
|BLIT|3.300|4096 bytes matched|
|CRC16|2.321|29B1 for all vectors|
|DISKTEST|0.673|8192 bytes matched, scratch file removed|
|SPRINT|16.157|HL returned to 1234h|
|SIEVE|8.806|303 primes, last 1999|
|PI|7.140|3.14159265|
|SORT|17.212|1070 shifts, every index correct|
|CRYSTAL|7.634|99 lit cells|
|SCOPE|6.254|Sum of absolute unit circle errors below 0.0001|

[Hardware timings](../evidence/times.txt) include two runs per BASIC program. Run python3 scripts/checklab.py at A> to compare stored assembly listings, check BASIC filenames and confirm scratch cleanup and catalog contents.

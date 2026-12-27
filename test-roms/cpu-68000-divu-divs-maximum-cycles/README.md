# Test ROM: DIVU and DIVS time against the operands

Note: [DIVU and DIVS timing](../../cpu/68000/divu-divs-maximum-cycles.md) (`cpu-68000-divu-divs-maximum-cycles`).

Licence: the ROM source, build files and built ROM are MIT; this README is prose, under CC BY 4.0 (see the [README licence table](../../README.md#licence)).

## Question

Does the time of DIVU and DIVS with a data register source depend on the operands by far more than the manual's "less than 10 percent" between the best and worst case? The manual lists DIVU as 140 clock periods and DIVS as 158; the emulators give DIVU 76 to 136 and DIVS 122 to 156, depending on the operands.

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.189, Table D-4 (PDF 209), with its note on divide timing. Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

The ROM times each instruction with two operand pairs, the ones the emulators make the slowest and the fastest case without overflow, and compares the two times. The manual allows them to differ by at most 10 percent of the worst case, 14 clock periods for DIVU and 16 for DIVS; the emulators make them differ by 60 and 34.

| Case | Dividend | Divisor | Quotient | Emulator time |
| --- | --- | --- | --- | --- |
| DIVU slow | $00000000 | $0001 | 0 | 136 |
| DIVU fast | $FFFEFFFF | $FFFF | $FFFF | 76 |
| DIVS slow | $FFFFFFFF (−1) | $7FFF | 0 | 156 |
| DIVS fast | $00007FFF | $0001 | $7FFF | 122 |

## What the ROM does

1. Handles TMSS: if the low four bits of the version register at $A10001 are not zero, it writes 'SEGA' to $A14000.
2. Writes the result block in work RAM with code 0 (not finished), and records the version register byte.
3. Holds the Z80 in reset, so it makes no access to the 68000 bus during the timing.
4. Reads the VDP status until it shows no DMA running (no time limit, as in the [example ROM](../cpu-68000-move-byte-to-an-illegal/README.md#what-the-rom-does)), writes every VDP register, 0 to 23 (as the example, but with the V interrupt on), and sets the whole palette to blue.
5. Runs seven loops, each for 30 frames counted by the V interrupt, and records how many iterations each completed. Every iteration reloads the dividend into D0 (`MOVE.L D4,D0`) and then runs one item: nothing (base), one `NOP`, two `NOP`s, or `DIVU.W D5,D0` or `DIVS.W D5,D0` with the operands of one case above.
6. Converts each count to clock periods (below), checks the two-NOP loop, and classifies the two spreads (slow minus fast).
7. Every exception vector from 2 to 63 has its own stub (divide by zero included, though no divisor is zero); a stray exception records its vector and shows magenta.

### Method and resolution

A loop that runs for a fixed time completes a number of iterations C inversely proportional to its iteration time. With R(C) = $FFFFFFFF / C, R is proportional to the iteration time, and one NOP adds 4 clock periods, so an item's time is 4 × (R(item) − R(base)) / (R(one NOP) − R(base)). The ROM computes this in sixteenths of a clock period. Time taken by the V interrupt, and any other delay that grows with elapsed time, scales every loop alike and cancels. The two-NOP loop is the control: it must come out at 8 clock periods within half a clock period, or the result is white. An item's time is the divide instruction alone, its opcode fetch included, which is what Table D-4 lists (with no extra time for a data register source).

Each count is uncertain by one iteration in at least 20,000, and the NOP step R(one NOP) − R(base) is about 4,500 units, so each time is resolved to about 0.01 clock periods, finer than the sixteenth in which it is recorded. A bus delay that does not grow evenly with time could still move one value: [Genesis Plus GX](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.c#L10-L17) models a 2-clock 68000 bus refresh delay about every 126 clock periods, taken between instructions, so a long divide can skip one; that would move a value by about 2 clock periods. The answers differ by far more: a spread of at most 14 (DIVU) or 16 (DIVS) against 60 and 34. The splits are placed between them, at 37 for DIVU and 25 for DIVS, and a match to the emulator values allows 3 clock periods.

## Expected result for each answer

| Screen | Code | DIVU spread | DIVS spread | Meaning |
| --- | --- | --- | --- | --- |
| Green | 1 | under 37 | under 25 | The time hardly depends on the operands: matches the manual (DIVU 140, DIVS 158, less than 10 percent between best and worst case). |
| Red | 2 | 37 or more | 25 or more | The time depends on the operands, and all four times are within 3 clock periods of 136, 76, 156 and 122. Differs from the manual. [Genesis Plus GX UseDivuCycles](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L11-L48) and [UseDivsCycles](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L50-L91), [BlastEm divu](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k_core_x86.c#L1767-L1792) and [divs](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k_core_x86.c#L1794-L1885) give exactly these four times for these operands; the SingleStepTests vectors from MAME's microcoded core ([DIVU](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/DIVU.json.bin), [DIVS](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/DIVS.json.bin)) agree with the Genesis Plus GX model on every register-source vector, as the note says. |
| Yellow | 3 | 37 or more | 25 or more | The time depends on the operands, but at least one time is more than 3 clock periods from the emulator value. Differs from the manual and from the emulators. |
| Cyan | 6 | mixed | mixed | One instruction's spread is above its split and the other's is not. |
| White | 5 | | | The control failed: a count under 1,000, a NOP that did not slow the loop, a divide faster than the base loop, or two NOPs not within 7.5 to 8.5 clock periods. The question is not answered. |
| Magenta | 4 | | | An unexpected 68000 exception was taken; its vector is recorded. |
| Blue | 0 | | | The test did not finish. |

Green is decided by the spread alone. A console that gives green with times far from 140 and 158 still matches the manual's claim of a near-constant time; the recorded times show how far off the absolute figures are.

## Result in work RAM

For automated readers, the ROM writes a block at $FF0000. Values are big-endian, as the 68000 sees them (some emulators show work RAM with the bytes of each word swapped). Times are in sixteenths of a clock period (x16: 2176 is 136 clock periods).

| Offset | Size | Contents |
| --- | --- | --- |
| $00 | long | 'ERRT' ($45525254): the block is valid |
| $04 | word | result code, as in the table above |
| $06 | word | vector number of an unexpected exception, 0 if none |
| $08 | word | frames per loop (30) |
| $0A | word | version register byte ($A10001): region and model bits |
| $0C | long | iterations, base loop |
| $10 | long | iterations, one NOP |
| $14 | long | iterations, two NOPs |
| $18 | long | iterations, DIVU slow |
| $1C | long | iterations, DIVU fast |
| $20 | long | iterations, DIVS slow |
| $24 | long | iterations, DIVS fast |
| $28 | word | two NOPs, x16 (128 expected) |
| $2A | word | DIVU slow, x16 |
| $2C | word | DIVU fast, x16 |
| $2E | word | DIVS slow, x16 |
| $30 | word | DIVS fast, x16 |
| $32 | word | DIVU spread (slow minus fast), x16, signed |
| $34 | word | DIVS spread (slow minus fast), x16, signed |

The counts let a reader redo the arithmetic: R = 4294967295 / count, and time = 4 × (R(item) − R(base)) / (R(one NOP) − R(base)).

## Build

Needs GNU binutils for m68k (`m68k-elf-as`, `m68k-elf-ld`, `m68k-elf-objcopy`) and a POSIX shell with `od`, `awk` and `dd`. Other tool names can be passed as `AS`, `LD` and `OBJCOPY`.

```
./build.sh
```

The script writes `build/rom.bin` (8 KiB, header checksum filled in) and prints its SHA-256. The build uses no timestamps or paths, so it is reproducible. Two builds from clean copies with GNU Binutils 2.47 both gave:

```
b9df0a64a129ccd4a1aac19ee1a8fb3ba9d09678ece3dc9d95d049848b4a1fda  build/rom.bin
```

Known-good builds (the binutils version and the full SHA-256 that two identical builds gave with it):

- GNU Binutils 2.47 (`m68k-elf-as --version`: 2.47.20260726, Homebrew `m68k-elf-binutils`): `b9df0a64a129ccd4a1aac19ee1a8fb3ba9d09678ece3dc9d95d049848b4a1fda`

Another binutils version may encode the same source differently. If your hash matches no known-good line, follow [the guide's steps](../README.md#toolchain-version-and-the-expected-hash): build twice, and add a known-good line for your version in the pull request that adds your result. A results row's ROM SHA-256 must match a known-good line. Installing the toolchain is covered in [the guide](../README.md#installing-the-gnu-binutils-toolchain). `build/` is not committed.

## Run it on hardware

Build the ROM (or take a build whose SHA-256 matches the one above), write it to a flash cart and power the console on. The test takes about 4 seconds (3.5 on NTSC, 4.2 on PAL) with a blue screen, then shows the result colour. Green (code 1) would match the manual; red (code 2) is the emulators' answer. The method does not depend on the region or the frame rate. If the cart or a debugger can show work RAM, report the four times at $FF002A to $FF0031; they also settle the absolute figures (for example whether the slow DIVU is 136 or 140).

To report a run, add a row to the results table below by pull request, or open an issue in this repository with the "Add or upgrade evidence" form (Issues, then New issue). Give the console model and revision, region, cart and firmware, the first eight digits of the ROM's SHA-256, the colour and code, and the recorded values, as the [guide](../README.md#reporting-results) lists.

## Results

Both emulators give red, code 2: the times are 136, 76, 156 and 122 clock periods to within a sixteenth (BlastEm 1.0.0 is one sixteenth under each; MAME 0.289 is exact apart from the slow DIVU). Not yet confirmed on hardware.

The rows below are emulator runs. An emulator row shows only what that emulator does; it distinguishes emulators, is not evidence about a console and does not change the note's grade. Only a run on a real console can raise the note to `test-rom`. Add a row for each run, with a pull request. Times are in sixteenths of a clock period.

| Console model and revision | Region | Cart | Emulator and version | ROM SHA-256 (first 8) | Result | Two NOPs ($28) | DIVU slow ($2A) | DIVU fast ($2C) | DIVS slow ($2E) | DIVS fast ($30) | Date | Reported by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| | | | BlastEm 1.0.0, default model (md1va3) | b9df0a64 | Red, code 2 | 128 | 2175 | 1215 | 2495 | 1951 | 2026-12-27 | secretchoochoo |
| | | | MAME 0.289, `genesis` | b9df0a64 | Red, code 2 | 128 | 2175 | 1216 | 2496 | 1952 | 2026-12-27 | secretchoochoo |

No console results yet.

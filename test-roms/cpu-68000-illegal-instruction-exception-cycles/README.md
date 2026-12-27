# Test ROM: TRAP against illegal instruction exception time

Note: [Illegal instruction exception processing takes 34 clock periods](../../cpu/68000/illegal-instruction-exception-cycles.md) (`cpu-68000-illegal-instruction-exception-cycles`).

Licence: the ROM source, build files and built ROM are MIT; this README is prose, under CC BY 4.0 (see the [README licence table](../../README.md#licence)).

## Question

Does entering the TRAP #n exception take 4 clock periods longer than entering the illegal instruction exception, as the manual's table lists (38 against 34), or the same time, as the emulators give (34 for both)?

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.195, Table D-14 (PDF 215), exception processing times. Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

The table's illegal instruction figure, 34, is not disputed: the manual and the emulators agree on it. The disputed figure is TRAP. The ROM therefore measures the difference between the two, which does not depend on the time of the rest of the loop or of the handler.

## What the ROM does

1. Handles TMSS: if the low four bits of the version register at $A10001 are not zero, it writes 'SEGA' to $A14000.
2. Writes the result block in work RAM with code 0 (not finished), and records the version register byte.
3. Holds the Z80 in reset, so it makes no access to the 68000 bus during the timing.
4. Reads the VDP status until it shows no DMA running (no time limit, as in the [example ROM](../cpu-68000-move-byte-to-an-illegal/README.md#what-the-rom-does)), writes every VDP register, 0 to 23 (as the example, but with the V interrupt on), and sets the whole palette to blue.
5. Runs five loops, each for 30 frames counted by the V interrupt, and records how many iterations each completed. The loops are identical except for one item:

   | Loop | Item |
   | --- | --- |
   | base | nothing |
   | one NOP | `NOP` |
   | two NOPs | `NOP`, `NOP` |
   | ILLEGAL | the word $4AFC |
   | TRAP | `TRAP #0`, then a filler word |

   ILLEGAL and TRAP #0 go to one handler, `ADDQ.L #2,2(SP)` then `RTE`. ILLEGAL stacks its own address and TRAP the address after it; the filler word after the TRAP makes both loops resume at the same point with the same handler.
6. Converts each count to clock periods (below), checks the two-NOP loop, and classifies TRAP minus ILLEGAL.
7. Every other exception vector from 2 to 63 has its own stub; a stray exception records its vector and shows magenta.

### Method and resolution

A loop that runs for a fixed time completes a number of iterations C inversely proportional to its iteration time. With R(C) = $FFFFFFFF / C, R is proportional to the iteration time, and one NOP adds 4 clock periods, so an item's time is 4 × (R(item) − R(base)) / (R(one NOP) − R(base)). The ROM computes this in sixteenths of a clock period. Time taken by the V interrupt, and any other delay that grows with elapsed time, scales every loop alike and cancels. The two-NOP loop is the control: it must come out at 8 clock periods within half a clock period, or the result is white.

Each count is uncertain by one iteration in about 36,000 (the ILLEGAL and TRAP loops) or 125,000 to 145,000 (the base and NOP loops), and the NOP step R(one NOP) − R(base) is about 4,500 units, so each item time is resolved to about 0.01 clock periods, finer than the sixteenth in which it is recorded. The difference between the two answers is 4 clock periods and the decision boundaries are 2 clock periods from each expected value, so the method resolves the question with a margin over 20 times its resolution. Both exceptions stack the same three-word frame and run the same handler, so any delay that the bus adds (for example a refresh cycle) falls alike on both loops.

The item times include the handler: per the manual's tables the ILLEGAL item is 34 plus the handler, and the TRAP item 38 plus the handler. Only the difference is classified.

## Expected result for each answer

| Screen | Code | TRAP minus ILLEGAL | Meaning |
| --- | --- | --- | --- |
| Green | 1 | 2 to 6 clock periods (expected 4) | TRAP 38, illegal instruction 34: matches the manual, Table D-14. |
| Red | 2 | within 2 clock periods (expected 0) | TRAP and illegal instruction take the same time. Differs from the manual. [Genesis Plus GX](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L626-L641) sets 34 for every TRAP vector and [34 for the illegal instruction](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L598-L603); the [SingleStepTests vectors from MAME's microcoded core](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/TRAP.json.bin) take 34 for TRAP, as [for line A](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/ILLEGAL_LINEA.json.bin); [BlastEm](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k_core.c#L344-L372) sends TRAP and ILLEGAL to [one exception routine](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k_core_x86.c#L3234-L3258). |
| Yellow | 3 | anything else | TRAP more than 6 longer, or more than 2 shorter. Differs from both. |
| White | 5 | | The control failed: a count under 1,000, a NOP that did not slow the loop, an item faster than the base loop, or two NOPs not within 7.5 to 8.5 clock periods. The question is not answered. |
| Magenta | 4 | | An unexpected 68000 exception was taken; its vector is recorded. |
| Blue | 0 | | The test did not finish. |

## Result in work RAM

For automated readers, the ROM writes a block at $FF0000. Values are big-endian, as the 68000 sees them (some emulators show work RAM with the bytes of each word swapped). Times are in sixteenths of a clock period (x16: 64 is 4 clock periods).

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
| $18 | long | iterations, ILLEGAL |
| $1C | long | iterations, TRAP |
| $20 | word | two NOPs, x16 (128 expected) |
| $22 | word | ILLEGAL item, x16 |
| $24 | word | TRAP item, x16 |
| $26 | word | TRAP minus ILLEGAL, x16, signed |

The counts let a reader redo the arithmetic: R = 4294967295 / count, and item = 4 × (R(item) − R(base)) / (R(one NOP) − R(base)).

## Build

Needs GNU binutils for m68k (`m68k-elf-as`, `m68k-elf-ld`, `m68k-elf-objcopy`) and a POSIX shell with `od`, `awk` and `dd`. Other tool names can be passed as `AS`, `LD` and `OBJCOPY`.

```
./build.sh
```

The script writes `build/rom.bin` (8 KiB, header checksum filled in) and prints its SHA-256. The build uses no timestamps or paths, so it is reproducible. Two builds from clean copies with GNU Binutils 2.47 both gave:

```
540c7247095e41ac45ace90e397cdb6ae430298ee4167efff6f814b1cb24e910  build/rom.bin
```

Known-good builds (the binutils version and the full SHA-256 that two identical builds gave with it):

- GNU Binutils 2.47 (`m68k-elf-as --version`: 2.47.20260726, Homebrew `m68k-elf-binutils`): `540c7247095e41ac45ace90e397cdb6ae430298ee4167efff6f814b1cb24e910`

Another binutils version may encode the same source differently. If your hash matches no known-good line, follow [the guide's steps](../README.md#toolchain-version-and-the-expected-hash): build twice, and add a known-good line for your version in the pull request that adds your result. A results row's ROM SHA-256 must match a known-good line. Installing the toolchain is covered in [the guide](../README.md#installing-the-gnu-binutils-toolchain). `build/` is not committed.

## Run it on hardware

Build the ROM (or take a build whose SHA-256 matches the one above), write it to a flash cart and power the console on. The test takes about 3 seconds (2.5 on NTSC, 3 on PAL) with a blue screen, then shows the result colour. Green (code 1) would match the manual; red (code 2) is the emulators' answer. The method does not depend on the region or the frame rate. If the cart or a debugger can show work RAM, report the counts at $FF000C to $FF001F and the difference at $FF0026.

To report a run, add a row to the results table below by pull request, or open an issue in this repository with the "Add or upgrade evidence" form (Issues, then New issue). Give the console model and revision, region, cart and firmware, the first eight digits of the ROM's SHA-256, the colour and code, and the recorded values, as the [guide](../README.md#reporting-results) lists.

## Results

Both emulators give red, code 2: TRAP and ILLEGAL take the same time. BlastEm 1.0.0 gives the ILLEGAL item as 1,247 sixteenths (77.9 clock periods) and MAME 0.289 as 1,248 (78.0), with the TRAP item equal in each. Not yet confirmed on hardware.

The rows below are emulator runs. An emulator row shows only what that emulator does; it distinguishes emulators, is not evidence about a console and does not change the note's grade. Only a run on a real console can raise the note to `test-rom`. Add a row for each run, with a pull request.

| Console model and revision | Region | Cart | Emulator and version | ROM SHA-256 (first 8) | Result | Two NOPs ($20) | ILLEGAL ($22) | TRAP ($24) | TRAP − ILLEGAL ($26) | Date | Reported by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| | | | BlastEm 1.0.0, default model (md1va3) | 540c7247 | Red, code 2 | 128 | 1247 | 1247 | 0 | 2026-12-27 | secretchoochoo |
| | | | MAME 0.289, `genesis` | 540c7247 | Red, code 2 | 128 | 1248 | 1248 | 0 | 2026-12-27 | secretchoochoo |

No console results yet.

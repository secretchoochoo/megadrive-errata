# Test ROM: DMA bytes per blanked 40-cell line

Note: [Memory-to-VRAM DMA bytes on a blanked 40-cell line](../../vdp/dma-bytes-per-blanked-h40-line.md) (`vdp-dma-bytes-per-blanked-h40-line`).

Licence: the ROM source, build files and built ROM are MIT; this README is prose, under CC BY 4.0 (see the [README licence table](../../README.md#licence)).

## Question

With the display disabled in 40-cell mode, how many bytes per line does a DMA from 68000 memory to VRAM move: 205, as the manuals' table lists, or 204, as two emulators give?

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.45: the DMA transfer capacity table (205 bytes per line for memory to VRAM in 40-cell mode during V blank), and the note on the same page that with the display disabled the blanking figure applies. Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Software Manual (copy #229 scan)*, printed p.34 (PDF 44), DMA transfer capacity table. Inventory: `GenesisSoftwareManual.pdf`.

The ROM measures with the display disabled, which per the Overview gives the blanked-line rate on every line, so the measurement can span about 210 lines without crossing a frame boundary.

## What the ROM does

1. Handles TMSS: if the low four bits of the version register at $A10001 are not zero, it writes 'SEGA' to $A14000.
2. Writes the result block in work RAM with code 0 (not finished), and records the version register byte.
3. Holds the Z80 in reset, so it makes no access to the 68000 bus during the test.
4. Reads the VDP status until it shows no DMA running (no time limit, as in the [example ROM](../cpu-68000-move-byte-to-an-illegal/README.md#what-the-rom-does)), writes every VDP register, 0 to 23 (as the example, but with the display off and DMA enabled; 40-cell mode, auto-increment 2), and sets the whole palette to blue. With the display off the screen shows the backdrop, which is palette entry 0.
5. **Calibration.** Waits for the start of line 4, then counts iterations of a polling loop until the V counter reads 68: N64, the iterations in 64 lines.
6. **Three DMAs** of 1,020, 11,220 and 21,420 words (2,040, 22,440 and 42,840 bytes, about 10, 110 and 210 lines) from work RAM to VRAM address 0. For each, the ROM writes the length and source registers, waits for the start of line 4 and writes the two command words (the second from work RAM), which starts the DMA. The 68000 is held off the bus until the DMA has read its last word. When it runs again it reads the V counter and counts iterations of the same polling loop until the V counter changes.
7. Computes each DMA's time from the start of line 4 to the 68000's return, in lines × N64: E = (V at the end − 3) × N64 − 64 × iterations. The rate is the difference in bytes between two DMAs divided by the difference in their times: 40,800 bytes for the long and the short DMA (the result), and 20,400 for the middle and the short one (a check). The fixed delays at the start and end of a DMA, and the words still in the VDP's FIFO when the 68000 resumes, are the same for every length and cancel.
8. Turns the display on with the whole palette set to the result colour.
9. Every exception vector from 2 to 63 has its own stub; a stray exception records its vector and shows magenta.

The V counter reads 3 only once per frame in both NTSC and PAL 28-cell modes, and up to $E0 it has not yet jumped back, so the waits find the same line every frame and every reading in the window of lines 4 to 224 names one line.

### Method and resolution

The polling loop takes about 22 clock periods; the emulator runs below count about 22 iterations per line (N64 / 64 is 21.9 and 22.2). The start of each DMA is placed within one iteration of the start of line 4, and its end is read to within one iteration, so each time is known to about 2/22 of a line. Over the 200-line difference between the long and the short DMA that gives the rate to about 0.1 bytes per line. The two answers differ by 1 byte per line, and the decision boundaries are 0.5 bytes per line from each, five times the resolution. N64 only scales the fraction of a line read at the end, so an error in it barely moves the rate. The second rate, from the middle DMA, must agree with the first within 0.75 bytes per line, or the result is white.

## Expected result for each answer

| Screen | Code | Rate | Meaning |
| --- | --- | --- | --- |
| Green | 1 | 204.5 to 205.5 | 205 bytes per line: matches the manuals (Technical Overview p.45; Software Manual printed p.34). [Kabuto's hardware notes](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.kigsjmavlim1), cited by the note as a community source, also lead to 205 (five refresh slots in 210). |
| Red | 2 | 203.5 to 204.5 | 204 bytes per line. Differs from the manuals. [Genesis Plus GX](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L188-L192) uses 204 for a blanked 40-cell line, and [the blanked rate when the display is off](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L653-L660); [BlastEm](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L569-L580) has six refresh slots in a 40-cell line and gives [every other slot of a blanked line](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L5596-L5617) to the DMA, [one byte per slot](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L1190-L1208), 204 a line. |
| Yellow | 3 | anything else | Another rate, or a DMA that ended outside lines 4 to 224 (a rate far below both answers). Differs from both. |
| Cyan | 6 | | The DMA does not hold the 68000: the long DMA keeps it off the bus less than one line longer than the short one, so no rate can be read. No source cited by the note gives this; an emulator that does not stop the 68000 for the length of a DMA gives it. |
| White | 5 | | The control failed: N64 outside 256 to 8,192, or the two rates disagree by more than 0.75 bytes per line. The question is not answered. |
| Magenta | 4 | | An unexpected 68000 exception was taken; its vector is recorded. |
| Blue | 0 | | The test did not finish. |

## Result in work RAM

For automated readers, the ROM writes a block at $FF0000. Values are big-endian, as the 68000 sees them (some emulators show work RAM with the bytes of each word swapped).

| Offset | Size | Contents |
| --- | --- | --- |
| $00 | long | 'ERRT' ($45525254): the block is valid |
| $04 | word | result code, as in the table above |
| $06 | word | vector number of an unexpected exception, 0 if none |
| $08 | word | N64: polling loop iterations in 64 lines |
| $0A | word | version register byte ($A10001): region and model bits |
| $0C | 3 × 2 words | for the short, middle and long DMA: the V counter read when the 68000 resumed, then the iterations until it changed |
| $18 | 3 longs | E for the short, middle and long DMA: time in lines × N64 (0 if the result was decided before they were computed) |
| $24 | word | rate from the long and the short DMA, bytes per line × 100 (the result) |
| $26 | word | rate from the middle and the short DMA, bytes per line × 100 (the check) |

The raw values let a reader redo the arithmetic: rate = 40800 × N64 / (E long − E short).

## Build

Needs GNU binutils for m68k (`m68k-elf-as`, `m68k-elf-ld`, `m68k-elf-objcopy`) and a POSIX shell with `od`, `awk` and `dd`. Other tool names can be passed as `AS`, `LD` and `OBJCOPY`.

```
./build.sh
```

The script writes `build/rom.bin` (8 KiB, header checksum filled in) and prints its SHA-256. The build uses no timestamps or paths, so it is reproducible. Two builds from clean copies with GNU Binutils 2.47 both gave:

```
da22208d912f7eb18bfb144f6018d8a7fcecb9a5121ecf709c852c4e4b5ea154  build/rom.bin
```

Known-good builds (the binutils version and the full SHA-256 that two identical builds gave with it):

- GNU Binutils 2.47 (`m68k-elf-as --version`: 2.47.20260726, Homebrew `m68k-elf-binutils`): `da22208d912f7eb18bfb144f6018d8a7fcecb9a5121ecf709c852c4e4b5ea154`

Another binutils version may encode the same source differently. If your hash matches no known-good line, follow [the guide's steps](../README.md#toolchain-version-and-the-expected-hash): build twice, and add a known-good line for your version in the pull request that adds your result. A results row's ROM SHA-256 must match a known-good line. Installing the toolchain is covered in [the guide](../README.md#installing-the-gnu-binutils-toolchain). `build/` is not committed.

## Run it on hardware

Build the ROM (or take a build whose SHA-256 matches the one above), write it to a flash cart and power the console on. The test takes a few frames, then shows the result colour. Green (code 1) would match the manuals; red (code 2) is the emulators' answer. The method works on NTSC and PAL consoles alike. If the cart or a debugger can show work RAM, report N64 at $FF0008 and the two rates at $FF0024 and $FF0026.

To report a run, add a row to the results table below by pull request, or open an issue in this repository with the "Add or upgrade evidence" form (Issues, then New issue). Give the console model and revision, region, cart and firmware, the first eight digits of the ROM's SHA-256, the colour and code, and the recorded values, as the [guide](../README.md#reporting-results) lists.

## Results

The two emulators disagree. BlastEm 1.0.0 gives red, code 2: 204.00 bytes per line from both pairs of DMAs. MAME 0.289 gives cyan, code 6: every DMA returns the 68000 within line 4, and the long DMA holds it only about 0.18 lines longer than the short one, so MAME does not stop the 68000 for the length of a DMA and no rate can be read. Not yet confirmed on hardware.

The rows below are emulator runs. An emulator row shows only what that emulator does; it distinguishes emulators, is not evidence about a console and does not change the note's grade. Only a run on a real console can raise the note to `test-rom`. Add a row for each run, with a pull request.

| Console model and revision | Region | Cart | Emulator and version | ROM SHA-256 (first 8) | Result | N64 ($08) | V at end, iterations ($0C-$17) | Rate x100 ($24) | Check rate x100 ($26) | Date | Reported by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| | | | BlastEm 1.0.0, default model (md1va3) | da22208d | Red, code 2 | 1404 | 14, 20; 114, 20; 214, 20 | 20400 | 20400 | 2026-12-27 | secretchoochoo |
| | | | MAME 0.289, `genesis` | da22208d | Cyan, code 6 | 1420 | 4, 20; 4, 18; 4, 16 | 0 | 0 | 2026-12-27 | secretchoochoo |

No console results yet.

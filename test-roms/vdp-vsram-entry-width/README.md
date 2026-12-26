# Test ROM: VSRAM entry width

Note: [VSRAM entries are 11 bits wide](../../vdp/vsram-entry-width.md) (`vdp-vsram-entry-width`).

This is the guide's worked example for a VDP question; the [walkthrough](../README.md#worked-example-a-vdp-register-question) explains how its answers, colours and result block were chosen.

Licence: the ROM source, build files and built ROM are MIT; this README is prose, under CC BY 4.0 (see the [README licence table](../../README.md#licence)).

## Question

How many bits of each VSRAM entry are stored and read back through the data port: 11, as the Technical Overview's VSRAM access and vertical scroll pages show, or 10, as its terminology list says?

The Technical Overview describes VSRAM as 40 words. Its terminology list gives each word 10 bits; its VSRAM access page shows a value with bits VS10 to VS0, and its vertical scroll page gives an 11-bit scroll value, of which only 10 bits take effect outside interlace mode 2.

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.12 (terminology: 40 words, 10 bits); p.33 (VSRAM access, VS10 to VS0); p.50 (vertical scroll, 11-bit value). Inventory: `GenesisTechnicalOverview.pdf`.

## What the ROM does

1. Handles TMSS: if the low four bits of the version register at $A10001 are not zero, it writes 'SEGA' to $A14000.
2. Writes the result block in work RAM with code 0 (not finished), and sets each entry's stored-bits mask to $FFFF.
3. Reads the VDP status until it shows no DMA running (no time limit, as in the [example ROM](../cpu-68000-move-byte-to-an-illegal/README.md#what-the-rom-does)), then writes every VDP register, 0 to 23 (mode 5, H40, display on, no interrupts, no DMA, full-screen scroll, auto-increment 2), and sets the whole palette to blue. VSRAM holds the vertical scroll values; with every palette entry set to the result colour, scrolling changes nothing on screen, so the colour stays readable while the test writes and reads VSRAM.
4. Runs one pass for each of three patterns, $FFFF, $AAAA and $5555:
   1. writes the pattern to all 40 entries, VSRAM $00 to $4E;
   2. writes the pattern's complement 8 times to VRAM $0000, which fills the VDP's 4-word write FIFO with it;
   3. reads the 40 entries back, records the raw reads of entries 0 and 39, and clears from each entry's mask the bits that did not read back equal to the pattern.
5. Checks that all 40 masks are the same, classifies the common mask as below and sets the whole palette to the result colour.
6. Every exception vector from 2 to 63 has its own stub; a stray exception records its vector and shows magenta.

### Bits that are not stored

A data port read returns 16 bits, so a VSRAM read also returns the bits above the stored ones. Both emulators the note cites (Genesis Plus GX and BlastEm) fill them from the write FIFO rather than returning zero (see the links in the table below). The ROM does not assume what they hold: it fills the FIFO with the complement of the pattern before each read pass, so a bit filled from the FIFO always reads opposite to the pattern and drops out of the mask. A bit filled from anywhere else that does not follow the pattern drops out too, because the $AAAA and $5555 passes give it both values. Only a bit that reads back what was written in all three passes, in every entry, is counted as stored. The three patterns also catch a bit stuck at 0 or 1 in one entry: its mask then differs from the others.

## Expected result for each answer

| Screen | Code | Stored-bits mask | Meaning |
| --- | --- | --- | --- |
| Green | 1 | $07FF in all 40 entries | 11 bits, VS10 to VS0, as the Technical Overview's p.33 and p.50 show. [Genesis Plus GX at its pin](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L2554-L2558) and [BlastEm at its pin](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L1319-L1325) both read the low 11 bits and fill bits 15 to 11 from the FIFO, which predicts raw reads of $07FF, $52AA and $AD55 for the three passes. |
| Red | 2 | $03FF in all 40 entries | 10 bits, as the Technical Overview's terminology list (p.12) says. |
| Yellow | 3 | $FFFF in all 40 entries | All 16 bits are stored and read back. No source cited by the note gives this; MAME 0.289 does (see Results). |
| Cyan | 4 | anything else, or the entries differ | Another width, a stuck bit, or entries that disagree. The common mask, or the first entry that differs, is recorded. |
| Magenta | 5 | | A 68000 exception was taken; its vector is recorded. |
| Blue | 0 | | The test did not finish (a hang or a fault after the palette was set). If a DMA left running before a reset never ends, the ROM stays in step 3 with code 0 in RAM and the screen not set, as in the example ROM. |

The ROM sets every palette entry, so the colour shows over the whole screen whatever the planes hold. Entries 40 to 63 (VSRAM $50 to $7E) are not written or read: the Overview gives 40 entries, and what addresses past them hold is a separate question.

## Result in work RAM

For automated readers, the ROM writes a block at $FF0000. Values are big-endian, as the 68000 sees them (some emulators show work RAM with the bytes of each word swapped).

| Offset | Size | Contents |
| --- | --- | --- |
| $00 | long | 'ERRT' ($45525254): the block is valid |
| $04 | word | result code, as in the table above |
| $06 | word | vector number taken, 0 if none |
| $08 | word | entry 0's stored-bits mask (the common mask when all 40 agree) |
| $0A | word | the first entry whose mask differs from entry 0's, $FFFF if none |
| $0C | word | number of entries the ROM tests, 40 (the planned total, written before the passes, not a count of entries read) |
| $0E | word | 0 |
| $10 | 6 words | raw reads: entry 0 then entry 39, for the $FFFF, $AAAA and $5555 passes in that order |
| $1C | 40 words | stored-bits mask of each entry, 0 to 39 |

## Build

Needs GNU binutils for m68k (`m68k-elf-as`, `m68k-elf-ld`, `m68k-elf-objcopy`) and a POSIX shell with `od`, `awk` and `dd`. Other tool names can be passed as `AS`, `LD` and `OBJCOPY`.

```
./build.sh
```

The script writes `build/rom.bin` (8 KiB, header checksum filled in) and prints its SHA-256. The build uses no timestamps or paths, so it is reproducible. Two builds from clean copies with GNU Binutils 2.47 both gave:

```
d196eb0c57c5f5260754110b8b8657b76b29d634f0a12cb94efb243e5811b8bc  build/rom.bin
```

Known-good builds (the binutils version and the full SHA-256 that two identical builds gave with it):

- GNU Binutils 2.47 (`m68k-elf-as --version`: 2.47.20260726, Homebrew `m68k-elf-binutils`): `d196eb0c57c5f5260754110b8b8657b76b29d634f0a12cb94efb243e5811b8bc`

Another binutils version may encode the same source differently. If your hash matches no known-good line, follow [the guide's steps](../README.md#toolchain-version-and-the-expected-hash): build twice, and add a known-good line for your version in the pull request that adds your result. A results row's ROM SHA-256 must match a known-good line. Installing the toolchain is covered in [the guide](../README.md#installing-the-gnu-binutils-toolchain). `build/` is not committed.

## Run it on hardware

Build the ROM (or take a build whose SHA-256 matches the one above), write it to a flash cart and power the console on. Look for the screen colour and, if the cart or a debugger can show work RAM, the result code at $FF0004, the mask at $FF0008 and the raw reads at $FF0010. Green (code 1) would match the Overview's VSRAM access page, Genesis Plus GX and BlastEm; yellow (code 3) would match MAME 0.289; red (code 2) would match its terminology list. Cyan is another answer worth reporting with the recorded values. Blue means the test did not finish; magenta means a 68000 exception. If the screen never changes colour at all, read the result code in RAM: code 0 with the screen not set means the ROM is still waiting for a DMA left running before a reset (step 3).

To report a run, add a row to the results table below by pull request, or open an issue in this repository with the "Add or upgrade evidence" form (Issues, then New issue). Give the console model and revision, region, cart and firmware, the first eight digits of the ROM's SHA-256, the colour and code, and the recorded values, as the [guide](../README.md#reporting-results) lists.

## Results

The two emulators disagree on this ROM. In BlastEm 1.0.0 it gives green, code 1: 11 bits stored in all 40 entries. In MAME 0.289 it gives yellow, code 3: all 16 bits stored and read back. Not yet confirmed on hardware.

The rows below are emulator runs. An emulator row shows only what that emulator does; it is not evidence about a console and does not change the note's grade. Only a run on a real console can raise the note to `test-rom`. Add a row for each run, with a pull request. See the [guide](../README.md#reporting-results).

| Console model and revision | Region | Cart | Emulator and version | ROM SHA-256 (first 8) | Result | Mask ($08) | Raw reads ($10-$1B) | Date | Reported by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| | | | BlastEm 1.0.0, default model (md1va3) | d196eb0c | Green, code 1 | $07FF | $07FF $07FF $52AA $52AA $AD55 $AD55 | 2026-12-26 | secretchoochoo |
| | | | MAME 0.289, `genesis` | d196eb0c | Yellow, code 3 | $FFFF | $FFFF $FFFF $AAAA $AAAA $5555 $5555 | 2026-12-26 | secretchoochoo |

No console results yet.

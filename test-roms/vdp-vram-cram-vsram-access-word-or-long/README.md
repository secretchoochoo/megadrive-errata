# Test ROM: byte writes to the VDP data port

Note: [VRAM, CRAM and VSRAM accesses are word or long only](../../vdp/vram-cram-vsram-access-word-or-long.md) (`vdp-vram-cram-vsram-access-word-or-long`).

Licence: the ROM source, build files and built ROM are MIT; this README is prose, under CC BY 4.0 (see the [README licence table](../../README.md#licence)).

## Question

With a VRAM write address of 0 set, what do the two byte writes of the manual's recipe, $AB to $C00000 (the high byte) and then $CD to $C00001 (the low byte), leave in VRAM?

The manuals describe byte access to the data port, the high byte at $C00000 and the low byte at $C00001, which read as one word, $ABCD, at address 0. Sega's later corrections withdraw byte access without saying what a byte write stores.

- *Genesis Software Manual (copy #229 scan)*, printed p.19 to p.23 (PDF 29 to 33), the byte-access statements; complement p.19 (PDF 147), which withdraws them. Inventory: `GenesisSoftwareManual.pdf`.
- *Genesis Technical Bulletins*, bulletin #13 (PDF 34), and the 'Corrections To The Manual' item after bulletin #6 (PDF 22). Inventory: `GenesisTechnicalBulletins.pdf`.

This ROM tests VRAM only. CRAM and VSRAM go through the same port; a ROM for them would go in a folder of its own.

## What the ROM does

1. Handles TMSS: if the low four bits of the version register at $A10001 are not zero, it writes 'SEGA' to $A14000.
2. Writes the result block in work RAM with code 0 (not finished).
3. Reads the VDP status until it shows no DMA running (no time limit, as in the [example ROM](../cpu-68000-move-byte-to-an-illegal/README.md#what-the-rom-does)), then writes every VDP register, 0 to 23 (mode 5, H40, display on, no interrupts, no DMA, auto-increment 2), and sets the whole palette to blue.
4. Writes $1111, $2222, $3333, $4444 as words to VRAM $0000 to $0007, and reads the four words back (the "before" values).
5. Sets the VRAM write address to 0, then executes `move.b #$AB` to $C00000 and `move.b #$CD` to $C00001.
6. Reads VRAM $0000 to $0007 back as words (the "after" values), compares them with the answers below and sets the whole palette to the result colour.
7. Every exception vector from 2 to 63 has its own stub; a stray exception records its vector and shows magenta.

## Expected result for each answer

| Screen | Code | VRAM $0000-$0007 after | Meaning |
| --- | --- | --- | --- |
| Green | 1 | $ABCD $2222 $3333 $4444 | The two bytes formed one word, as the manuals' byte-access text describes. |
| Red | 2 | $ABAB $CDCD $3333 $4444 | Each byte write was stored as a word with the byte in both halves, and the address advanced after each. [Genesis Plus GX at its pin](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/mem68k.c#L1458-L1466) and [BlastEm at its pin](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L1158-L1161) both give this. |
| Yellow | 3 | anything else | Neither answer, or the "before" words were not $1111 $2222 $3333 $4444. The words are recorded. |
| Magenta | 4 | | A 68000 exception was taken; its vector is recorded. |
| Blue | 0 | | The test did not finish. |

The bulletins predict no particular value, only that byte access is not valid. The ROM sets every palette entry, so the colour shows over the whole screen whatever the planes hold.

## Result in work RAM

For automated readers, the ROM writes a block at $FF0000. Values are big-endian, as the 68000 sees them (some emulators show work RAM with the bytes of each word swapped).

| Offset | Size | Contents |
| --- | --- | --- |
| $00 | long | 'ERRT' ($45525254): the block is valid |
| $04 | word | result code, as in the table above |
| $06 | word | vector number taken, 0 if none |
| $08 | 4 words | VRAM $0000-$0007 before the byte writes |
| $10 | 4 words | VRAM $0000-$0007 after the byte writes |

## Build

Needs GNU binutils for m68k (`m68k-elf-as`, `m68k-elf-ld`, `m68k-elf-objcopy`) and a POSIX shell with `od`, `awk` and `dd`. Other tool names can be passed as `AS`, `LD` and `OBJCOPY`.

```
./build.sh
```

The script writes `build/rom.bin` (8 KiB, header checksum filled in) and prints its SHA-256. The build uses no timestamps or paths, so it is reproducible. Two builds from clean copies with GNU Binutils 2.47 both gave:

```
3fbcfdd49db1d7739f870bbdec04f72908a556d7b83767c197e430359b0b97a4  build/rom.bin
```

Known-good builds (the binutils version and the full SHA-256 that two identical builds gave with it):

- GNU Binutils 2.47 (`m68k-elf-as --version`: 2.47.20260726, Homebrew `m68k-elf-binutils`): `3fbcfdd49db1d7739f870bbdec04f72908a556d7b83767c197e430359b0b97a4`

Another binutils version may encode the same source differently. If your hash matches no known-good line, follow [the guide's steps](../README.md#toolchain-version-and-the-expected-hash): build twice, and add a known-good line for your version in the pull request that adds your result. A results row's ROM SHA-256 must match a known-good line. Installing the toolchain is covered in [the guide](../README.md#installing-the-gnu-binutils-toolchain). `build/` is not committed.

## Run it on hardware

Build the ROM (or take a build whose SHA-256 matches the one above), write it to a flash cart and power the console on. Look for the screen colour and, if the cart or a debugger can show work RAM, the result code at $FF0004 and the four words at $FF0010 (VRAM after the byte writes). Green (code 1) would match the manuals' byte-access text; red (code 2) would match the emulators. Blue means the test did not finish; magenta means a 68000 exception.

To report a run, add a row to the results table below by pull request, or open an issue with the [Add or upgrade evidence](https://github.com/secretchoochoo/megadrive-errata/issues/new?template=evidence-upgrade.yml) form. Give the console model and revision, region, cart and firmware, the first eight digits of the ROM's SHA-256, the colour and code, and the recorded values, as the [guide](../README.md#reporting-results) lists.

## Results

In BlastEm 1.0.0 and MAME 0.289 this ROM gives red, code 2: each byte write was stored as a word with the byte in both halves. Both emulators agree. Not yet confirmed on hardware.

The rows below are emulator runs. An emulator row shows only what that emulator does; it is not evidence about a console and does not change the note's grade. Only a run on a real console can raise the note to `test-rom`. Add a row for each run, with a pull request.

| Console model and revision | Region | Cart | Emulator and version | ROM SHA-256 (first 8) | Result | VRAM after ($10-$17) | Date | Reported by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| | | | BlastEm 1.0.0, default model (md1va3) | 3fbcfdd4 | Red, code 2 | $ABAB $CDCD $3333 $4444 | 2026-12-26 | secretchoochoo |
| | | | MAME 0.289, `genesis` | 3fbcfdd4 | Red, code 2 | $ABAB $CDCD $3333 $4444 | 2026-12-26 | secretchoochoo |

No console results yet.

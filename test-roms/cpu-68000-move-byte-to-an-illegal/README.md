# Test ROM: MOVE.B to an address register

Note: [No byte-size MOVE to an address register](../../cpu/68000/move-byte-to-an-illegal.md) (`cpu-68000-move-byte-to-an-illegal`).

This is also the example ROM for the [test ROM guide](../README.md): copy this folder to start a new one.

Licence: the ROM source, build files and built ROM are MIT; this README is prose, under CC BY 4.0 (see the [README licence table](../../README.md#licence)).

## Question

Does the opcode word $1040, which would read as MOVE.B D0,A0, raise the illegal instruction exception (vector 4) on a real 68000?

The manuals give MOVE only data-alterable destinations, which exclude An, and give MOVEA only word and long sizes, so the word has no legal encoding. An opcode word that is not a legal instruction, other than the line 1010 and line 1111 words, takes the illegal instruction exception, vector 4.

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.107-108, MOVE; printed p.115, MOVEA; printed p.37, Table 4-2, vector 4; printed p.42, section 4.4.6. Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## What the ROM does

1. Handles TMSS: if the low four bits of the version register at $A10001 are not zero, it writes 'SEGA' to $A14000.
2. Writes the result block in work RAM with code 0 (not finished).
3. Reads the status register until it shows no DMA running, because the reset button does not reset the VDP and control and data port writes made during a DMA are lost (status reads stay available). The wait has no time limit. Any real DMA finishes, in a time that depends on its length and type; if one never ends, the ROM stays in the wait, the result block keeps code 0 (not finished), the opcode is not run, and the screen shows whatever the VDP was showing.
4. Writes a known value to every VDP register, 0 to 23 (mode 5, H40, display on, no interrupts, no DMA, no shadow or highlight, no interlace; window position registers 17 and 18 at 0, the left and top edges), and sets the whole palette to blue. Because every register is set and every palette entry holds the result colour, the result does not depend on VDP state left before a reset: whatever VRAM, CRAM or VSRAM held, and wherever the window is, every pixel shows the result colour.
5. Loads D0 = $000000AA and A0 = $12345678, then executes the word $1040.
6. Every exception vector from 2 to 63 has its own stub, so the handler knows which vector was taken. The handler records it, does not return, and sets the whole palette to the result colour.

## Expected result for each answer

| Screen | Code | Meaning |
| --- | --- | --- |
| Green | 1 | Vector 4 was taken. Matches the manual. |
| Red | 2 | No exception: the word ran as an instruction. Differs from the manual. A0 after the word is recorded. |
| Yellow | 3 | A different exception was taken. Differs from the manual. The vector number is recorded. |
| Blue | 0 | The test did not finish (a hang or a fault before the result was written). If a DMA left running before a reset never ends, the ROM stops at step 3 with code 0 in RAM and the screen not set. |

The ROM sets every palette entry, so the colour shows over the whole screen whatever the planes hold.

## Result in work RAM

For automated readers, the ROM writes a block at $FF0000. Values are big-endian, as the 68000 sees them (some emulators show work RAM with the bytes of each word swapped).

| Offset | Size | Contents |
| --- | --- | --- |
| $00 | long | 'ERRT' ($45525254): the block is valid |
| $04 | word | result code, as in the table above |
| $06 | word | vector number taken, 0 if none |
| $08 | long | address of the $1040 word |
| $0C | long | A0 after the word (code 2 only) |
| $10 | 3 words | the exception frame: the status register, then the stacked PC (long). This is the whole vector 4 frame. Vectors 2 and 3 push a longer frame; only its first three words are recorded. |

The stacked PC is recorded for readers who also want the value asked about in [the stacked PC note](../../cpu/68000/illegal-instruction-stacked-pc.md). The colour answers only the question above.

## Build

Needs GNU binutils for m68k (`m68k-elf-as`, `m68k-elf-ld`, `m68k-elf-objcopy`) and a POSIX shell with `od`, `awk` and `dd`. Other tool names can be passed as `AS`, `LD` and `OBJCOPY`.

```
./build.sh
```

The script writes `build/rom.bin` (8 KiB, header checksum filled in) and prints its SHA-256. The build uses no timestamps or paths, so it is reproducible. With GNU Binutils 2.47 the output is:

```
6eca2289ac4a0da7bd2d320abdba2802398a6bfee741088441868496fab439f5  build/rom.bin
```

Known-good builds (the binutils version and the full SHA-256 it gave):

- GNU Binutils 2.47: `6eca2289ac4a0da7bd2d320abdba2802398a6bfee741088441868496fab439f5`

Another binutils version may encode the same source differently. If your hash matches no known-good line, follow [the guide's steps](../README.md#toolchain-version-and-the-expected-hash): build twice, and add a known-good line for your version in the pull request that adds your result. A results row's ROM SHA-256 must match a known-good line. Installing the toolchain is covered in [the guide](../README.md#installing-the-gnu-binutils-toolchain). `build/` is not committed.

## Results

Add a row for each run, with a pull request. A run in an emulator is evidence about that emulator only. A run on a real console is the result a note's grade can cite. See the [guide](../README.md#reporting-results).

| Console model and revision | Region | Cart | Emulator and version | ROM SHA-256 (first 8) | Result | Stacked PC | Date | Reported by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |

No results yet.

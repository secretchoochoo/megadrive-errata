# Test ROM: Z80 bank register bit order

Note: [Z80 bank register selects a 32 KB window of 68000 memory](../../z80-bus/z80-bank-register-serial-write.md) (`z80-bus-z80-bank-register-serial-write`).

Licence: the ROM source, build files and built ROM are MIT; this README is prose, under CC BY 4.0 (see the [README licence table](../../README.md#licence)).

## Question

The Z80 sets its 32 KB window onto 68000 memory with nine one-bit writes to $6000. Does the first write set A23, as the manual diagrams show, or A15?

- *GENESIS Technical Overview*, p.78 (diagram: first write A23, ninth A15); p.77 and p.89 (the window and the register). Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Software Manual (copy #229 scan)*, printed p.78 (PDF 90), the same diagram; printed p.76 (PDF 88), the Z80 bus request and reset registers. Inventory: `GenesisSoftwareManual.pdf`.

## What the ROM does

1. Handles TMSS: if the low four bits of the version register at $A10001 are not zero, it writes 'SEGA' to $A14000. This is the ROM's only access to $A100xx, made before the Z80 runs (see [the note on I/O accesses during Z80 bank cycles](../../z80-bus/io-access-corrupts-z80-bank-cycle.md)).
2. Writes the result block in work RAM with code 0 (not finished).
3. Reads the VDP status until it shows no DMA running (no time limit, as in the [example ROM](../cpu-68000-move-byte-to-an-illegal/README.md#what-the-rom-does)), writes every VDP register, 0 to 23, and sets the whole palette to blue.
4. Requests the Z80 bus, copies a 44-byte Z80 program to Z80 RAM, clears the Z80's result bytes, then holds the Z80 reset, releases the bus and releases the reset.
5. The Z80 program writes the bits 0, 0, 0, 0, 0, 1, 0, 0, 0 (first to ninth, bit 0 of each byte) to $6000, then copies the four bytes at Z80 $8100 (offset $100 in the window) to Z80 RAM $1000 and sets a done flag at $1004.
6. Each 32 KB bank of the ROM from 1 to 32 holds the tag "BK" and the bank number as a word (68000 address divided by $8000) at offset $100, so the bytes read name the bank that was selected:
   - if the first write is A23, the sixth write is A18: bank 8, 68000 $040000;
   - if the first write is A15, the sixth write is A20: bank 32, 68000 $100000.
   The bit pattern was chosen so that both answers fall inside the ROM.
7. The 68000 checks the done flag about every 1,000 loop passes, taking the bus for each check. When the flag is set it keeps the bus, records the four bytes, compares them and sets the whole palette to the result colour.
8. Every 68000 exception vector from 2 to 63 has its own stub; a stray exception records its vector and shows magenta.

The ROM is 1,081,344 bytes (1 MiB + 32 KiB), so that bank 32 is real ROM. A cart that mirrors it at 1 MiB would show bank 0 there, whose offset $100 holds the header's "SEGA", and the result would be yellow.

The Z80 program is written in `main.s` as bytes, assembled by hand with the mnemonic beside each line.

## Expected result for each answer

| Screen | Code | Bytes read | Meaning |
| --- | --- | --- | --- |
| Green | 1 | "BK" $0008 | The first write set A23, as the manual diagrams show. |
| Red | 2 | "BK" $0020 | The first write set A15: each write shifts the bits down and enters at A23. [Genesis Plus GX at its pin](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/genesis.c#L561-L563), [BlastEm at its pin](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L1329-L1330) and [Nuked-MD at its pin](https://github.com/nukeykt/Nuked-MD/blob/594ca2a494104df559a907db7c8f5602a93b2078/arbiter.c#L645) all give this. |
| Yellow | 3 | anything else | Another bank, or no tag. The four bytes are recorded. |
| Magenta | 4 | | A 68000 exception was taken; its vector is recorded. |
| Blue | 0 | | The test did not finish: the Z80 never set its done flag, or the bus was never granted. |

## Result in work RAM

For automated readers, the ROM writes a block at $FF0000. Values are big-endian, as the 68000 sees them (some emulators show work RAM with the bytes of each word swapped).

| Offset | Size | Contents |
| --- | --- | --- |
| $00 | long | 'ERRT' ($45525254): the block is valid |
| $04 | word | result code, as in the table above |
| $06 | word | vector number taken, 0 if none |
| $08 | 4 bytes | the bytes the Z80 read at $8100 |
| $0C | word | the nine bits written, the first write in bit 8 ($0008) |

## Build

Needs GNU binutils for m68k (`m68k-elf-as`, `m68k-elf-ld`, `m68k-elf-objcopy`) and a POSIX shell with `od`, `awk` and `dd`. Other tool names can be passed as `AS`, `LD` and `OBJCOPY`. No Z80 assembler is needed.

```
./build.sh
```

The script writes `build/rom.bin` (1,081,344 bytes, header checksum filled in) and prints its SHA-256. The build uses no timestamps or paths, so it is reproducible. Two builds from clean copies with GNU Binutils 2.47 both gave:

```
51c0c693e13ff9b0f8a05f9f29035db509b6cf55ccd38e99167c3e0dc9c3fca9  build/rom.bin
```

Known-good builds (the binutils version and the full SHA-256 that two identical builds gave with it):

- GNU Binutils 2.47 (`m68k-elf-as --version`: 2.47.20260726, Homebrew `m68k-elf-binutils`): `51c0c693e13ff9b0f8a05f9f29035db509b6cf55ccd38e99167c3e0dc9c3fca9`

Another binutils version may encode the same source differently. If your hash matches no known-good line, follow [the guide's steps](../README.md#toolchain-version-and-the-expected-hash): build twice, and add a known-good line for your version in the pull request that adds your result. A results row's ROM SHA-256 must match a known-good line. Installing the toolchain is covered in [the guide](../README.md#installing-the-gnu-binutils-toolchain). `build/` is not committed.

## Run it on hardware

Build the ROM (or take a build whose SHA-256 matches the one above), write it to a flash cart and power the console on. Look for the screen colour and, if the cart or a debugger can show work RAM, the result code at $FF0004 and the four bytes at $FF0008. Green (code 1, "BK" $0008) would match the manual diagrams; red (code 2, "BK" $0020) would match the emulators. The cart must map the whole 1,081,344-byte ROM without mirroring it at 1 MiB. Blue means the test did not finish; magenta means a 68000 exception.

To report a run, add a row to the results table below by pull request, or open an issue with the [Add or upgrade evidence](https://github.com/secretchoochoo/megadrive-errata/issues/new?template=evidence-upgrade.yml) form. Give the console model and revision, region, cart and firmware, the first eight digits of the ROM's SHA-256, the colour and code, and the recorded values, as the [guide](../README.md#reporting-results) lists.

## Results

In BlastEm 1.0.0 and MAME 0.289 this ROM gives red, code 2: the Z80 read bank 32, so the first write set A15. Both emulators agree. Not yet confirmed on hardware.

The rows below are emulator runs. An emulator row shows only what that emulator does; it is not evidence about a console and does not change the note's grade. Only a run on a real console can raise the note to `test-rom`. Add a row for each run, with a pull request.

| Console model and revision | Region | Cart | Emulator and version | ROM SHA-256 (first 8) | Result | Bytes read ($08-$0B) | Date | Reported by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| | | | BlastEm 1.0.0, default model (md1va3) | 51c0c693 | Red, code 2 | 42 4B 00 20 ("BK" $0020) | 2026-12-26 | secretchoochoo |
| | | | MAME 0.289, `genesis` | 51c0c693 | Red, code 2 | 42 4B 00 20 ("BK" $0020) | 2026-12-26 | secretchoochoo |

No console results yet.

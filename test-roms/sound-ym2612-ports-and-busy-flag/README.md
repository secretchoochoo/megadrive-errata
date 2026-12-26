# Test ROM: FM chip status read at addresses 1 to 3

Note: [YM2612 ports and status read](../../sound/ym2612-ports-and-busy-flag.md) (`sound-ym2612-ports-and-busy-flag`).

Licence: the ROM source, build files and built ROM are MIT; this README is prose, under CC BY 4.0 (see the [README licence table](../../README.md#licence)).

## Question

Does a read of FM chip address 1, 2 or 3 ($A04001 to $A04003 from the 68000, $4001 to $4003 from the Z80) return the live status byte, as the manual says a read of any of the four addresses does?

- *GENESIS Technical Overview*, p.99, status read "from any of the four locations"; p.103 to p.105, timer A and register 27H; p.91, the Z80 reset also clears the FM chip. Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Technical Bulletins*, bulletin #11 (PDF 32), which says to read the busy flag at address 0 only. Inventory: `GenesisTechnicalBulletins.pdf`.
- *Genesis Software Manual (copy #229 scan)*, printed p.76 (PDF 88), the Z80 bus request and reset registers. Inventory: `GenesisSoftwareManual.pdf`.

The ROM uses status bit 0, the timer A overflow flag, rather than the busy flag: the flag stays set until software clears it, so it can be read at leisure from each address. The note says the answer may differ between console revisions, so the console model and revision matter in every result.

## What the ROM does

1. Handles TMSS: if the low four bits of the version register at $A10001 are not zero, it writes 'SEGA' to $A14000.
2. Writes the result block in work RAM with code 0 (not finished).
3. Reads the VDP status until it shows no DMA running (no time limit, as in the [example ROM](../cpu-68000-move-byte-to-an-illegal/README.md#what-the-rom-does)), writes every VDP register, 0 to 23, and sets the whole palette to blue.
4. Requests the Z80 bus, writes a two-byte Z80 loop to Z80 RAM, pulses the Z80 reset (which also resets the FM chip) and waits for the bus grant again. The 68000 keeps the bus from then on.
5. Writes register 27H = $30 (both flags reset, timers stopped), 24H = $FC and 25H = $00 (timer A value $3F0, 16 steps), then 27H = $05 (load and enable timer A; channel 3 in normal mode). Before each register write it waits for the busy flag at address 0, at most 1,024 reads.
6. Reads address 0 until bit 0 is set, at most 65,535 reads, and records the number of reads and the byte.
7. **Phase A** (flag set): reads addresses 1, 2 and 3.
8. Writes 27H = $10 (clear the timer A flag, stop the timer). The busy check before this write is the last read of address 0 while the flag is set. Waits about 1.3 ms without reading the chip.
9. **Phase B** (flag clear): reads addresses 1, 2 and 3, then address 0, which must show bit 0 clear.
10. Classifies each address by bit 0 in phase A and phase B, and sets the whole palette to the result colour.
11. Every exception vector from 2 to 63 has its own stub; a stray exception records its vector and shows magenta.

## Expected result for each answer

Bit 0 of each read of addresses 1 to 3:

| Screen | Code | Phase A | Phase B | Meaning |
| --- | --- | --- | --- | --- |
| Green | 1 | 1 | 0 | All three addresses return the live status, as the manual says. [Genesis Plus GX](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/sound.c#L131-L153) with an integrated-chip setting, [Nuked-OPN2](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/ym3438.c#L1381-L1427) with its read-mode flag set ([documented for the TeraDrive, MD1 VA7 and MD2](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/ym3438.h#L39)), and [BlastEm](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/ym2612.c#L1021-L1038) with its integrated-chip option give this. |
| Red | 2 | 0 | 0 | All three read 0. [Genesis Plus GX at its pin](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/sound.c#L131-L153) gives this with its discrete YM2612 setting. |
| Yellow | 3 | 1 | 1 | All three repeat the status last read at address 0. [BlastEm at its pin](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/ym2612.c#L1021-L1038) (default chip) and [Nuked-OPN2 at its pin](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/ym3438.c#L1381-L1427) (read-mode flag clear) give this; both let that copy fade to 0 after a while, far longer than this test takes. |
| Cyan | 6 | mixed | mixed | The three addresses do not all behave alike, or bit 0 read 0 in phase A and 1 in phase B. Every byte is recorded. |
| White | 5 | | | The control failed: bit 0 never set at address 0, or address 0 still showed it after the clear. The question is not answered. |
| Magenta | 4 | | | A 68000 exception was taken; its vector is recorded. |
| Blue | 0 | | | The test did not finish. |

The bulletin tells software to read address 0 only, without saying what the other addresses return; red, yellow and cyan all fit it.

## Result in work RAM

For automated readers, the ROM writes a block at $FF0000. Values are big-endian, as the 68000 sees them (some emulators show work RAM with the bytes of each word swapped).

| Offset | Size | Contents |
| --- | --- | --- |
| $00 | long | 'ERRT' ($45525254): the block is valid |
| $04 | word | result code, as in the table above |
| $06 | word | vector number taken, 0 if none |
| $08 | word | reads of address 0 until bit 0 was set, 0 if never |
| $0A | byte | address 0, the read that showed bit 0 set |
| $0B | 3 bytes | addresses 1, 2 and 3, phase A |
| $0E | byte | address 0, read after phase B |
| $0F | 3 bytes | addresses 1, 2 and 3, phase B |

The whole bytes are recorded, so the busy flag (bit 7) and timer B flag (bit 1) can be read from them too; the result uses bit 0 only.

## Build

Needs GNU binutils for m68k (`m68k-elf-as`, `m68k-elf-ld`, `m68k-elf-objcopy`) and a POSIX shell with `od`, `awk` and `dd`. Other tool names can be passed as `AS`, `LD` and `OBJCOPY`.

```
./build.sh
```

The script writes `build/rom.bin` (8 KiB, header checksum filled in) and prints its SHA-256. The build uses no timestamps or paths, so it is reproducible. Two builds from clean copies with GNU Binutils 2.47 both gave:

```
4d6f721080323e4b6138e53da69f9f4bbc2c1be60007a2d3a31f480ac822f5da  build/rom.bin
```

Known-good builds (the binutils version and the full SHA-256 that two identical builds gave with it):

- GNU Binutils 2.47 (`m68k-elf-as --version`: 2.47.20260726, Homebrew `m68k-elf-binutils`): `4d6f721080323e4b6138e53da69f9f4bbc2c1be60007a2d3a31f480ac822f5da`

Another binutils version may encode the same source differently. If your hash matches no known-good line, follow [the guide's steps](../README.md#toolchain-version-and-the-expected-hash): build twice, and add a known-good line for your version in the pull request that adds your result. A results row's ROM SHA-256 must match a known-good line. Installing the toolchain is covered in [the guide](../README.md#installing-the-gnu-binutils-toolchain). `build/` is not committed.

## Run it on hardware

Build the ROM (or take a build whose SHA-256 matches the one above), write it to a flash cart and power the console on. Look for the screen colour and, if the cart or a debugger can show work RAM, the result code at $FF0004 and the bytes at $FF000B to $FF0011. Green (code 1) would match the manual; red (code 2) and yellow (code 3) are the two emulator answers. Name the console model and revision exactly (for example Model 1 VA6, Model 2 VA1): the note expects consoles with a discrete YM2612 and those with an integrated chip to differ, so one console answers for its own revision only. Blue means the test did not finish; magenta means a 68000 exception.

To report a run, add a row to the results table below by pull request, or open an issue with the [Add or upgrade evidence](https://github.com/secretchoochoo/megadrive-errata/issues/new?template=evidence-upgrade.yml) form. Give the console model and revision, region, cart and firmware, the first eight digits of the ROM's SHA-256, the colour and code, and the recorded values, as the [guide](../README.md#reporting-results) lists.

## Results

The two emulators disagree. BlastEm 1.0.0 with its default model (md1va3, a discrete YM2612) gives yellow, code 3: addresses 1 to 3 repeat the last address 0 status. MAME 0.289 (`genesis`, a YM2612 device) gives red, code 2: addresses 1 to 3 read 0. Neither run used an integrated-chip setting. Not yet confirmed on hardware.

The rows below are emulator runs. An emulator row shows only what that emulator does; it is not evidence about a console and does not change the note's grade. Only a run on a real console can raise the note to `test-rom`. Add a row for each run, with a pull request.

| Console model and revision | Region | Cart | Emulator and version | ROM SHA-256 (first 8) | Result | Phase A ($0B-$0D) | Phase B ($0F-$11) | Date | Reported by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| | | | BlastEm 1.0.0, default model (md1va3) | 4d6f7210 | Yellow, code 3 | 01 01 01 | 01 01 01 | 2026-12-26 | secretchoochoo |
| | | | MAME 0.289, `genesis` | 4d6f7210 | Red, code 2 | 00 00 00 | 00 00 00 | 2026-12-26 | secretchoochoo |

No console results yet.

# Community sources read

This file records which community documents were checked for evidence, what was read in each, and which notes they support or contradict. A note's `community` grade rests only on a source listed here as read. Community sources are cited by link and section; no text, table, figure or code is copied from them. A community source alone never makes a note `manual-wrong`.

Status values: **cited** (used as evidence in at least one note), **read, nothing applicable**, **not loadable** (the page could not be fetched, needs a login or a bot check, or is a paid book).

## awesome-megadrive, Documentation and Articles

Source index: the [Documentation and Articles list](https://github.com/And-0/awesome-megadrive/blob/ba3a77030c574464b478701d0804710e1f5806af/README.md#documentation-and-articles) of awesome-megadrive at commit ba3a770. One row per list entry, in list order.

Links to the Kabuto hardware notes and the Red Eyes write-up carry a `#heading=` anchor where the document defines one. The opening sections of the hardware notes ('The bus system', 'The YM2612', 'The VDP ports') are bold paragraph titles with no anchor, so those links open the document and the section is named in the note and in `evidence.tsv`.

| Entry | What was read | Status | Notes supported or contradicted |
| --- | --- | --- | --- |
| [Making a SEGA Mega Drive / Genesis game in 2019](https://www.gamedeveloper.com/design/making-a-sega-mega-drive-genesis-game-in-2019) | Whole article | read, nothing applicable | Gives a per-frame VRAM transfer budget without a derivation; not used. |
| [Mega Drive Development Wiki](https://wiki.megadrive.org/index.php?title=Main_Page) | Host did not respond | not loadable | None. |
| [Sega Genesis Manual](https://archive.org/details/Genesis_Technical_Overview_v1.00_1991_Sega_US) | Item page only | read, nothing applicable | An official document already listed in `inventory.tsv` (`GenesisTechnicalOverview.pdf`); cited as a manual, never as community evidence. |
| [Hardware Notes by Kabuto](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit) | Whole document, version 1.5, through its public text export | cited | Supports [VRAM read latency](vdp/vram-read-slot-latency.md) ('The VDP ports'), [DMA throughput per line](vdp/dma-bytes-per-line.md) ('Memory access pattern', 'Access timing', 'DMA speed'), [Z80 bank access cost](z80-bus/z80-bank-access-bus-cost.md) ('The bus system'), [YM2612 ports and busy flag](sound/ym2612-ports-and-busy-flag.md) ('The YM2612'), [sprite capacity](vdp/sprite-capacity-by-width.md) ('Phase 1', 'Phase 3'), [mode 4 register lock](vdp/mode4-locks-registers-11-to-23.md) ('Mode 4'), [width select](vdp/width-select-register-12.md) ('Timing tricks with the H40 mode flags'), [Z80 bus request during DMA](z80-bus/z80-bus-request-during-dma.md) ('The bus system', footnote 2) and [status bits 15 to 10](vdp/status-register-high-bits.md) ('The VDP ports'). Contradicts no manual statement; its access lists give the manual's 205 for a blanked-line VRAM DMA against the 204 of Genesis Plus GX and BlastEm, a community dissent recorded in that note, which stays graded on the two emulators. |
| [Pushing Polygons on the Mega Drive](https://jix.one/pushing-polygons-on-the-mega-drive/) | Whole article | read, nothing applicable | Renderer design; no hardware claim that a note covers. |
| [Red Eyes demo technical details](https://docs.google.com/document/d/17pX_PS5uXSWoaS71JurC-DSKIV8ZAzlaP4o1jXbJ9CA/edit) | Whole document, through its public text export | cited | Supports [Z80 bank access cost](z80-bus/z80-bank-access-bus-cost.md) and [Z80 bus request during DMA](z80-bus/z80-bus-request-during-dma.md) ('Audio player'). Same author as the hardware notes, so not an independent source for them. |
| [MD Development Kit Hardware](https://www.retroreversing.com/sega-mega-drive-genesis-development-kit/) | Whole page | read, nothing applicable | Development hardware history. |
| [Hello, Sega Genesis](https://log.martinatkins.me/2020/01/20/hello-sega-genesis/) | Whole post | read, nothing applicable | Its start-up code waits on the Z80 bus grant with the polarity of the [bus request note](z80-bus/bus-request-register-a11100.md), while its comment states the opposite polarity; not used. |
| [Sega VR Revived](https://gamehistory.org/segavr/) | Whole article | read, nothing applicable | Describes a blank left column with column vertical scrolling on early VDPs; no note covers it yet. |
| [Porting Fantasy Zone to the Mega Drive](https://ameblo.jp/arcade-cabinet/entry-12659552849.html) | Only page chrome was returned; the article body is rendered by script | not loadable | None. |
| [M2 Interview on 3D Sonic the Hedgehog](https://web.archive.org/web/20170806200341/http://blogs.sega.com/2013/12/03/sega-3d-classics-%E2%80%93-3d-sonic-the-hedgehog-interview-with-developer-m2/) | Whole interview | read, nothing applicable | Development history. |
| [Sega Japan Sound Documents](https://hiddenpalace.org/News/Sega_of_Japan_Sound_Documents_and_Source_Code) | News page | read, nothing applicable | The documents are official Sega material, not a community source; not inventoried. |
| [Digging for Treasure in Aladdin's Source Code](https://gamehistory.org/aladdin-source-code/) | Whole article | read, nothing applicable | Source code history. |
| [An authoritative reference on the YM2612](http://gendev.spritesmind.net/forum/viewtopic.php?f=24&t=386) | Page 1 of 58 (the opening post on the YM2608 manual) | read, nothing applicable | The later pages were not read. |
| [Exodus MD Tech Docs](http://techdocs.exodusemulator.com/Console/SegaMegaDrive/index.html) | Index, Hardware, Documentation and Software pages | read, nothing applicable | A catalogue of documents, hardware and tools. |
| [The Sound Drivers of Sonic the Hedgehog](https://clownacy.wordpress.com/2021/04/18/the-sound-drivers-of-sonic-the-hedgehog/) | Whole article | read, nothing applicable | Sound driver history. |
| [Sonic Megamix is not Sonic CD!](https://hcstealth.tumblr.com/post/13505293669/sonic-megamix-is-not-sonic-cd) | Whole post | read, nothing applicable | Mentions a Mega CD word RAM DMA quirk; Mega CD is outside the note scope. |
| [How I built my own Sega Mega Drive hardware dev kit from scratch](https://nestenius.se/2022/01/18/how-i-built-my-own-sega-mega-drive-hardware-dev-kit-from-scratch/) | Whole article | read, nothing applicable | Cartridge development hardware. |
| [16 Bits Homebrew Development Book (English)](https://www.amazon.com/dp/B0CW4TH2NJ) | Store page only | not loadable | Paid book. |
| [Desarrollo Homebrew para 16 Bits (Spanish)](https://amzn.eu/d/8CSfbY8) | Not fetched | not loadable | Paid book. |

## SGDK

[SGDK](https://github.com/Stephane-D/SGDK) (MIT licence) at commit d63c5bd, and its wiki at commit 0c53815. SGDK is a community library, not an official Sega SDK. Links in notes are pinned to the commit and lines.

| Page or file | What was read | Status | Notes supported or contradicted |
| --- | --- | --- | --- |
| `src/dma.c` | `DMA_doDma`, the queue flush and the commented-out safe flush | cited | Supports [DMA start command from RAM](vdp/dma-start-command-from-ram.md) and [Z80 bus request during DMA](z80-bus/z80-bus-request-during-dma.md). |
| `inc/config.h` | `HALT_Z80_ON_DMA` and `HALT_Z80_ON_IO` | cited | Supports [Z80 bus request during DMA](z80-bus/z80-bus-request-during-dma.md) and [I/O access corrupts a Z80 bank cycle](z80-bus/io-access-corrupts-z80-bank-cycle.md). |
| `src/joy.c` | Controller port Z80 guard | cited | Supports [I/O access corrupts a Z80 bank cycle](z80-bus/io-access-corrupts-z80-bank-cycle.md). |
| `src/ym2612.c` | Status read and register write routines | cited | Supports the busy-flag caution in [YM2612 ports and busy flag](sound/ym2612-ports-and-busy-flag.md); its comment on which chip returns status on all ports contradicts the emulator reading that note keeps. |
| `src/z80_ctrl.c` | Bus request, bus test, driver load and Z80 reset | cited | Supports [bus request register](z80-bus/bus-request-register-a11100.md). |
| `src/snd/xgm2/drv_xgm2.s80` | Header comments on timing | cited | Supports the timer A formula in [YM2612 timer B period](sound/ym2612-timer-b-period.md). |
| `src/boot/sega.s`, `inc/dma.h`, `src/vdp.c`, `src/psg.c` | Comments on start-up, DMA budgets, VDP set-up and PSG | read, nothing applicable | The DMA budgets in `inc/dma.h` are library defaults, not hardware figures. |
| Wiki: Home, Tuto-Introduction, Tuto-Hello-World, Tuto-Background, Tuto-Sprites, Tuto-Input, Tuto-Maths, SGDK-Installation, SGDK-Usage and the setup pages | Whole pages | read, nothing applicable | Usage tutorials. |
| [Raster Scroll graphics guide](https://rasterscroll.com/mdgraphics/) (linked from the wiki) | Index, architecture and shadow and highlight pages | read, nothing applicable | Beginner graphics guide. |
| [Mega Cat Studios VDP graphics guide](https://megacatstudios.com/blogs/retro-development/sega-genesis-mega-drive-vdp-graphics-guide-v1-2a-03-14-17) (linked from the wiki) | Whole guide | read, nothing applicable | Agrees with the 40-cell figures of [sprite capacity](vdp/sprite-capacity-by-width.md) but gives no 32-cell figures; not cited. |
| [Mega Drive architecture by Rodrigo Copetti](https://www.copetti.org/writings/consoles/mega-drive-genesis/) (linked from the wiki) | Whole article | read, nothing applicable | General architecture overview. |
| [Plutiedev](https://www.plutiedev.com/) (linked from the wiki) | Already cited in earlier notes | cited | See the notes' Evidence sections. |
| Genesis Software Manual link on Sega Retro (linked from the wiki) | Sega Retro is behind a bot check | not loadable | The manual is already listed in `inventory.tsv`. |

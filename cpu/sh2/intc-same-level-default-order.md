---
id: "cpu-sh2-intc-same-level-default-order"
title: "SH7604 on-chip interrupts at one level follow a fixed default order"
area: "sh2"
evidence: "emulator"
agreement: "conflict"
---

# SH7604 on-chip interrupts at one level follow a fixed default order

When two or more SH7604 on-chip interrupt sources have the same priority level and request at the same time, the manual ranks them by a fixed default order, highest first: DIVU, DMAC0, DMAC1, WDT interval, BSC refresh compare match, SCI (ERI, RXI, TXI, TEI), then FRT (ICI, OCI, OVI). The order inside one IPR field is fixed and cannot be changed; only the level of each field can.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.86, section 5.2.5 (PDF 102); printed p.87-88, Table 5.4, default priority column (PDF 103-104). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [Mednafen (beetle-saturn fork), SH7095 pending interrupt selection](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095.inc#L4597-L4664). Checks DIVU, then both DMAC channels in order, then the WDT, the SCI and the FRT, and replaces the chosen source only on a strictly higher level, so at equal levels the first in that order is taken, as in the manual.
- Emulator (dissenting): [MAME, on-chip interrupt selection](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/devices/cpu/sh/sh7604.cpp#L1534-L1593). Selection checks the FRT first, then the WDT, then the DMAC, and replaces the chosen source only on a strictly higher level, so at equal levels the FRT is taken before the WDT and the DMAC.
- Emulator (dissenting): [ares, on-chip interrupt selection](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/interrupts.cpp#L4-L28). Checks its FRT output interrupt first (output compare, and the overflow, which ares sends through the same request), then the DMAC, then the WDT; the first one accepted raises the mask to its level, so at equal levels the FRT is taken before the DMAC and the WDT.

## Notes

Mednafen, read in its beetle-saturn fork (one Mednafen-lineage source), follows the manual's order; MAME and ares put the FRT ahead of the DMAC and the WDT on a tie, the reverse of it. None of the three models every source (Mednafen's selection has no BSC compare-match branch, MAME's has no DIVU or SCI branch, ares has no DIVU, BSC compare-match, FRT input-capture or SCI error/end branch, and sends the FRT overflow through its output-compare branch), and none cites a hardware test. With one emulator for the manual and two against, agreement is `conflict` until a test ROM settles it.

Ties arise in two ways. Sources that share one IPR field always share its level (DMAC0 and DMAC1; the WDT interval and BSC compare-match interrupts; SCI ERI, RXI, TXI and TEI; FRT ICI, OCI and OVI), and Table 5.4 fixes their order within the field. Sources in different fields tie only when software gives those fields the same level. The conflict above concerns ties between fields. Within a field, all three emulators take DMAC0 before DMAC1, and MAME and Mednafen take FRT ICI before OCI before OVI, as the table does. One within-field reversal was found: [ares checks the SCI transmit interrupt before the receive interrupt](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/interrupts.cpp#L30-L42), so at one level it takes TXI before RXI, where the table ranks RXI first.

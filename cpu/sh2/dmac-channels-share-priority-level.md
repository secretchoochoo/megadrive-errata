---
id: "cpu-sh2-dmac-channels-share-priority-level"
title: "SH7604 DMAC channels share one interrupt level, channel 0 first"
area: "sh2"
evidence: "emulator"
agreement: "consistent"
---

# SH7604 DMAC channels share one interrupt level, channel 0 first

The two SH7604 DMAC channels have no separate priority fields: IPRA bits 11-8 set one level for both transfer-end interrupts. When both channels request a transfer-end interrupt at the same time, channel 0 is taken first.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.89, section 5.3.1, bits 11 to 8 (PDF 105); printed p.90, Table 5.5 (PDF 106). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [MAME, DMAC interrupt selection](https://github.com/mamedev/mame/blob/c8ce1abda27d38f3e0c60f6e2e0c809ddfa5bc18/src/devices/cpu/sh/sh7604.cpp#L1568-L1588). Both channels use the one DMAC level; channel 0 is tested first and channel 1 only when channel 0 has no request.
- Emulator: [ares, DMAC interrupt acceptance](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/interrupts.cpp#L11-L21). Both channels are accepted at the IPRA DMAC level; a channel 0 request is taken before a channel 1 request, each with its own VCRDMA vector.
- Emulator: [Mednafen (beetle-saturn fork), DMAC interrupt selection](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095.inc#L4619-L4626). Loops over channel 0 then channel 1 with the same IPRA level and replaces the choice only on a strictly higher level, so channel 0 wins a tie.

## Notes

All three emulators agree, and jgenesis also tests channel 0 first ([internal interrupt level](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/registers.rs#L348-L359)), so agreement is `consistent`. Each channel still has its own vector (VCRDMA0, VCRDMA1). The same register field rule pairs the WDT interval interrupt with the BSC refresh compare-match interrupt, where the WDT is taken first; none of the emulators above raises a BSC compare-match interrupt.

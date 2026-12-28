---
id: "cpu-sh2-intc-ipra-iprb-bit-assignment"
title: "SH7604 IPRA and IPRB bit assignment"
area: "sh2"
evidence: "emulator"
agreement: "consistent"
---

# SH7604 IPRA and IPRB bit assignment

The SH7604 sets on-chip interrupt priority levels in two 16-bit registers, four bits per field. In IPRA, bits 15-12 hold the DIVU level, bits 11-8 one level shared by both DMAC channels, and bits 7-4 one level shared by the WDT interval interrupt and the BSC refresh compare-match interrupt. In IPRB, bits 15-12 hold the SCI level and bits 11-8 the FRT level. The other bits (IPRA 3-0, IPRB 7-0) are reserved, read as 0 and should be written as 0. A reset clears both registers to H'0000; standby mode does not.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.88-90, section 5.3.1-5.3.2 and Table 5.5 (PDF 104-106). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [MAME, IPRA and IPRB access](https://github.com/mamedev/mame/blob/c8ce1abda27d38f3e0c60f6e2e0c809ddfa5bc18/src/devices/cpu/sh/sh7604.cpp#L1053-L1077). IPRA bits 15-12, 11-8 and 7-4 set the DIVU, DMAC and WDT levels; IPRB bits 15-12 and 11-8 set the SCI and FRT levels. Reads mask IPRA with H'FFF0 and IPRB with H'FF00, so the reserved bits read as 0.
- Emulator: [ares, IPRB write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/io.cpp#L635-L640). The high byte of IPRB holds the SCI level in its upper nibble and the FRT level in its lower nibble; the low byte is not stored.
- Emulator: [ares, IPRA write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/io.cpp#L743-L750). The high byte of IPRA holds the DIVU level in its upper nibble and the DMAC level in its lower nibble, and the upper nibble of the low byte holds the WDT level; the other bits are not stored.
- Emulator: [Mednafen (beetle-saturn fork), pending interrupt selection](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095.inc#L4613-L4654). Takes the DIVU, DMAC and WDT levels from IPRA bits 15-12, 11-8 and 7-4, and the SCI and FRT levels from IPRB bits 15-12 and 11-8.

## Notes

The three emulators agree on every field, so agreement is `consistent`; jgenesis uses the same fields ([IPRA and IPRB access](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/registers.rs#L158-L212)). None of them models the BSC refresh compare-match half of IPRA bits 7-4, and the reset and standby behaviour is not covered by the evidence above. How the two DMAC channels are ordered when they share a level is in [SH7604 DMAC channels share one interrupt level](dmac-channels-share-priority-level.md).

---
id: "cpu-sh2-dmac-16-byte-transfer-size"
title: "SH7604 DMAC transfer size TS=11 is a 16-byte unit"
area: "sh2"
evidence: "emulator"
agreement: "consistent"
---

# SH7604 DMAC transfer size TS=11 is a 16-byte unit

In the SH7604 DMAC channel control register, transfer size TS1-TS0 = 11 is a defined setting, not a reserved one: each transfer unit is 16 bytes, moved as four longword accesses. For this size the source address advances by 16 whatever the SM1-SM0 setting, and the channel must use dual address mode.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.238, section 9.2.4, bits 13-10 (PDF 254); printed p.283, section 9.3.8 (PDF 299). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [ares, 16-byte DMA unit](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/dma.cpp#L45-L69). TS = 3 moves four longwords, adds 16 to SAR regardless of SM, and takes four off TCR.
- Emulator: [MAME, 16-byte DMA unit](https://github.com/mamedev/mame/blob/c8ce1abda27d38f3e0c60f6e2e0c809ddfa5bc18/src/devices/cpu/sh/sh7604.cpp#L712-L765). Each size-3 unit reads and writes four longwords, always adds 16 to the source address and takes four off the count.
- Emulator: [Mednafen (beetle-saturn fork), 16-byte DMA unit](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095.inc#L690-L718). Size 3 reads four longwords, adds 16 to SAR, then writes them one at a time, decrementing TCR per write and stopping when it reaches 0.

## Notes

All three emulators treat TS = 11 as a 16-byte unit with the source advancing by 16 for each full unit, as do jgenesis ([16-byte unit](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/dma.rs#L417-L445)) and PicoDrive ([16-byte unit](https://github.com/irixxxx/picodrive/blob/6eddbc4b737bb7cf4a1e64f4db6fa9fccdf0a41f/pico/32x/sh2soc.c#L106-L121)), so agreement is `consistent`. The manual marks only the DM1-DM0 = 11 and SM1-SM0 = 11 address modes reserved on that page. When TCR holds 3, 2 or 1 for the last 16-byte unit, the manual has the source read four times but only that many destination writes made. Emulators split on a count that is not a multiple of four. Mednafen follows the manual. jgenesis stops both the reads and the writes when TCR reaches 0. MAME rounds the count down to a multiple of four when the channel starts ([channel start](https://github.com/mamedev/mame/blob/c8ce1abda27d38f3e0c60f6e2e0c809ddfa5bc18/src/devices/cpu/sh/sh7604.cpp#L836-L840)), so TCR values 1-3 move nothing and values 5-7 move a single 16-byte unit. ares moves a full unit and subtracts four from its 24-bit TCR, which wraps past 0 instead of ending the transfer ([count update](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/dma.cpp#L56-L57), [end test](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/dma.cpp#L69)). PicoDrive's auto-request path first lets a fast path for incrementing memory-to-memory copies move up to TCR longwords exactly, then moves any remaining count in full 16-byte units until it goes negative, so outside that fast path the last unit is moved in full ([auto-request path](https://github.com/irixxxx/picodrive/blob/6eddbc4b737bb7cf4a1e64f4db6fa9fccdf0a41f/pico/32x/sh2soc.c#L162-L173)). None of this changes the full 16-byte unit itself, which all five agree on; the edge case is not settled here.

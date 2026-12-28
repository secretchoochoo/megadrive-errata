---
id: "cpu-sh2-frt-output-compare-shared-vector"
title: "SH7604 FRT output compares A and B share one vector"
area: "sh2"
evidence: "emulator"
agreement: "consistent"
---

# SH7604 FRT output compares A and B share one vector

The SH7604 free-running timer has four interrupt sources but only three vectors. Output compare A (OCIA) and output compare B (OCIB) share one vector number, set in VCRC bits 6-0. Input capture (ICI) has its own vector in VCRC bits 14-8, and overflow (OVI) its own in VCRD bits 14-8. A handler for the shared vector reads FTCSR (OCFA, OCFB) to tell the two compares apart.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.93-94, sections 5.3.6-5.3.7 and Table 5.6 (PDF 109-110); printed p.312, section 11.5 and Table 11.3 (PDF 328). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [MAME, FRT interrupt selection](https://github.com/mamedev/mame/blob/c8ce1abda27d38f3e0c60f6e2e0c809ddfa5bc18/src/devices/cpu/sh/sh7604.cpp#L1541-L1554). An enabled ICF takes the input-capture vector, OCFA or OCFB the one output-compare vector, and OVF the overflow vector.
- Emulator: [MAME, VCRC and VCRD writes](https://github.com/mamedev/mame/blob/c8ce1abda27d38f3e0c60f6e2e0c809ddfa5bc18/src/devices/cpu/sh/sh7604.cpp#L1104-L1126). The input-capture vector comes from VCRC bits 14-8, the output-compare vector from VCRC bits 6-0 and the overflow vector from VCRD bits 14-8.
- Emulator: [Mednafen (beetle-saturn fork), FRT interrupt selection](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095.inc#L4653-L4664). ICI uses VCRC bits 14-8, OCIA and OCIB together use VCRC bits 6-0, and OVI uses VCRD bits 14-8.
- Emulator (dissenting): [ares, FRT counter step](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/timer.cpp#L1-L23). An enabled overflow sets the same pending output interrupt as OCIA and OCIB, and no input-capture request is ever raised.
- Emulator (dissenting): [ares, FRT interrupt acceptance](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/interrupts.cpp#L4-L8). The pending output interrupt is taken through the VCRC output-compare vector, so OVI uses that vector instead of VCRD.

## Notes

MAME and Mednafen match the manual on all three vectors; ares agrees that the two compares share one vector but sends the overflow through it too, and is cited as a dissent. With two emulators for the manual and one partly against, agreement is `consistent` under the README's rule. All three agree on the OCIA/OCIB sharing itself. jgenesis keeps the FRT enable bits ([TIER write](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/frt.rs#L113-L121)) but its [internal interrupt selection](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/registers.rs#L340-L379) has no FRT source, and PicoDrive raises no FRT interrupt. All FRT sources also share one priority level (IPRB bits 11-8).

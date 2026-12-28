---
id: "cpu-sh2-intc-onchip-accept-sets-mask-level"
title: "Accepting an SH7604 on-chip interrupt sets the SR mask to that module's level"
area: "sh2"
evidence: "emulator"
agreement: "consistent"
---

# Accepting an SH7604 on-chip interrupt sets the SR mask to that module's level

When the SH7604 accepts an interrupt from one of its on-chip peripheral modules (DIVU, DMAC, SCI, BSC, WDT or FRT), exception handling writes the interrupt mask bits I3-I0 in the status register with the priority level that IPRA or IPRB assigns to that module. While the handler runs, further requests at that level or below are therefore held off until the mask is lowered again.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.85, section 5.2.4 (PDF 101). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [MAME, interrupt exception entry](https://github.com/mamedev/mame/blob/c8ce1abda27d38f3e0c60f6e2e0c809ddfa5bc18/src/devices/cpu/sh/sh2.cpp#L495-L499). After stacking SR and PC, the interpreter path writes the accepted level into the SR mask bits; for an on-chip source that level is the IPR field chosen by the SH7604 interrupt selection.
- Emulator: [ares, interrupt entry](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/exceptions.cpp#L35-L40). Stacks SR and PC, jumps through the vector and writes the level passed in to the SR mask bits, which for each on-chip source is its IPRA or IPRB field.
- Emulator: [Mednafen (beetle-saturn fork), interrupt acceptance](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095_ops.inc#L2114-L2129). Takes the pending source's IPR level, and after exception entry clears the SR mask bits and writes that level into them.

## Notes

All three emulators write the accepted source's IPR level into I3-I0, so agreement is `consistent`. jgenesis ([exception entry](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/lib.rs#L483-L485)) and PicoDrive ([interrupt entry](https://github.com/irixxxx/picodrive/blob/6eddbc4b737bb7cf4a1e64f4db6fa9fccdf0a41f/cpu/sh2/sh2.c#L66-L67)) do the same. None of the five raises a BSC refresh compare-match interrupt, so for that source the fact rests on the manual alone. Which register bits hold each module's level is in [SH7604 IPRA and IPRB bit assignment](intc-ipra-iprb-bit-assignment.md).

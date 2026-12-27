---
id: "cpu-sh2-sleep-mode-wake"
title: "SH7604 sleep mode ends on an interrupt, a DMA address error or a reset"
area: "sh2"
evidence: "emulator"
agreement: "consistent"
---

# SH7604 sleep mode ends on an interrupt, a DMA address error or a reset

With the SBY bit of the standby control register (SBYCR) at 0, the SLEEP instruction puts the SH7604 into sleep mode: the CPU stops but keeps its register contents, and the on-chip peripheral modules keep running. Sleep mode ends on an interrupt that the CPU can accept (it then runs interrupt exception handling), on a DMA address error (DMA address error exception handling follows), or on a power-on or manual reset. An interrupt whose level is not above the mask level in SR, or an on-chip peripheral interrupt disabled at its module, does not end sleep mode.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.389, sections 14.3.1 and 14.3.2 (PDF 405). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [ares, SLEEP](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/instructions.cpp#L689-L696). SLEEP repeats until an exception has been taken.
- Emulator: [ares, 32X interrupt dispatch](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/sh7604.cpp#L20-L37). A 32X interrupt is taken only above the SR mask level, and taking it sets the flag that ends SLEEP.
- Emulator: [MAME, SLEEP](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/devices/cpu/sh/sh.cpp#L1659-L1673). SLEEP re-executes while the CPU is in sleep mode.
- Emulator: [MAME, exception entry](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/devices/cpu/sh/sh2.cpp#L462-L472). An accepted exception ends sleep mode and returns past the SLEEP.
- Emulator: [MAME, SH7604 interrupt check](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/devices/cpu/sh/sh7604.cpp#L366-L377). An interrupt at or below the SR mask level has no effect.

## Notes

Sleep mode stops only the CPU, so it is not a halt of the whole chip; with SBY at 1 the same instruction enters standby mode instead, which section 14.4 (same page) describes separately. ares and MAME, two independent SH-2 cores, keep a sleeping CPU on the SLEEP instruction until an interrupt above the SR mask level is accepted. Neither models the wake on a DMA address error, which rests on the manual alone. Agreement is `consistent` for the interrupt case.

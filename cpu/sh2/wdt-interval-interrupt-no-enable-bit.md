---
id: "cpu-sh2-wdt-interval-interrupt-no-enable-bit"
title: "The SH7604 WDT interval interrupt has no enable bit"
area: "sh2"
evidence: "emulator"
agreement: "consistent"
---

# The SH7604 WDT interval interrupt has no enable bit

WTCSR has no interrupt-enable bit. In interval timer mode (WT/IT = 0) with the timer running (TME = 1), every WTCNT overflow from H'FF to H'00 sets OVF and requests the interval interrupt ITI. Whether it is taken depends only on the WDT level in IPRA bits 7-4 and the SR mask; its vector comes from VCRWDT bits 14-8.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.89, section 5.3.1, bits 7 to 4 (PDF 105); printed p.91, section 5.3.3 (PDF 107); printed p.322, section 12.2.2 (PDF 338); printed p.328-329, sections 12.3.2 and 12.3.4 (PDF 344-345). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [MAME, WDT interrupt selection](https://github.com/mamedev/mame/blob/c8ce1abda27d38f3e0c60f6e2e0c809ddfa5bc18/src/devices/cpu/sh/sh7604.cpp#L1557-L1566). OVF (WTCSR bit 7) alone raises the request at the WDT level, with the vector from VCRWDT bits 14-8; no enable bit is tested.
- Emulator: [ares, WDT counter](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/timer.cpp#L25-L44). In interval mode with TME set, an overflow sets OVF and the pending interrupt with no enable check.
- Emulator: [Mednafen (beetle-saturn fork), WDT overflow](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095.inc#L1034-L1051). In watchdog timer mode an overflow sets WOVF in RSTCSR; in interval mode it sets OVF and recomputes the pending interrupt, with no enable bit.

## Notes

In interval mode all three emulators raise the interval interrupt from OVF alone, as do jgenesis ([WDT counter](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/wdt.rs#L69-L84)) and PicoDrive ([WDT interrupt](https://github.com/irixxxx/picodrive/blob/6eddbc4b737bb7cf4a1e64f4db6fa9fccdf0a41f/pico/32x/sh2soc.c#L258-L282)), so agreement is `consistent`. jgenesis and PicoDrive do not model watchdog timer mode and raise the same request in it too. Mednafen also shows OVF not set in watchdog timer mode, as the manual says. How WTCSR is written is in [SH7604 WTCSR and WTCNT share one write address, selected by the upper byte](wdt-write-key-selects-register.md).

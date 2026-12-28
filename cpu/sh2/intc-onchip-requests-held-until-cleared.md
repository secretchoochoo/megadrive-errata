---
id: "cpu-sh2-intc-onchip-requests-held-until-cleared"
title: "SH7604 on-chip interrupt requests stay asserted until the flag is cleared"
area: "sh2"
evidence: "emulator"
agreement: "conflict"
---

# SH7604 on-chip interrupt requests stay asserted until the flag is cleared

An SH7604 on-chip peripheral interrupt request is held, not pulsed: it stays asserted while the module's status flag and its enable bit are both set. A handler that returns without clearing the flag (or before the clear has reached the module) is entered again for the same request. The manual says this outright for the BSC refresh compare-match interrupt, and its interrupt usage notes ask for a clear, a synchronising read of the same register and a short gap before RTE or an SR change, so that an on-chip source is not taken twice.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.105, section 5.7, note 3, on-chip interrupt sources (PDF 121); printed p.148, section 7.2.7, RTCOR compare match (PDF 164). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [Mednafen (beetle-saturn fork), pending interrupt recompute](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095.inc#L4692-L4698). The pending interrupt is recomputed from the module flags and enables against the SR mask, also after acceptance, so a flag left set is taken again once the mask drops.
- Emulator: [jgenesis, internal interrupt level](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/registers.rs#L340-L379). The internal request is rebuilt from the DMAC, SCI and WDT flags on every peripheral tick, with no acknowledge step, so it stays asserted while the flag is set.
- Emulator (dissenting): [ares, on-chip interrupt acceptance](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/interrupts.cpp#L4-L28). The FRT, DMAC and WDT pending bits are cleared when the interrupt is accepted, whatever the module flag holds. The DMAC and WDT bits are set only at the transfer end or overflow, so each of those requests is taken once; the FRT bit is set again on the next counter step while its flag and enable stay set.
- Emulator (dissenting): [PicoDrive, interrupt acknowledge](https://github.com/irixxxx/picodrive/blob/6eddbc4b737bb7cf4a1e64f4db6fa9fccdf0a41f/pico/32x/32x.c#L21-L34). Acknowledging an internal interrupt clears the pending request, marked auto-clear in the source, without looking at the module flag.
- Emulator (dissenting): [MAME, interrupt acceptance](https://github.com/mamedev/mame/blob/c8ce1abda27d38f3e0c60f6e2e0c809ddfa5bc18/src/devices/cpu/sh/sh7604.cpp#L378-L385). Accepting an internal interrupt drops the internal level until the next recalculation, which runs on peripheral register writes, so a handler that leaves the flag set is not re-entered by it.

## Notes

Mednafen and jgenesis model the request as a level; ares, PicoDrive and MAME clear it on acceptance (ares re-raises only its FRT request). With two emulators for the manual's reading and three against, agreement is `conflict` until a test ROM settles it. The manual's statement is explicit only for the BSC compare-match interrupt, which none of the five emulators models; for the other modules the held behaviour is inferred from the usage note, and that inferred part is what the emulators disagree on.

---
id: "32x-interrupts-stay-pending-while-masked"
title: "VRES, H and PWM interrupts stay pending while masked"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# VRES, H and PWM interrupts stay pending while masked

When one of the 32X interrupts VRES, H or PWM has been raised and is then masked in the SH-2 interrupt mask register ($20004000) before the CPU takes it, the request is not lost: the manual says it continues to be asserted until it is cleared.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.29 (PDF 31). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [PicoDrive, interrupt latching](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/32x.c#L76-L87). VRES is latched unconditionally; V, H and PWM are latched when they occur while enabled.
- Emulator: [PicoDrive, SH-2 mask write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L852-L867). A mask write stores the new mask and does not clear latched V, H or PWM requests.
- Emulator: [jgenesis, SH-2 interrupt level](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/registers.rs#L76-L94). A pending reset, H or PWM request keeps its level asserted without regard to the mask.
- Emulator: [ares, SH-2 interrupt dispatch](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/sh7604.cpp#L27-L37). H and PWM requests stay active and are taken once enabled.
- Emulator: [MAME, H interrupt](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L1494-L1505). The H line is asserted and left asserted until cleared.
- Emulator: [MAME, PWM interrupt](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L830-L835). The PWM line is asserted and left asserted until cleared.
- Emulator: [MAME, master SH-2 mask write](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L1165-L1190). A mask write updates the enables and re-evaluates only the V line, leaving asserted H and PWM lines as they are.

## Notes

The manual lists V with these three. V has its own note, [V interrupt pending while masked](vint-pending-while-masked.md), because emulators disagree on it.

For H and PWM all four emulators retain a request that was raised before it was masked: a later mask write does not clear it, and it is still taken once unmasked. They differ on delivery while masked. PicoDrive, jgenesis and MAME keep the request asserted to the SH-2 while it is masked; ares holds it and delivers it only once the mask bit is set again. The manual's wording reads like the first, but every emulator retains the request, which is the claim this note makes, so ares is not counted as a dissent. PicoDrive and jgenesis latch H and PWM only when they occur while enabled, which matches the manual's case. For VRES, PicoDrive latches it without regard to the mask and jgenesis keeps its level asserted until cleared; ares and MAME were not read for VRES. CMD behaves differently; see [CMD interrupt is negated while masked](cmd-interrupt-negated-while-masked.md). Agreement is `consistent`.

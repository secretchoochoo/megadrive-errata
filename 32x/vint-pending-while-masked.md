---
id: "32x-vint-pending-while-masked"
title: "V interrupt pending while masked"
area: "32x"
evidence: "emulator"
agreement: "conflict"
---

# V interrupt pending while masked

The manual groups the 32X V interrupt with VRES, H and PWM: once raised, a V interrupt that is masked in the SH-2 interrupt mask register ($20004000) before the CPU takes it keeps being asserted until it is cleared.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.29 (PDF 31). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [PicoDrive, interrupt latching](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/32x.c#L76-L87). A V request that occurs while enabled is latched.
- Emulator: [PicoDrive, SH-2 mask write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L852-L867). A later mask write does not clear a latched V request.
- Emulator: [MAME, V interrupt](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L1471-L1488). The V request is kept pending; the line is asserted only while V is enabled.
- Emulator: [MAME, V interrupt clear](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L1299-L1300). A write to the clear register removes the V request; nothing at the end of VBlank does.
- Emulator (dissenting): [ares, VBlank handling](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/m32x.cpp#L68-L73). The V request follows the VBlank level, so it drops when VBlank ends.
- Emulator (dissenting): [jgenesis, V interrupt](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/registers.rs#L208-L222). The pending V request is cleared when VBlank ends.

## Notes

Retention: PicoDrive and MAME keep a V request until its clear register is written, as the manual describes. ares makes the request follow the VBlank level, and jgenesis clears it when VBlank ends, so in both a V request that stays masked through the whole VBlank is lost. Mask gating is a separate point: PicoDrive keeps the request asserted to the SH-2 while masked, while MAME, ares and jgenesis assert it only while V is enabled (MAME asserts it again on unmask). The conflict is about retention: two emulators keep the request and two drop it. No test ROM or measurement was found to settle it, so agreement is `conflict`. The other interrupts are in [VRES, H and PWM interrupts stay pending while masked](interrupts-stay-pending-while-masked.md).

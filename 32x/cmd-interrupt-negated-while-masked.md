---
id: "32x-cmd-interrupt-negated-while-masked"
title: "CMD interrupt is negated while masked"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# CMD interrupt is negated while masked

Unlike VRES, V, H and PWM, a pending CMD interrupt that is masked in the SH-2 interrupt mask register before it is taken is negated while the mask is in place. The request is still remembered until it is cleared, so unmasking CMD asserts the interrupt again.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.29 (PDF 31). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [PicoDrive, CMD interrupt level](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/32x.c#L89-L102). The CMD line is the mask bit combined with the pending bit, recomputed on each change.
- Emulator: [jgenesis, SH-2 interrupt level](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/registers.rs#L44-L94). CMD is asserted only while pending and enabled, and the level is recomputed when the mask is written.
- Emulator: [ares, SH-2 interrupt dispatch](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/sh7604.cpp#L27-L37). CMD is taken only while enabled and stays active otherwise.
- Emulator (dissenting): [MAME, CMD interrupt request](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L670-L688). A CMD raised while masked is logged and never asserted.

## Notes

The other 32X interrupts are in [VRES, H and PWM interrupts stay pending while masked](interrupts-stay-pending-while-masked.md). ares, jgenesis and PicoDrive keep a masked CMD request and assert it again once unmasked. MAME dissents: a CMD raised while masked is logged and never asserted. Agreement is `consistent`, with the MAME behaviour recorded as a dissent.

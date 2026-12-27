---
id: "32x-vdp-fill-address-increment"
title: "32X VDP fill increments only address bits A8 to A1"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# 32X VDP fill increments only address bits A8 to A1

During a 32X VDP fill, address bits A16 to A9 of the auto fill start address ($A15186, $20004106) stay fixed and only A8 to A1 are incremented. The length register takes the word count minus one, 0 to 255.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.36 (PDF 38). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, VDP fill](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/vdp.cpp#L86-L93). Only the low byte of the word address increments.
- Emulator: [jgenesis, VDP fill address](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/vdp/registers.rs#L181-L185). Only the low 8 bits of the word address increment.
- Emulator: [MAME, VDP fill](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L1098-L1106). Only the low byte of the word address increments.
- Emulator: [PicoDrive, VDP fill](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L749-L758). Fills length plus one words, incrementing only the low 8 bits of the word address.

## Notes

Because A16 to A9 are held, a fill longer than the words left before the end of its 256-word block wraps to the start of the same block; the page does not describe that case in words. All four emulators increment only the low 8 bits of the word address, which gives that wrap. Agreement is `consistent`.

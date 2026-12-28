---
id: "32x-vdp-wrong-owner-read-undefined"
title: "32X VDP read by the CPU without access returns undefined data"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# 32X VDP read by the CPU without access returns undefined data

The FM bit decides which side may use the 32X frame buffer, overwrite image, VDP registers and palette: the 68000 when FM is 0, the SH-2s when FM is 1. A read from the side that does not hold access returns undefined data, according to the pages cited; they do not describe a bus error.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.14 (PDF 16, 68000 side); printed p.15 (PDF 17, figure 3.2); printed p.16 (PDF 18, SH-2 side). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, 68000 frame buffer read](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/bus-external.cpp#L10-L14). With FM at 1 the read returns the current bus value.
- Emulator: [ares, SH-2 frame buffer read](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/bus-internal.cpp#L24-L29). With FM at 0 the read returns the current bus value.
- Emulator: [jgenesis, SH-2 register and palette reads](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/bus.rs#L337-L367). With FM at 0, VDP register and palette reads return all ones.
- Emulator: [jgenesis, SH-2 frame buffer read](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/bus.rs#L423-L445). With FM at 0, frame buffer reads return all ones.
- Emulator: [PicoDrive, 68000 VDP register and palette reads](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L1084-L1092). These reads return real data without an FM check.
- Emulator: [MAME, VDP register reads](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L944-L953). Register reads are not gated by FM; a comment says such a read would otherwise be undefined.

## Notes

No emulator faults or waits on these reads, and the value returned differs: ares returns the current bus value for the frame buffer, jgenesis returns all ones, and PicoDrive and MAME leave some of these reads ungated and return real data. Any of these values fits 'undefined', so agreement is `consistent`.

Section 4.2 (printed p.75, PDF 74) words the 68000 case differently: it says a 68000 access to these blocks waits until FM is 0, and that an SH-2 access is cut off when the 68000 clears FM. Read as a hardware wait, that disagrees with the undefined read on printed p.14; it can also be read as advice to software. None of the emulators read implements a wait. The write case is in [32X VDP write by the CPU without access is ignored](vdp-wrong-owner-write-ignored.md).

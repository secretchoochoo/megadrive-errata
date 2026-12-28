---
id: "32x-vdp-wrong-owner-write-ignored"
title: "32X VDP write by the CPU without access is ignored"
area: "32x"
evidence: "emulator"
agreement: "conflict"
---

# 32X VDP write by the CPU without access is ignored

A write to the 32X frame buffer, overwrite image, VDP registers or palette from the side that does not hold access under the FM bit (the 68000 needs FM 0, the SH-2s need FM 1) is ignored.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.14 (PDF 16, 68000 side); printed p.15 (PDF 17, figure 3.2); printed p.16 (PDF 18, SH-2 side). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, 68000 frame buffer write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/bus-external.cpp#L44-L63). With FM at 1, 68000 frame buffer and overwrite writes are dropped.
- Emulator: [ares, SH-2 VDP register and palette writes](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-internal.cpp#L297-L356). With FM at 0, SH-2 register and palette writes are dropped.
- Emulator: [jgenesis, SH-2 register and palette writes](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/bus.rs#L506-L543). With FM at 0, VDP register and palette writes are ignored.
- Emulator: [jgenesis, SH-2 frame buffer write](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/bus.rs#L554-L563). With FM at 0, frame buffer writes are ignored.
- Emulator: [PicoDrive, 68000 VDP and palette writes](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L1178-L1193). 68000 register and palette writes take effect only with FM at 0.
- Emulator: [MAME, VDP register writes](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L1022-L1038). Register writes from the side without access return early.
- Emulator (dissenting): [PicoDrive, SH-2 frame buffer byte write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L1747-L1750). SH-2 frame buffer byte writes are stored with no FM check.
- Emulator (dissenting): [MAME, 68000 frame buffer write](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L262-L290). 68000 frame buffer writes are stored with no FM check.

## Notes

For VDP registers all four emulators drop a write from the side without access. For the frame buffer and palette they split: ares and jgenesis drop these writes, while PicoDrive stores frame buffer writes and MAME stores frame buffer and palette writes with no FM check. No test ROM or measurement was found to settle the frame buffer and palette case, so agreement is `conflict`.

Section 4.2 (printed p.75, PDF 74) says a 68000 access to these blocks waits until FM is 0, which reads differently from an ignored write; see the Notes of [32X VDP read by the CPU without access returns undefined data](vdp-wrong-owner-read-undefined.md).

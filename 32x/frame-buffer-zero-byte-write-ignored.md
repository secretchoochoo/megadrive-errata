---
id: "32x-frame-buffer-zero-byte-write-ignored"
title: "A zero byte written to the 32X frame buffer is ignored"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# A zero byte written to the 32X frame buffer is ignored

The 32X frame buffer accepts byte writes, but a byte write whose data is 0 is ignored. The manual says this holds for writes from the 68000 and from the SH-2.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.76 (PDF 75, section 4.3). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, 68000 frame buffer byte write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/bus-external.cpp#L44-L53). A zero byte written by the 68000 is dropped.
- Emulator: [ares, SH-2 frame buffer byte write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/bus-internal.cpp#L46-L54). A zero byte written by the SH-2 is dropped.
- Emulator: [jgenesis, frame buffer byte write](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/vdp.rs#L569-L588). A zero byte returns before the write.
- Emulator: [MAME, frame buffer byte write](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L262-L290). Byte writes skip a zero byte.
- Emulator: [PicoDrive, frame buffer byte write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L1360-L1365). Only a nonzero byte is stored.

## Notes

The statement sits in the section on Z80 access, but its wording covers both the 68000 and the SH-2. All four emulators drop a zero byte; ares shows it for both CPUs. MAME's source comment says the behaviour was tested on hardware, which is a claim in the source and not a published measurement. Agreement is `consistent`.

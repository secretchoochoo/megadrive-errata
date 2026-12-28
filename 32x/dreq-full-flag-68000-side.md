---
id: "32x-dreq-full-flag-68000-side"
title: "DREQ FIFO full flag on the 68000 side"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# DREQ FIFO full flag on the 68000 side

On the 68000 side the DREQ control register at $A15106 reports the DREQ FIFO full condition in bit 7, with 0 meaning a write can be made and 1 meaning it cannot. The SH-2 view of the same register, at $20004006, shows FULL in bit 15 and EMPT in bit 14, but labels them as frame buffer write cache flags, so whether they report the DREQ FIFO from the SH-2 side is not settled (see Notes).

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.21 (PDF 23, 68000 side); printed p.30 (PDF 32, SH-2 side). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [PicoDrive, DREQ control bit names](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/pico_int.h#L623-L626). Defines the 68000-side FIFO full flag as bit 7 of the DREQ control register.
- Emulator: [ares, 68000 read of A15106](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-external.cpp#L33-L41). The 68000 read places the FIFO full state in bit 7.
- Emulator: [jgenesis, DREQ control reads](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/registers.rs#L397-L412). The 68000 read reports full in bit 7; the SH-2 read reports full in bit 15 and empty in bit 14.
- Emulator: [MAME, 68000 read of the DREQ control register](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L342-L351). Sets bit 7 and also bit 15 when the FIFO is full.
- Emulator: [ares, SH-2 read of 4006](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-internal.cpp#L31-L38). The SH-2 read reports the DREQ FIFO empty and full states in bits 14 and 15.
- Emulator: [PicoDrive, SH-2 read of 4006](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L789-L790). The SH-2 read hides bit 7 and always sets bit 14, so FULL never reads as set from the SH-2.
- Emulator: [MAME, SH-2 read of 4006](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L1274-L1278). The SH-2 read of 4006 returns the 68000 read value, so it has no empty bit.

## Notes

All four emulators put the FIFO full flag in bit 7 of the 68000 read, as the manual does, so agreement is `consistent` for the 68000-side claim. MAME also sets bit 15 on that read, which the manual shows as unused.

The SH-2 view is a `conflict` among implementations. ares and jgenesis report the DREQ FIFO in bits 15 and 14; PicoDrive treats those bits as frame buffer flags that never read full and always read empty; MAME returns the same value as the 68000 read, with no empty bit. The manual's SH-2 page (printed p.30) labels the two bits as frame buffer write cache full and empty, while the 68000 side calls bit 7 the DMA FIFO full flag, so the SH-2-side meaning is not settled by any source here.

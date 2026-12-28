---
id: "32x-frame-buffer-swap-at-vblank"
title: "A frame buffer swap written during display waits for VBlank"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# A frame buffer swap written during display waits for VBlank

The FS bit of the frame buffer control register ($A1518A, $2000410A) selects which of the two frame buffers is displayed. A write to FS is always accepted, but when it is written during active display the swap takes effect only at the next vertical blank.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.35 (PDF 37). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, FS write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/vdp.cpp#L95-L102). The requested bank becomes active at once only in VBlank or blank mode.
- Emulator: [ares, VBlank handling](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/m32x.cpp#L68-L73). The requested bank is applied at VBlank.
- Emulator: [jgenesis, FS write](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/vdp.rs#L548-L556). A write takes effect at once only in VBlank or blank mode.
- Emulator: [jgenesis, VBlank start](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/vdp.rs#L311-L325). A pending swap is applied when VBlank starts.
- Emulator: [PicoDrive, VBlank start](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/32x.c#L310-L319). A pending swap is applied at the start of VBlank.
- Emulator (dissenting): [MAME, FS write](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L1109-L1119). A write to FS calls the swap at once.

## Notes

The page advises software to confirm VBLK is 1 or that FS has changed before using the frame buffer after a swap. What FS reads back before the swap is in [FS reads back the displayed frame buffer](frame-buffer-fs-reads-displayed-bank.md). ares, jgenesis and PicoDrive hold a swap written during display until VBlank and apply it at once in VBlank or blank mode. MAME dissents: it swaps at once. Agreement is `consistent`, with the MAME behaviour recorded as a dissent.

---
id: "32x-frame-buffer-fs-reads-displayed-bank"
title: "FS reads back the displayed frame buffer"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# FS reads back the displayed frame buffer

After FS is written during active display, a read of FS keeps returning the frame buffer currently shown until the next vertical blank, not the value just written.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.35 (PDF 37). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, frame buffer control read](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-external.cpp#L150-L159). The FS bit read returns the bank currently displayed.
- Emulator: [jgenesis, frame buffer control read](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/vdp.rs#L698-L714). The FS bit read returns the displayed frame buffer.
- Emulator: [PicoDrive, frame buffer control write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L729-L738). A write during display only records the requested bank, so the register keeps reading the displayed one.
- Emulator (dissenting): [MAME, frame buffer swap](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L1000-L1019). The swap and its read-back change at once, without waiting for VBlank.

## Notes

The timing of the swap itself is in [A frame buffer swap written during display waits for VBlank](frame-buffer-swap-at-vblank.md). ares, jgenesis and PicoDrive keep reading back the displayed bank until the swap happens. MAME dissents: it swaps at once and its read-back follows the write; its source comment says the gated version made things worse. Agreement is `consistent`, with the MAME behaviour recorded as a dissent.

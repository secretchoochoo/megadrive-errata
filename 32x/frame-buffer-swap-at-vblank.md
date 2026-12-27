---
id: "32x-frame-buffer-swap-at-vblank"
title: "A frame buffer swap written during display waits for VBlank"
area: "32x"
evidence: "manual"
agreement: "open"
---

# A frame buffer swap written during display waits for VBlank

The FS bit of the frame buffer control register ($A1518A, $2000410A) selects which of the two frame buffers is displayed. A write to FS is always accepted, but when it is written during active display the swap takes effect only at the next vertical blank.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.35 (PDF 37). Inventory: `32XUSHardwareManual.pdf`.

## Notes

The page advises software to confirm VBLK is 1 or that FS has changed before using the frame buffer after a swap. What FS reads back before the swap is in [FS reads back the displayed frame buffer](frame-buffer-fs-reads-displayed-bank.md). Nothing beyond the manual was found, so agreement is `open`.

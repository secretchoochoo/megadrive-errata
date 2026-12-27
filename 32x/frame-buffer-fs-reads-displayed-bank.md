---
id: "32x-frame-buffer-fs-reads-displayed-bank"
title: "FS reads back the displayed frame buffer"
area: "32x"
evidence: "manual"
agreement: "open"
---

# FS reads back the displayed frame buffer

After FS is written during active display, a read of FS keeps returning the frame buffer currently shown until the next vertical blank, not the value just written.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.35 (PDF 37). Inventory: `32XUSHardwareManual.pdf`.

## Notes

The timing of the swap itself is in [A frame buffer swap written during display waits for VBlank](frame-buffer-swap-at-vblank.md). Nothing beyond the manual was found, so agreement is `open`.

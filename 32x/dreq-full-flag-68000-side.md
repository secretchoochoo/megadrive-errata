---
id: "32x-dreq-full-flag-68000-side"
title: "DREQ FIFO full flag on the 68000 side"
area: "32x"
evidence: "manual"
agreement: "open"
---

# DREQ FIFO full flag on the 68000 side

On the 68000 side the DREQ control register at $A15106 reports the DREQ FIFO full condition in bit 7, with 0 meaning a write can be made and 1 meaning it cannot. The SH-2 view of the same register, at $20004006, places a FULL flag in bit 15 and an EMPTY flag in bit 14 instead, so the flag position depends on which CPU reads it.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.21 (PDF 23, 68000 side); printed p.30 (PDF 32, SH-2 side). Inventory: `32XUSHardwareManual.pdf`.

## Notes

The SH-2 side description labels its two bits as frame buffer write cache full and empty, while the 68000 side calls bit 7 the DMA FIFO full flag. The SH-2 page also refers the reader to the 68000 side description. Whether the SH-2 bits really track the DREQ FIFO, as the shared register suggests, is not settled by the manual; nothing beyond the manual was found, so agreement is `open`.

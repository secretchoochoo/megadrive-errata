---
id: "32x-vdp-wrong-owner-read-undefined"
title: "32X VDP read by the CPU without access returns undefined data"
area: "32x"
evidence: "manual"
agreement: "open"
---

# 32X VDP read by the CPU without access returns undefined data

The FM bit decides which side may use the 32X frame buffer, overwrite image, VDP registers and palette: the 68000 when FM is 0, the SH-2s when FM is 1. A read from the side that does not hold access returns undefined data, according to the pages cited; they do not describe a bus error.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.14 (PDF 16, 68000 side); printed p.15 (PDF 17, figure 3.2); printed p.16 (PDF 18, SH-2 side). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Section 4.2 (printed p.75, PDF 74) words the 68000 case differently: it says a 68000 access to these blocks waits until FM is 0, and that an SH-2 access is cut off when the 68000 clears FM. Read as a hardware wait, that disagrees with the undefined read on printed p.14; it can also be read as advice to software. Agreement is `open`: no emulator source, test ROM or measurement was found to settle it. The write case is in [32X VDP write by the CPU without access is ignored](vdp-wrong-owner-write-ignored.md).

---
id: "32x-vdp-wrong-owner-write-ignored"
title: "32X VDP write by the CPU without access is ignored"
area: "32x"
evidence: "manual"
agreement: "open"
---

# 32X VDP write by the CPU without access is ignored

A write to the 32X frame buffer, overwrite image, VDP registers or palette from the side that does not hold access under the FM bit (the 68000 needs FM 0, the SH-2s need FM 1) is ignored.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.14 (PDF 16, 68000 side); printed p.15 (PDF 17, figure 3.2); printed p.16 (PDF 18, SH-2 side). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Section 4.2 (printed p.75, PDF 74) says a 68000 access to these blocks waits until FM is 0, which reads differently from an ignored write; see the Notes of [32X VDP read by the CPU without access returns undefined data](vdp-wrong-owner-read-undefined.md). Agreement is `open`.

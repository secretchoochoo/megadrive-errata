---
id: "32x-frame-buffer-zero-byte-write-ignored"
title: "A zero byte written to the 32X frame buffer is ignored"
area: "32x"
evidence: "manual"
agreement: "open"
---

# A zero byte written to the 32X frame buffer is ignored

The 32X frame buffer accepts byte writes, but a byte write whose data is 0 is ignored. The manual says this holds for writes from the 68000 and from the SH-2.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.76 (PDF 75, section 4.3). Inventory: `32XUSHardwareManual.pdf`.

## Notes

The statement sits in the section on Z80 access, but its wording covers both the 68000 and the SH-2. Nothing beyond the manual was found, so agreement is `open`.

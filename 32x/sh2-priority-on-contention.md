---
id: "32x-sh2-priority-on-contention"
title: "The SH-2 wins simultaneous 68000 and SH-2 access"
area: "32x"
evidence: "manual"
agreement: "open"
---

# The SH-2 wins simultaneous 68000 and SH-2 access

When the 68000 and an SH-2 access the same 32X area at the same time, the SH-2 is served first. Otherwise access is first come, first served, and the second access waits for the first to finish.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.8 (PDF 11, cartridge ROM); printed p.14 (PDF 16). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Nothing beyond the manual was found, so agreement is `open`.

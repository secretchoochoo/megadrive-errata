---
id: "32x-sh2-cartridge-rom-waits"
title: "SH-2 access to cartridge ROM takes 6 to 15 waits"
area: "32x"
evidence: "manual"
agreement: "open"
---

# SH-2 access to cartridge ROM takes 6 to 15 waits

An SH-2 read or write of cartridge ROM in 32X mode takes between 6 and 15 wait states on top of the SH-2's two-clock minimum bus cycle. The 68000 takes between 0 and 5 waits for the same area.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.77 (PDF 76, section 4.4). Inventory: `32XUSHardwareManual.pdf`.

## Notes

The manual gives only the range, not which conditions give the minimum or the maximum. Agreement is `open`: no test ROM or measurement was found.

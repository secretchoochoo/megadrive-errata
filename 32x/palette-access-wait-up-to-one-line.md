---
id: "32x-palette-access-wait-up-to-one-line"
title: "32X palette access can wait up to one line"
area: "32x"
evidence: "manual"
agreement: "open"
---

# 32X palette access can wait up to one line

A 32X palette access takes at least 5 waits from the SH-2, and 2 (read) or 3 (write) from the 68000. When the access competes with the VDP's own palette use, the CPU can be held for up to about 64 microseconds, one display line.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.77 (PDF 76, section 4.4). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Printed p.35 (PDF 37) says palette access is possible only during blanking, or at any time in direct colour mode. Agreement is `open`: no test ROM or measurement was found.

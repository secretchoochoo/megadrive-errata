---
id: "32x-sh2-cache-through-addresses"
title: "The SH-2 sees each 32X block at a cached and a cache-through address"
area: "32x"
evidence: "manual"
agreement: "open"
---

# The SH-2 sees each 32X block at a cached and a cache-through address

In the SH-2 memory map every 32X block appears twice: at a cache address and at a cache-through address $20000000 higher. The frame buffer is at $04000000 and $24000000, and the system registers at $00004000 and $20004000.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.15 (PDF 17, figure 3.2); printed p.16 (PDF 18). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Printed p.16 says the system and VDP registers must be read through the cache-through address, because the other CPU or the VDP can change them behind the cache. Nothing beyond the manual was found, so agreement is `open`.

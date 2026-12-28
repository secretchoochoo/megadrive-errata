---
id: "32x-sh2-cache-through-addresses"
title: "The SH-2 sees each 32X block at a cached and a cache-through address"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# The SH-2 sees each 32X block at a cached and a cache-through address

In the SH-2 memory map every 32X block appears twice: at a cache address and at a cache-through address $20000000 higher. The frame buffer is at $04000000 and $24000000, and the system registers at $00004000 and $20004000.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.15 (PDF 17, figure 3.2); printed p.16 (PDF 18). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [PicoDrive, SH-2 map, CS0](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L2452-L2458). The same handlers are installed in the cached and cache-through regions.
- Emulator: [PicoDrive, SH-2 map, frame buffer](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L2467-L2473). The frame buffer is mapped at both 0x04 and 0x24 regions.
- Emulator: [ares, SH7604 bus](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/bus.cpp#L1-L13). Cached and cache-through areas reach the same bus address with the top bits removed.
- Emulator: [MAME, SH-2 address decode](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/devices/cpu/sh/sh2.cpp#L141-L150). Accesses below 0x40000000 are masked, so both views reach the same device.

## Notes

Printed p.16 says the system and VDP registers must be read through the cache-through address, because the other CPU or the VDP can change them behind the cache. PicoDrive, ares and MAME map both views to the same devices. Agreement is `consistent`.

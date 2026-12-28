---
id: "cpu-sh2-dmac-round-robin-starts-channel-1"
title: "SH7604 DMAC round-robin mode starts with channel 1"
area: "sh2"
evidence: "manual"
agreement: "conflict"
---

# SH7604 DMAC round-robin mode starts with channel 1

With DMAOR PR = 1 (round-robin), the SH7604 DMAC moves the channel that just transferred to the bottom of the priority order after each transfer. For the first transfer after a reset, channel 1 has priority over channel 0. With PR = 0 (the reset value) the order is fixed, channel 0 first.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.243, section 9.2.7, bit 3 (PDF 259). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator (dissenting): [Mednafen (beetle-saturn fork), round-robin state at power-on](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095.inc#L487). The round-robin channel pointer starts at 0 at power-on.
- Emulator (dissenting): [Mednafen (beetle-saturn fork), round-robin DMA loop](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095.inc#L750-L765). With DMAOR bit 3 set, the channel named by the pointer is tried first and the pointer flips after each try, so channel 0 is served first after power-on; with the bit clear, channel 0 runs before channel 1.

## Notes

Only one emulator models round-robin mode, and it starts with channel 0, against the manual's channel 1. MAME, ares and PicoDrive ignore DMAOR PR, and jgenesis marks channel priority as not yet done ([channel selection](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/dma.rs#L301)). One emulator against the manual cannot grade it wrong, so evidence stays at the manual level and agreement is `conflict` until a test ROM settles it. Mednafen sets the pointer only at power-on, not on a manual reset.

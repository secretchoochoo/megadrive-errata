---
id: "cpu-sh2-dmac-te-only-on-count-zero"
title: "SH7604 DMAC sets TE only when the transfer count reaches 0"
area: "sh2"
evidence: "emulator"
agreement: "consistent"
---

# SH7604 DMAC sets TE only when the transfer count reaches 0

The SH7604 DMAC sets a channel's transfer-end flag TE (CHCR bit 1) only when its transfer count register TCR reaches 0. A transfer stopped early, by an NMI, a DMA address error, or software clearing DE in CHCR or DME in DMAOR, leaves TE at 0, so it raises no transfer-end interrupt even with IE set.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.240-241, section 9.2.4, bits 2-1 (PDF 256-257); printed p.283, section 9.3.8 (PDF 299). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [MAME, DMA end of transfer](https://github.com/mamedev/mame/blob/c8ce1abda27d38f3e0c60f6e2e0c809ddfa5bc18/src/devices/cpu/sh/sh7604.cpp#L769-L786). TE is set, with TCR at 0, only in the branch reached when the count is used up.
- Emulator: [ares, DMA transfer step](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/dma.cpp#L69-L74). TE is set, and the interrupt flagged when IE is 1, only when the decremented TCR reaches 0.
- Emulator: [Mednafen (beetle-saturn fork), DMA transfer step](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095.inc#L721-L726). Sets TE only when TCR is 0 after the transfer unit.
- Emulator (dissenting): [PicoDrive, auto-request DMA and completion](https://github.com/irixxxx/picodrive/blob/6eddbc4b737bb7cf4a1e64f4db6fa9fccdf0a41f/pico/32x/sh2soc.c#L77-L173). The completion routine sets TE unconditionally. The auto-request path loops while the signed count is above 0, taking four per TS = 11 unit, then always calls it, so a count the 16-byte units do not use up exactly (TCR 1-3, or any count not a multiple of four when the incrementing memory-to-memory fast path is not taken) ends with TE set and TCR nonzero.

## Notes

MAME, ares and Mednafen agree, as does jgenesis ([TE at TCR 0](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/dma.rs#L448-L449)) PicoDrive completes its external-request paths only at TCR 0 ([DREQ1 path](https://github.com/irixxxx/picodrive/blob/6eddbc4b737bb7cf4a1e64f4db6fa9fccdf0a41f/pico/32x/sh2soc.c#L593-L606)) but is cited as a dissent for its auto-request TS = 11 case above. With four emulators for the manual and one partly against, agreement is `consistent` under the README's rule. The NMIF and AE halts are explicit in ares ([channel loop guard](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/dma.cpp#L3)) and Mednafen ([run condition](https://github.com/libretro/beetle-saturn-libretro/blob/863e8760cc0a5017419b693821b18b1279f52272/mednafen/ss/sh7095.inc#L578-L583)); jgenesis stops a channel on an address error ([channel selection](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/dma.rs#L296-L299)). When an NMI or address error halt falls on the final transfer, TCR still reaches 0 and TE is set. While TE is 1, setting DE does not start a new transfer; TE is cleared by reading it as 1 and then writing 0.

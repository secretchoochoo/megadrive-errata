---
id: "z80-bus-z80-bus-request-during-dma"
title: "Hold the Z80 bus while a DMA from 68000 memory starts"
area: "z80-bus"
evidence: "community"
agreement: "consistent"
---

# Hold the Z80 bus while a DMA from 68000 memory starts

For a DMA from 68000 memory to VRAM, CRAM or VSRAM, software should request the Z80 bus ($A11100 = $0100) before it starts the transfer, so that the Z80 cannot access 68000 memory through its bank window while the DMA begins. The rule does not apply to VRAM fill or VRAM copy, which do not use the 68000 bus.

## Sources

- *Genesis Technical Bulletins* (dates as given per bulletin), Addendum 4, item 1, 'Regarding The DMA', step 1, in the addenda that follow bulletin #5 (dated 1990-11-26) (PDF 18). Inventory: `GenesisTechnicalBulletins.pdf`.

## Evidence

- Community: [SGDK, HALT_Z80_ON_DMA option](https://github.com/Stephane-D/SGDK/blob/d63c5bd24088bf4ef0cdb8ff371e0399ad6023fb/inc/config.h#L53-L60). The option is on by default and halts the Z80 during DMA; the comment says some consoles need it to avoid a rare corrupted DMA transfer, corrupted 68000 memory or a bad Z80 fetch when the Z80 accesses the main bus exactly as a DMA is triggered.
- Community: [SGDK, DMA_doDma](https://github.com/Stephane-D/SGDK/blob/d63c5bd24088bf4ef0cdb8ff371e0399ad6023fb/src/dma.c#L624-L635). With the option set, the library requests the Z80 bus just before writing the second command word, which starts the DMA, and releases it afterwards unless it was already held.
- Community: [Kabuto, Mega Drive hardware notes, section 'The bus system' and its footnote 2](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit). A Z80 access to 68000 memory waits while a DMA from RAM or ROM runs, and a Z80 ROM access during a DMA from 68000 RAM can corrupt RAM through glitches on the address bus; the footnote names this as one reason for the advice to pause the Z80 for DMA and calls the odds small.
- Community: [Red Eyes technical write-up, section 'Audio player'](https://docs.google.com/document/d/17pX_PS5uXSWoaS71JurC-DSKIV8ZAzlaP4o1jXbJ9CA/edit#heading=h.3rsbvvd8aoqa). A Z80 ROM access during a DMA is held until the DMA ends, with a very small chance of corrupting 68000 RAM; the player uses a handshake so the Z80 stays off the 68000 bus during DMA.

## Notes

The addendum lists three steps for every DMA other than fill and copy; the RAM placement of the destination command is a separate note (the DMA start command note), and the rewrite of the first word after a DMA from work RAM is not covered here. The Software Manual (printed p.26, PDF 36, inventory `GenesisSoftwareManual.pdf`) says only that the Z80 keeps running during a DMA from memory as long as it does not access 68000 memory, and does not ask for a bus request; the Technical Overview carries the same text. The community write-ups describe a handshake that keeps the Z80 driver off the bus as an alternative to the bus request. No emulator source modelling the corruption has been read.

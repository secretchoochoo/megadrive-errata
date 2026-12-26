---
id: "vdp-dma-start-command-from-ram"
title: "The command that starts a 68000-to-VDP DMA should be written from RAM"
area: "vdp"
evidence: "community"
agreement: "consistent"
---

# The command that starts a 68000-to-VDP DMA should be written from RAM

For a DMA from 68000 memory to VRAM, CRAM or VSRAM, the destination address command that starts the transfer should be written by code running in RAM, or taken from a copy of the command held in RAM and written as two separate word writes rather than one long write. The rule does not apply to VRAM fill or VRAM copy.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.82 (PDF 94), 'Precautions for M5 Software Programming' and its LIST 1. Inventory: `GenesisSoftwareManual.pdf`.
- *Genesis Technical Bulletins* (dates as given per bulletin), Addendum 4, item 1, 'Regarding The DMA', in the addenda that follow bulletin #5 (dated 1990-11-26) (PDF 18). Inventory: `GenesisTechnicalBulletins.pdf`.

## Evidence

- Community: [SGDK, DMA_doDma](https://github.com/Stephane-D/SGDK/blob/d63c5bd24088bf4ef0cdb8ff371e0399ad6023fb/src/dma.c#L616-L630). The library copies the DMA start command into a local RAM buffer and writes its two words to the control port from that buffer; the comment says writing the second word from memory avoids a possible failure on some consoles.

## Notes

The Technical Overview (p.82) carries the same text as the Software Manual and is not counted separately. The Software Manual gives the rule and an example that stores the command in work RAM and writes its two words in turn. The bulletin addendum, worded independently, lists three steps for every DMA other than fill and copy: request the Z80 bus, place the destination address setting in RAM, and, for transfers from work RAM, rewrite the first word of the destination after the DMA ends. Only the RAM placement is common to both documents; the Z80 bus request and the first-word rewrite appear only in the addendum and are not covered by this note. Neither document explains the cause, and no emulator source modelling it has been found.

SGDK, a community library, follows the rule for every DMA from 68000 memory; its comment gives no cause either.

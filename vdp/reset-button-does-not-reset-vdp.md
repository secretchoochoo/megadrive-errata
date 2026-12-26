---
id: "vdp-reset-button-does-not-reset-vdp"
title: "The reset button resets the 68000 but not the VDP"
area: "vdp"
evidence: "emulator"
agreement: "consistent"
---

# The reset button resets the 68000 but not the VDP

Pressing the reset button resets the 68000 but leaves the VDP running with its state intact. A DMA that was in progress continues after the reset, and VDP accesses made by the start-up code while it runs are lost. Start-up code should test the DMA busy bit of the status register before it touches the VDP.

## Sources

- *Genesis Technical Bulletins* (dates as given per bulletin), bulletin #12, dated 1991-09-09 (PDF 33). Inventory: `GenesisTechnicalBulletins.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, soft reset branch](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/genesis.c#L258-L265). A reset with the button only places the 68000 at a random point in the frame and resets the YM2612; the reset routine contains no VDP reset.
- Emulator: [Genesis Plus GX, reset button handler](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/libretro/libretro.c#L3735-L3742). The reset button handler calls only the soft form of that routine.
- Emulator: [BlastEm, reset handling](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L2106-L2121). A requested reset resets the Z80 and its bus request, the YM2612 and the 68000, and leaves the VDP alone.

## Notes

The same text appears in the untitled pages after bulletin #6 (PDF 21) and in the complement pages bound into the Software Manual copy #229 (complement p.18, PDF 146); these are versions of one Sega text. Bulletin #12 ends by advising against starting a DMA right after reset; the other two versions explain why, with a diagram of a reset that falls between the CPU writing the DMA parameters and the DMA starting. The BlastEm source carries a comment asking whether there is any sort of VDP reset, so this emulator agreement records modelling choices consistent with the bulletin rather than a measurement.

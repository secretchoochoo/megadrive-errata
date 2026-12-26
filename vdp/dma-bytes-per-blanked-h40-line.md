---
id: "vdp-dma-bytes-per-blanked-h40-line"
title: "Memory-to-VRAM DMA bytes on a blanked 40-cell line"
area: "vdp"
evidence: "emulator"
agreement: "manual-wrong"
---

# Memory-to-VRAM DMA bytes on a blanked 40-cell line

Per the manuals (Technical Overview p.45; Software Manual p.34), a memory-to-VRAM DMA during vertical blanking moves 205 bytes per line in 40-cell mode. Two emulators give 204. With the display disabled the blanked-line rate applies to the whole frame.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.45; p.3. Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.34 (PDF 44, DMA transfer capacity table). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, DMA timing comment](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L641-L652). Lists access slots per line for memory to VRAM: 16, 18 active and 166, 204 blanking. The blanking figure for the 40-cell line is 204, one lower than the manual's 205.
- Emulator: [Genesis Plus GX, dma_timing table](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L188-L192). Uses 16, 18 (active display) and 166, 204 (blanked display) as the memory-to-VRAM rate.
- Emulator: [BlastEm, refresh slots](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L569-L580). With 40-cell width six slots of each line are refresh slots and get no external access.
- Emulator: [BlastEm, blanked-line slot loop](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L5596-L5617). On a blanked line every slot that is not a refresh slot is an external slot, and the slot counter runs from 0 to 182 and then from 229 to 255 in 40-cell mode (set at L5437-L5438), 210 slots a line, so 204 external slots remain.
- Emulator: [BlastEm, external slot VRAM write](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L1190-L1208). Outside 128 KB mode a VRAM word from the FIFO is written one byte per external slot, so a memory-to-VRAM DMA on a blanked 40-cell line moves 204 bytes.
- Community: [Kabuto, Mega Drive hardware notes, section 'Memory access pattern'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.kigsjmavlim1). The VDP makes 210 memory accesses per line in 40-cell mode. The access list marks five refresh slots, which would leave 205; dissents from the two emulators.

## Notes

Genesis Plus GX gives 204 through its rate table, and BlastEm through its slot model (210 slots a line less six refresh slots, one byte a slot), one under the 205 in the Technical Overview (p.45) and the Software Manual (printed p.34). Two accurate emulators agreeing settle the figure as a manual error. Kabuto's notes dissent: the access list shows five refresh slots in 210 accesses, and the section 'The bus system' says slow DMA (to VRAM in 64 KB mode) loses 5 slots a line, which gives 205. That is a community source and does not outweigh the two emulators.

The other figures from the same manual table (32-cell blanked lines, VRAM fill, copy and active display) are not settled and stay in [DMA throughput per line](dma-bytes-per-line.md).

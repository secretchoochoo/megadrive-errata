---
id: "vdp-dma-bytes-per-line"
title: "DMA throughput per line"
area: "vdp"
evidence: "emulator"
agreement: "manual-wrong"
---

# DMA throughput per line

Per the manuals (Technical Overview p.45; Software Manual p.34), during active display a memory-to-VRAM DMA moves 16 bytes per line in 32-cell mode and 18 in 40-cell mode. During vertical blanking it moves 167 and 205 bytes per line respectively. VRAM fill moves 166 and 204 bytes per blanked line, and VRAM copy moves 83 and 102. For CRAM and VSRAM destinations the figure counts words, not bytes. A DMA from memory removes the 68000 from the bus while it runs.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.45; p.3. Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.34 (PDF 44, DMA transfer capacity table). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, DMA timing comment](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L641-L652). Lists access slots per line: memory to VRAM 16, 18 active and 166, 204 blanking; fill 15, 17 and 165, 203; copy 8, 9 and 83, 102. The blanking figures for memory to VRAM and fill are one lower than the manual's 167, 205 and 166, 204; the active-display figures for memory to VRAM and the figures for copy (83 and 102 blanked) agree.
- Emulator: [Genesis Plus GX, dma_timing table](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L188-L192). Uses 16, 18 (active display) and 166, 204 (blanked display) as the memory-to-VRAM rate.
- Emulator: [BlastEm, refresh slots](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L569-L580). With 40-cell width six slots of each line are refresh slots and get no external access; for 32-cell width five are listed, and the comment says those positions are guesses based on 40-cell mode.
- Emulator: [BlastEm, blanked-line slot loop](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L5596-L5617). On a blanked line every slot that is not a refresh slot is an external slot, and the slot counter runs from 0 to 182 and then from 229 to 255 in 40-cell mode (set at L5437-L5438), 210 slots a line, so 204 external slots remain.
- Emulator: [BlastEm, external slot VRAM write](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L1190-L1208). Outside 128 KB mode a VRAM word from the FIFO is written one byte per external slot, so a memory-to-VRAM DMA on a blanked 40-cell line moves 204 bytes.
- Community: [Kabuto, Mega Drive hardware notes, section 'Memory access pattern'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.kigsjmavlim1). The VDP makes 210 memory accesses per line in 40-cell mode and 171 in 32-cell mode. The access list for each mode marks the 68000 access slots and the refresh slots; with the display disabled every slot except refresh becomes an access slot.
- Community: [Kabuto, Mega Drive hardware notes, section 'Access timing'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.mflz1d10o2m2). Counts 18 external access slots per line in 40-cell mode, the manual's active-display figure for that mode.
- Community: [Kabuto, Mega Drive hardware notes, section 'DMA speed'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.sxlnwqfvhwo3). DMA writes to VRAM in 64 KB mode are the slow kind and writes to CRAM and VSRAM the fast kind. This supports only the manual's distinction between bytes for VRAM and words for CRAM and VSRAM; the section gives cost formulas in 68000 cycles and does not establish the per-line totals.

## Notes

With the display disabled the blanked-line rates apply to the whole frame.

For a memory-to-VRAM DMA on a blanked 40-cell line two emulators, Genesis Plus GX through its rate table and BlastEm through its slot model (210 slots a line less six refresh slots, one byte a slot), give 204 bytes, one under the 205 in the Technical Overview (p.45) and the Software Manual (printed p.34). Two accurate emulators agreeing settle the figure as a manual error. Kabuto's notes dissent: the access lists show five refresh slots in 210 accesses, and the section 'The bus system' says slow DMA (to VRAM in 64 KB mode) loses 5 slots a line, which gives 205. That is a community source and does not outweigh the two emulators. The same passage says fast DMA (to CRAM, VSRAM, or VRAM in 128 KB mode) loses 10 slots a line, which would give about 200 words against the manual's 205, so the document does not support the manual's figures as a whole. For 32-cell lines both emulators give 166 against the manual's 167, but BlastEm marks its 32-cell refresh positions as guesses, and Kabuto's 32-cell list (four refresh slots in 171 accesses) gives 167; that figure stays unconfirmed. For VRAM fill only Genesis Plus GX was read (165 and 203 against 166 and 204). The active-display and copy figures agree with the manual; Kabuto's lists also give 18 and 16 external slots per active line.

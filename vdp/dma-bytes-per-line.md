---
id: "vdp-dma-bytes-per-line"
title: "DMA throughput per line"
area: "vdp"
evidence: "manuals-agree"
agreement: "conflict"
---

# DMA throughput per line

Per the manuals (Technical Overview p.45; Software Manual p.34), during active display a memory-to-VRAM DMA moves 16 bytes per line in 32-cell mode and 18 in 40-cell mode. During vertical blanking it moves 167 and 205 bytes per line respectively. VRAM fill moves 166 and 204 bytes per blanked line, and VRAM copy moves 83 and 102. For CRAM and VSRAM destinations the figure counts words, not bytes. A DMA from memory removes the 68000 from the bus while it runs.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.45; p.3. Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.34 (PDF 44, DMA transfer capacity table). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, DMA timing comment](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L641-L652). Lists access slots per line: memory to VRAM 16, 18 active and 166, 204 blanking; fill 15, 17 and 165, 203; copy 8, 9 and 83, 102. For the 32-cell blanked line the figure is 166 against the manual's 167, and the fill figures are one lower than the manual's 166 and 204; the active-display figures for memory to VRAM and the copy figures (83 and 102 blanked) agree. The 40-cell memory-to-VRAM figure is in its own note.
- Emulator: [BlastEm, refresh slots](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L569-L580). For 32-cell width five refresh slots are listed, and the comment says those positions are guesses based on 40-cell mode, so the 32-cell figure is an estimate.
- Community: [Kabuto, Mega Drive hardware notes, section 'Memory access pattern'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.kigsjmavlim1). The VDP makes 171 memory accesses per line in 32-cell mode. The 32-cell access list marks four refresh slots, which would leave 167, the manual's figure.
- Community: [Kabuto, Mega Drive hardware notes, section 'Access timing'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.mflz1d10o2m2). Counts 18 external access slots per line in 40-cell mode, the manual's active-display figure for that mode.
- Community: [Kabuto, Mega Drive hardware notes, section 'DMA speed'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.sxlnwqfvhwo3). DMA writes to VRAM in 64 KB mode are the slow kind and writes to CRAM and VSRAM the fast kind. This supports only the manual's distinction between bytes for VRAM and words for CRAM and VSRAM; the section gives cost formulas in 68000 cycles and does not establish the per-line totals.

## Notes

With the display disabled the blanked-line rates apply to the whole frame.

The 40-cell memory-to-VRAM blanked figure (204 against the manual's 205) is settled by two emulators and has its own note, [Memory-to-VRAM DMA bytes on a blanked 40-cell line](dma-bytes-per-blanked-h40-line.md).

This note is graded `manuals-agree`, the level of the combined claim, because no source beyond the manuals supports all of its figures. Each figure has its own support. Genesis Plus GX's table gives 166 for a blanked 32-cell line; BlastEm's refresh positions for 32-cell width, which its source marks as estimates, would imply the same, but that is an inference and not a second reading; Kabuto's 32-cell access list (four refresh slots in 171 accesses) gives 167, the manual's figure. For VRAM fill only Genesis Plus GX was read (165 and 203 against 166 and 204), and no second emulator was read for fill or copy. The active-display and copy figures agree with the manual in Genesis Plus GX; Kabuto's lists give 18 and 16 external slots per active line, and its 'DMA speed' section does not establish per-line totals. Kabuto's section 'The bus system' says fast DMA (to CRAM, VSRAM, or VRAM in 128 KB mode) loses 10 slots a line, which would give about 200 words against the manual's 205, so that document does not support the manual's figures as a whole. A second emulator or a test ROM that counts lines during a long DMA would settle these figures (see TEST-ROMS.md).

---
id: "vdp-interrupt-ack-clears-asserted-interrupt"
title: "Interrupt acknowledge clears the interrupt the VDP asserts at that moment"
area: "vdp"
evidence: "emulator"
agreement: "consistent"
---

# Interrupt acknowledge clears the interrupt the VDP asserts at that moment

When the 68000 acknowledges a VDP interrupt, the VDP clears the pending flag of the interrupt it is asserting at the time of the acknowledge (the vertical interrupt if one is pending and enabled, otherwise the horizontal interrupt), not the one the 68000 started to take. With a horizontal interrupt on every line, the line 224 horizontal interrupt comes only about 14.7 microseconds before the vertical interrupt. If the 68000 is slow to take it (for example while a multiply instruction runs), the vertical interrupt becomes pending first, the acknowledge clears it, the horizontal interrupt handler runs, and the still-pending horizontal interrupt is then taken again in place of the lost vertical interrupt.

## Sources

- *Genesis Technical Bulletins* (dates as given per bulletin), Addendum 3, 'abstract from page 2' and the multiplication diagram, in the addenda that follow bulletin #5 (dated 1990-11-26) (PDF 15 to 16). Inventory: `GenesisTechnicalBulletins.pdf`.
- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), the bound-in complement pages marked VER 2.0 1991/07/09, complement p.15 (PDF 143). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, interrupt acknowledge](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L1499-L1539). The acknowledged level is ignored: a pending, enabled vertical interrupt is cleared first, otherwise the horizontal interrupt is cleared.
- Emulator: [BlastEm, interrupt acknowledge](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L6522-L6538). In mode 5 the acknowledge clears whichever interrupt is currently asserted, vertical before horizontal; the comment notes this can differ from the interrupt the 68000 began to process.

## Notes

The bulletin addendum and the complement pages are two translations of the same Sega text, so they count as one source. The main manual sections that describe registers 0, 1 and 10 do not mention the problem. The addendum's fixes are to clear the horizontal interrupt enable, or raise the 68000 interrupt mask, before the line 223 handler ends, and restore it before the vertical interrupt handler ends. The emulators show the acknowledge rule that produces the lost interrupt; the 14.7 microsecond figure is from the documents only.

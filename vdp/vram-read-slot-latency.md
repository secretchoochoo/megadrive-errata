---
id: "vdp-vram-read-slot-latency"
title: "VRAM data port read latency in access slots"
area: "vdp"
evidence: "emulator"
agreement: "conflict"
---

# VRAM data port read latency in access slots

The main manuals say VRAM reads always return a word and that the CPU shares access slots with the VDP, and they give maximum waits only for writes. They do not give a read latency counted in external access slots, the slot positions within a line, or the cost of a read in 68000 cycles. Bulletin #15 adds one read constraint without giving the latency itself: after the last VRAM read, software must wait more than 116 CPU clock cycles during active display or horizontal blanking, or more than 12 during vertical blanking, before it sets the next VRAM address, or the data may be read wrongly; consecutive reads with no new address set need no wait.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.18 to p.20 (PDF 28 to 30). Inventory: `GenesisSoftwareManual.pdf`.
- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.34. Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Technical Bulletins* (dates as given per bulletin), bulletin #15, dated 1993-04-05, and its attached Sega Enterprises note dated 2/9/1993 (PDF 36 to 37). Inventory: `GenesisTechnicalBulletins.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, mode 5 data port read](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L2516-L2540). A VRAM read returns the word from VRAM at once; no access slot, latency or 68000 wait is modelled.
- Emulator: [BlastEm, read command latency](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L5968-L5973). Setting a read address starts a latency of three access slots (16 master clocks a slot in 40-cell mode, 20 in 32-cell mode) before the VDP may fetch the data.
- Emulator: [BlastEm, read-ahead fetch](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L1282-L1297). After the latency the VDP fetches the VRAM word into its read buffer in two external slots, one byte each, and then advances the address.
- Emulator: [BlastEm, data port read](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L6186-L6231). The 68000 is held until the buffer is filled, then the next fetch waits two or three slots more; the comment asks for logic analyser captures to characterise this latency better.
- Community: [Kabuto, Mega Drive hardware notes, section 'The VDP ports'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit). After a read command the VDP fetches the next word into a buffer, during active scan only at the next access slot, and increments the address only after that fetch. A control port write made straight after a VRAM data read can therefore collide with the pending increment and corrupt the new address or register write. No slot count or cycle figure is given.

## Notes

Slot-level behaviour has to come from measurement or from a reference implementation. The bulletin's wait figures are stated in CPU clock cycles with no slot model behind them and no emulator source has been checked against them, so the main question stays open.

The two emulators read disagree. Genesis Plus GX treats a data port read as immediate. BlastEm makes the VDP fetch each word through external access slots after a fixed latency and holds the 68000 until the word arrives, so on an active line, where external slots are sparse, one read can cost the 68000 several times a plain bus cycle; BlastEm's own comment marks the latency model as needing measurement. Neither is checked against the bulletin's 116 and 12 cycle figures, and no test ROM with a published result times VRAM reads.

Kabuto's description gives a mechanism for the bulletin's wait (a read prefetch that completes at the next free access slot, with the address incremented only after it) that matches BlastEm's read-ahead model in outline, but it gives no latency figure, so it does not settle the emulator disagreement.

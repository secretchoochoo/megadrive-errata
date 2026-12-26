---
id: "vdp-status-register-high-bits"
title: "VDP status bits 15 to 10 are not driven"
area: "vdp"
evidence: "community"
agreement: "consistent"
---

# VDP status bits 15 to 10 are not driven

Both main manuals mark bits 15 to 10 of the status word read from $C00004 as unused and give no value for them. The VDP does not drive these bits: a read returns whatever is left on the data bus, usually the upper bits of the next instruction word that the 68000 has prefetched, so software should mask them off.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.11 (PDF 21), status register diagram ('NO USE'). Inventory: `GenesisSoftwareManual.pdf`.
- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.19, status register diagram. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Community: [Kabuto, Mega Drive hardware notes, section 'The VDP ports', further notes](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit). The upper 6 bits of the status register come from data left on the bus, typically the upper bits of the next opcode and sometimes all 1 bits.

## Notes

The two manuals' diagrams carry the same layout and are probably one source; the note rests on the community evidence. The other status bits are covered by the status register bit layout note, whose Notes record that Genesis Plus GX and BlastEm also treat bits 15 to 10 as open bus; those emulator lines have not been cited here.

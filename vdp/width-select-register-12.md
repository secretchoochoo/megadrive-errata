---
id: "vdp-width-select-register-12"
title: "Register 12 selects 32-cell or 40-cell width"
area: "vdp"
evidence: "community"
agreement: "consistent"
---

# Register 12 selects 32-cell or 40-cell width

Register 12 bit 7 and bit 0 both select the horizontal width and must be set to the same value: 0 gives 32 cells (256 pixels) and 1 gives 40 cells (320 pixels). With the other bits clear the register values are therefore $00 for 32-cell mode and $81 for 40-cell mode. Bits 2 and 1 select interlace mode, and bit 3 is the shadow/highlight enable.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.15 (PDF 25). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Community: [Plutiedev, VDP register reference, mode set register 4](https://www.plutiedev.com/vdp-registers#8Cxx). Bits 7 and 0 both select the horizontal resolution (00 for 32 tiles, 11 for 40), bits 2-1 the interlace mode, bit 3 shadow and highlight.
- Community: [Plutiedev, changing the screen resolution](https://www.plutiedev.com/screen-resolution#setting). Bits 7 and 0 of register 12 determine the horizontal resolution and both must be set the same.
- Community: [Kabuto, Mega Drive hardware notes, section 'Timing tricks with the H40 mode flags'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.qpa605l3g7d3). Lists the four settings of bits 7 and 0: $81 and $00 give normal 40-cell and 32-cell line timing, while $01 and $80 give shortened, nonstandard lines (about 2 and 20 per cent short), the second out of tolerance for television sets.

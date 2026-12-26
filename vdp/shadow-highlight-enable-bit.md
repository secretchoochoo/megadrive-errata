---
id: "vdp-shadow-highlight-enable-bit"
title: "Register 12 bit 3 enables shadow and highlight"
area: "vdp"
evidence: "community"
agreement: "consistent"
---

# Register 12 bit 3 enables shadow and highlight

Setting register 12 bit 3 turns on the shadow and highlight operation of the video output; with it clear the output uses normal intensity only. A register 12 value with bit 3 clear, such as $00 or $81, therefore never uses shadow or highlight.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.15 (PDF 25); printed p.68 (PDF 80). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Community: [Plutiedev, VDP register reference, mode set register 4](https://www.plutiedev.com/vdp-registers#8Cxx). Register 12 bit 3 enables shadow and highlight.
- Community: [Plutiedev, Shadow and highlight, enabling](https://www.plutiedev.com/shadow-highlight#setup). Shadow and highlight is enabled through the register that sets the screen resolution.

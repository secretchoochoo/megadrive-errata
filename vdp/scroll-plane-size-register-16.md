---
id: "vdp-scroll-plane-size-register-16"
title: "Register 16 selects scroll plane dimensions"
area: "vdp"
evidence: "community"
agreement: "consistent"
---

# Register 16 selects scroll plane dimensions

Register 16 bits 1 to 0 set the plane width and bits 5 to 4 set the plane height: value 0 is 32 cells, 1 is 64 cells, 3 is 128 cells and 2 is prohibited. A register 16 value of $00 therefore gives planes of 32 by 32 cells.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.16 (PDF 26). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Community: [Plutiedev, VDP register reference, tilemap size](https://www.plutiedev.com/vdp-registers#90xx). Register 16 bits 1-0 set the width and bits 5-4 the height with 00 for 32, 01 for 64 and 11 for 128 tiles; other combinations do not work as expected.

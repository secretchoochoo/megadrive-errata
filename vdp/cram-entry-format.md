---
id: "vdp-cram-entry-format"
title: "Color RAM entry format"
area: "vdp"
evidence: "community"
agreement: "consistent"
---

# Color RAM entry format

Color RAM holds 64 entries of one word each (128 bytes, addresses 0 to $7E), arranged as four palettes of 16 colors. Each entry holds three bits each of blue, green and red, in bits 11 to 9, 7 to 5 and 3 to 1 respectively, which gives 512 possible colors. Color 0 of every palette is transparent for the scroll planes, the window and sprites, whatever value it holds. Color RAM is written by word or long only (see the access width note).

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.67 (PDF 79); printed p.22 (PDF 32). Inventory: `GenesisSoftwareManual.pdf`.
- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.3. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Community: [Plutiedev, palettes and colour format](https://www.plutiedev.com/tiles-and-palettes#palettes). Colours are two bytes in BGR order with one hex digit per component, only even digit values used (three significant bits each), and the first colour of a palette is transparent.

## Notes

The manual does not define how the 3-bit values map to display intensity, so any conversion ladder to 8-bit is a convention.

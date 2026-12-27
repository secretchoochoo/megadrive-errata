---
id: "32x-vdp-fill-address-increment"
title: "32X VDP fill increments only address bits A8 to A1"
area: "32x"
evidence: "manual"
agreement: "open"
---

# 32X VDP fill increments only address bits A8 to A1

During a 32X VDP fill, address bits A16 to A9 of the auto fill start address ($A15186, $20004106) stay fixed and only A8 to A1 are incremented. The length register takes the word count minus one, 0 to 255.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.36 (PDF 38). Inventory: `32XUSHardwareManual.pdf`.

## Notes

With only A8 to A1 counting, a fill that crosses a 256-word boundary would wrap within its block rather than carry into A9; the manual does not say this in words, and it is an inference from the bit description. Nothing beyond the manual was found, so agreement is `open`.

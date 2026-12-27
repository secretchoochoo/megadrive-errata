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

Because A16 to A9 are held, a fill longer than the words left before the end of its 256-word block would wrap to the start of the same block. The page does not describe that case in words. Nothing beyond the manual was found, so agreement is `open`.

---
id: "cpu-sh2-sleep-mode-dma-address-error-wake"
title: "A DMA address error ends SH7604 sleep mode"
area: "sh2"
evidence: "manual"
agreement: "open"
---

# A DMA address error ends SH7604 sleep mode

While the SH7604 is in sleep mode (SLEEP executed with the SBY bit of SBYCR at 0), a DMA address error from the on-chip DMA controller ends sleep mode, and DMA address error exception handling then runs.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.389, section 14.3.2 (PDF 405). Inventory: `SH7604_Hardware_Manual.pdf`.

## Notes

No emulator checked (ares and MAME, at the commits cited in the interrupt note) models this wake, so agreement is `open`. The interrupt case is in [SH7604 sleep mode ends on an accepted interrupt](sleep-mode-wake.md).

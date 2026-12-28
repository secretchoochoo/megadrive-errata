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

ares raises a DMA address error only when built with its address error option (`Accuracy::AddressErrors`, in `ares/component/processor/sh2/sh7604/dma.cpp` L30, L39, L48 at 620acad); its handler then runs, and returns to the SLEEP instruction rather than past it (`sh2/exceptions.cpp` L50-L56 and `sh2/instructions.cpp` L689-L696 at the same commit), so ares does not model the wake as the manual describes. MAME (at the commit cited in the interrupt note) showed no DMA address error handling in its SH7604 or SH-2 sources when read. Agreement is `open`. The interrupt case is in [SH7604 sleep mode ends on an accepted interrupt](sleep-mode-wake.md).

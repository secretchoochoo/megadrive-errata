---
id: "cpu-sh2-sleep-mode-dmac-keeps-bus"
title: "An active SH7604 DMA transfer keeps using the bus in sleep mode"
area: "sh2"
evidence: "manual"
agreement: "open"
---

# An active SH7604 DMA transfer keeps using the bus in sleep mode

In SH7604 sleep mode only the CPU stops; the on-chip peripheral modules keep running. A DMA transfer that is running when SLEEP is executed therefore continues, and the external address bus, data bus and bus control signals keep changing with the DMA cycles while the CPU sleeps.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.389, section 14.3.1 (PDF 405); printed p.564, Table A.1, note under the table (PDF 580). Inventory: `SH7604_Hardware_Manual.pdf`.

## Notes

The pin-state table shows the bus pins idle in sleep mode, and its note makes the exception for a running DMA transfer (and for refresh). No emulator source was checked for this case, so agreement is `open`. What ends sleep mode is in [SH7604 sleep mode ends on an accepted interrupt](sleep-mode-wake.md) and [A DMA address error ends SH7604 sleep mode](sleep-mode-dma-address-error-wake.md).

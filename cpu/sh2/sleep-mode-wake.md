---
id: "cpu-sh2-sleep-mode-wake"
title: "SH7604 sleep mode ends on an interrupt, a DMA address error or a reset"
area: "sh2"
evidence: "manual"
agreement: "open"
---

# SH7604 sleep mode ends on an interrupt, a DMA address error or a reset

With the SBY bit of the standby control register (SBYCR) at 0, the SLEEP instruction puts the SH7604 into sleep mode: the CPU stops but keeps its register contents, and the on-chip peripheral modules keep running. Sleep mode ends on an interrupt that the CPU can accept (it then runs interrupt exception handling), on a DMA address error (DMA address error exception handling follows), or on a power-on or manual reset. An interrupt whose level is not above the mask level in SR, or an on-chip peripheral interrupt disabled at its module, does not end sleep mode.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.389, sections 14.3.1 and 14.3.2 (PDF 405). Inventory: `SH7604_Hardware_Manual.pdf`.

## Notes

Sleep mode stops only the CPU, so it is not a halt of the whole chip; with SBY at 1 the same instruction enters standby mode instead, which section 14.4 (same page) describes separately. Nothing beyond the manual was found, so agreement is `open`.

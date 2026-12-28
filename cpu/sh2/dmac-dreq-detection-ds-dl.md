---
id: "cpu-sh2-dmac-dreq-detection-ds-dl"
title: "SH7604 DMAC CHCR DS and DL select how DREQ is detected"
area: "sh2"
evidence: "manual"
agreement: "conflict"
---

# SH7604 DMAC CHCR DS and DL select how DREQ is detected

Two bits of each SH7604 DMAC channel control register set how the external DREQ input is sensed. DS (bit 6) selects level detection (0, the reset value) or edge detection (1). DL (bit 5) selects the polarity: with DS = 0, DL = 0 is active-low and DL = 1 active-high; with DS = 1, the register description and Table 9.5 give DL = 0 as the falling edge and DL = 1 as the rising edge.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.239-240, section 9.2.4, bits 6-5 (PDF 255-256); printed p.248, section 9.3.2 and Table 9.5 (PDF 264). Inventory: `SH7604_Hardware_Manual.pdf`.

## Notes

The manual is not consistent on the edge case. The sentence just before Table 9.5 (printed p.248) gives the opposite mapping for edge detection, DL = 0 rising and DL = 1 falling, while the bit description on printed p.240 and Table 9.5 itself both give DL = 0 falling and DL = 1 rising. The level-detection mapping is the same in all three places. No emulator source or hardware test was checked, so agreement is `conflict` until one settles the edge polarity. The DRCR description (printed p.242) asks for DS = 1 and DL = 0 when an SCI request drives the channel.

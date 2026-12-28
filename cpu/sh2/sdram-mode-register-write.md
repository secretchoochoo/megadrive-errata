---
id: "cpu-sh2-sdram-mode-register-write"
title: "SH7604 synchronous DRAM mode is set by a word write to H'FFFF8000 plus the mode value"
area: "sh2"
evidence: "manual"
agreement: "open"
---

# SH7604 synchronous DRAM mode is set by a word write to H'FFFF8000 plus the mode value

Before synchronous DRAM on the SH7604 bus is used, its mode register must be set, after the bus state controller registers have been set up. The CPU sets it with a word write to address H'FFFF8000 + X, where X is the mode value: the bus state controller places X on the address lines during the mode register write command, and the data written is ignored. The manual does not say what an access to synchronous DRAM returns or does before the mode has been set.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.177, section 7.5.8 (PDF 193). Inventory: `SH7604_Hardware_Manual.pdf`.
- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.82, Figure 5.2 (PDF 80). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Section 7.5.8 lists example write addresses for 16-bit and 32-bit wide synchronous DRAM at CAS latency 1 to 3, and adds a power-on idle time and dummy auto-refresh cycles before use. Table 4.6, note 1 (printed p.71, PDF 87) says the mode register write cycle raises no address error. The 32X boot ROM flow chart places "SDRAM Mode" right after bus state controller initialisation and before any SDRAM use; it shows only the order, not the write itself, so the grade stays `manual`. No emulator source was checked; agreement is `open`.

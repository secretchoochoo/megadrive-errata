---
id: "32x-pwm-fifo-status-bits"
title: "PWM FIFO full and empty bits"
area: "32x"
evidence: "manual"
agreement: "open"
---

# PWM FIFO full and empty bits

In the left, right and mono pulse width registers ($A15134, $A15136 and $A15138 on the 68000 side), bit 15 reads as FIFO full and bit 14 reads as FIFO empty. Both are read-only; the pulse width itself is written in bits 11 to 0, which read back as undefined data.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.25 (PDF 27). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Nothing beyond the manual was found, so agreement is `open`.

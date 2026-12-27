---
id: "32x-pwm-rtp-dreq1-enable"
title: "PWM control bit 7 (RTP) enables DREQ1"
area: "32x"
evidence: "manual"
agreement: "open"
---

# PWM control bit 7 (RTP) enables DREQ1

Bit 7 of the PWM control register, RTP, enables the DREQ1 request that the PWM block raises to the SH-2's on-chip DMA controller. It is 0 (off) after reset. The manual marks the bit as applying to the SH-2 side only, and the 68000 view of the register at $A15130 shows it as read-only.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.24 (PDF 26). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Nothing beyond the manual was found, so agreement is `open`.

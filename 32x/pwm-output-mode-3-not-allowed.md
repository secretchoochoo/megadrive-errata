---
id: "32x-pwm-output-mode-3-not-allowed"
title: "PWM channel output setting 3 is not allowed"
area: "32x"
evidence: "manual"
agreement: "open"
---

# PWM channel output setting 3 is not allowed

Each PWM channel's two output-select bits in the PWM control register (RMD0 and RMD1 for the right channel, LMD0 and LMD1 for the left) choose off, left or right output. The value with both bits set is marked 'setting not allowed'. The manual gives no result for that setting: it does not say the write is ignored, and it does not describe a hang or a fault.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.24 (PDF 26). Inventory: `32XUSHardwareManual.pdf`.

## Notes

A short line on the same page says 'both cannot be set to Lch or Rch'; its exact meaning is not spelled out. Agreement is `open`: no emulator source, test ROM or measurement for the disallowed setting was found.

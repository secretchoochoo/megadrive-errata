---
id: "32x-vint-pending-while-masked"
title: "V interrupt pending while masked"
area: "32x"
evidence: "manual"
agreement: "open"
---

# V interrupt pending while masked

The manual groups the 32X V interrupt with VRES, H and PWM: once raised, a V interrupt that is masked in the SH-2 interrupt mask register ($20004000) before the CPU takes it keeps being asserted until it is cleared, so it is taken once the mask allows it.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.29 (PDF 31). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Nothing beyond the manual was found, so agreement is `open`.

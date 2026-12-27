---
id: "32x-cmd-interrupt-negated-while-masked"
title: "CMD interrupt is negated while masked"
area: "32x"
evidence: "manual"
agreement: "open"
---

# CMD interrupt is negated while masked

Unlike VRES, V, H and PWM, a pending CMD interrupt that is masked in the SH-2 interrupt mask register before it is taken is negated while the mask is in place. The request is still remembered until it is cleared, so unmasking CMD asserts the interrupt again.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.29 (PDF 31). Inventory: `32XUSHardwareManual.pdf`.

## Notes

The other 32X interrupts are in [VRES, V, H and PWM interrupts stay pending while masked](interrupts-stay-pending-while-masked.md). Nothing beyond the manual was found, so agreement is `open`.

---
id: "32x-interrupts-stay-pending-while-masked"
title: "VRES, H and PWM interrupts stay pending while masked"
area: "32x"
evidence: "manual"
agreement: "open"
---

# VRES, H and PWM interrupts stay pending while masked

When one of the 32X interrupts VRES, H or PWM has been raised and is then masked in the SH-2 interrupt mask register ($20004000) before the CPU takes it, the request is not lost. It keeps being asserted until it is cleared, so it is taken once the mask allows it.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.29 (PDF 31). Inventory: `32XUSHardwareManual.pdf`.

## Notes

The manual lists V with these three; V has its own note, [V interrupt pending while masked](vint-pending-while-masked.md). The CMD interrupt behaves differently; see [CMD interrupt is negated while masked](cmd-interrupt-negated-while-masked.md). Nothing beyond the manual was found, so agreement is `open`.

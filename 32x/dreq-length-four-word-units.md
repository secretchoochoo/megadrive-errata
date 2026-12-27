---
id: "32x-dreq-length-four-word-units"
title: "DREQ length is set in four-word units"
area: "32x"
evidence: "manual"
agreement: "open"
---

# DREQ length is set in four-word units

The DREQ length register at $A15110 holds a count of words, but the value is set in units of four words. Its two low bits are fixed at 0, and a write to them is ignored.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.22 (PDF 24). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Nothing beyond the manual was found, so agreement is `open`. The behaviour of a length of 0 is in [A DREQ length of 0 means 65536 transfers](dreq-length-zero-is-65536.md).

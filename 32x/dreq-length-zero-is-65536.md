---
id: "32x-dreq-length-zero-is-65536"
title: "A DREQ length of 0 means 65536 transfers"
area: "32x"
evidence: "manual"
agreement: "open"
---

# A DREQ length of 0 means 65536 transfers

The 68000-to-SH-2 DREQ length register at $A15110 counts down once per transfer and the DREQ operation ends when it reaches 0. A length written as 0 does not mean an empty transfer: the manual says the transfer then runs 65536 times. A read returns the current count.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.22 (PDF 24). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Nothing beyond the manual was found, so agreement is `open`. The length is also counted in four-word units; see [DREQ length low bits](dreq-length-four-word-units.md).

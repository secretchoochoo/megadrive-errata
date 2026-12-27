---
id: "32x-dreq-length-four-word-units"
title: "DREQ length is a word count in multiples of four"
area: "32x"
evidence: "manual"
agreement: "open"
---

# DREQ length is a word count in multiples of four

The DREQ length register at $A15110 holds the number of words to send to the SH-2 side, so a value of 4 means four words. The value must be a multiple of four: its two low bits are fixed at 0, and a write to them is ignored.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.22 (PDF 24). Inventory: `32XUSHardwareManual.pdf`.

## Notes

The page also describes the value as set in four-word units; with the unit given as the word and the low two bits fixed at 0, this note reads both phrases as one encoding, though the page gives no worked example. Nothing beyond the manual was found, so agreement is `open`. The behaviour of a length of 0 is in [A DREQ length of 0 means 65536 transfers](dreq-length-zero-is-65536.md).

---
id: "32x-dreq-length-zero-is-65536"
title: "A DREQ length of 0 means 65536 transfers"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# A DREQ length of 0 means 65536 transfers

The 68000-to-SH-2 DREQ length register at $A15110 counts down once per transfer and the DREQ operation ends when it reaches 0. A length written as 0 does not mean an empty transfer: the manual says the transfer then runs 65536 times. A read returns the current count.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.22 (PDF 24). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, DREQ FIFO write and count](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-external.cpp#L252-L262). The 16-bit count is decremented before the end test, so a start value of 0 wraps and the transfer continues.
- Emulator: [jgenesis, DREQ count decrement](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/registers.rs#L493-L501). The count is decremented with wrap-around and the transfer ends only when it reaches 0, so 0 runs 65536 words.
- Emulator: [PicoDrive, DREQ FIFO write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L410-L418). A 16-bit count is decremented per word and the transfer flag clears only at 0, so 0 runs 65536 words.
- Emulator (dissenting): [MAME, DREQ FIFO write with a zero count](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L517-L523). A FIFO write while the count is 0 ends the transfer and drops the word.

## Notes

The register's unit is the word, and the value must be a multiple of four; see [DREQ length is a word count in multiples of four](dreq-length-four-word-units.md). Read with that unit, 0 means 65536 words, but the page states the case as 65536 transfers and does not say in words that one transfer moves one word.

ares, jgenesis and PicoDrive run 65536 words from a start value of 0; in all three this follows from a 16-bit counter that wraps, not from a separate rule. MAME dissents: it treats a zero count as an ended transfer and drops the word. Agreement is `consistent`, with the MAME behaviour recorded as a dissent.

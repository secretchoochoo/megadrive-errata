---
id: "32x-dreq-length-four-word-units"
title: "DREQ length is a word count in multiples of four"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# DREQ length is a word count in multiples of four

The DREQ length register at $A15110 holds the number of words to send to the SH-2 side, so a value of 4 means four words. The value must be a multiple of four: its two low bits are fixed at 0, and a write to them is ignored.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.22 (PDF 24). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, DREQ length write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-external.cpp#L245-L249). The two low bits of a written length are forced to 0.
- Emulator: [jgenesis, DREQ length write](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/registers.rs#L486-L491). The two low bits of a written length are cleared.
- Emulator: [MAME, DREQ length write](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L482-L494). The written length is masked to a multiple of four.
- Emulator: [PicoDrive, DREQ length word write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L635-L637). A word write to the length register clears the two low bits.

## Notes

The page also describes the value as set in four-word units; with the unit given as the word and the low two bits fixed at 0, this note reads both phrases as one encoding, though the page gives no worked example. All four emulators clear the low two bits of a written length and count one word per transfer, so agreement is `consistent`. The behaviour of a length of 0 is in [A DREQ length of 0 means 65536 transfers](dreq-length-zero-is-65536.md).

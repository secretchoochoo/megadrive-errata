---
id: "32x-dreq-fifo-write-when-full-undefined"
title: "A DREQ FIFO write while the FIFO is full has no stated result"
area: "32x"
evidence: "emulator"
agreement: "conflict"
---

# A DREQ FIFO write while the FIFO is full has no stated result

The 68000-side DREQ control register at $A15106 reports the FIFO full flag in bit 7, defined as 'cannot write' when set. The manual does not say what happens to a word the 68000 writes to the FIFO register ($A15112) while the flag is set: it does not say the word is dropped, that it replaces queued data, or that the 68000 is held until there is room.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.21 (PDF 23, full flag); printed p.22 (PDF 24, FIFO register). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [PicoDrive, DREQ FIFO write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L410-L426). A word written while the FIFO is full is dropped and an overflow message is logged.
- Emulator: [ares, DREQ FIFO write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-external.cpp#L254-L261). A word written while the FIFO is full is not queued and is logged as a missed write.
- Emulator: [MAME, DREQ FIFO write](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L503-L508). A write while the current FIFO block is full defers the 68000 access, so the 68000 waits.
- Emulator: [jgenesis, DREQ FIFO push](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/registers.rs#L110-L122). The push has no full check, so a word written while full overwrites a block that has not been read.

## Notes

The implementations split three ways: PicoDrive and ares drop the word, MAME holds the 68000 until there is room, and jgenesis overwrites unread data. The manual takes no side, and no test ROM or measurement was found, so agreement is `conflict`. Software that polls the full flag before each write never meets the case. The flag position is in [DREQ FIFO full flag on the 68000 side](dreq-full-flag-68000-side.md).

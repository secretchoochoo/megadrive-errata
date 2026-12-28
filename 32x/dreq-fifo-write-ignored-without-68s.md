---
id: "32x-dreq-fifo-write-ignored-without-68s"
title: "A DREQ FIFO write while 68S is 0 is not queued"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# A DREQ FIFO write while 68S is 0 is not queued

The 68000 writes DREQ data to the FIFO register at $A15112 during a CPU-write DREQ operation, which runs while 68S (bit 2 of $A15106) is 1. With 68S at 0 the manual lists the mode as no operation. It does not say in words what a FIFO write does then; read with that mode table, the word is not queued and the length does not change.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.21 (PDF 23, 68S modes); printed p.22 (PDF 24, FIFO register). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [PicoDrive, DREQ FIFO write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L406-L409). A FIFO write with 68S clear returns at once; a comment says this was tested.
- Emulator: [ares, DREQ FIFO write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-external.cpp#L254-L261). The word is queued only while the DREQ operation is active; otherwise the write is logged as missed.
- Emulator: [MAME, DREQ FIFO write](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L511-L515). A FIFO write with 68S clear is logged and dropped.
- Emulator: [jgenesis, DREQ FIFO write](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/registers.rs#L505-L512). The word is pushed only while the DREQ operation is active.

## Notes

All four emulators drop the word and leave the length alone; PicoDrive's comment says the case was tested, though no published test is linked. Agreement is `consistent`. The fact rests on the manual's 'no operation' entry, not on a sentence about the FIFO register.

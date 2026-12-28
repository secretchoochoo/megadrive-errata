---
id: "32x-dreq-68s-clears-at-transfer-end"
title: "DREQ 68S bit clears itself when the transfer ends"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# DREQ 68S bit clears itself when the transfer ends

Bit 2 (68S) of the 68000-side DREQ control register at $A15106 starts the CPU-write DREQ operation when set; writing 0 ends the operation early. The manual also says the bit returns to 0 by itself once the transfer is complete.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.21 (PDF 23). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [PicoDrive, DREQ FIFO write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L414-L418). Each FIFO word decrements the length and 68S is cleared when it reaches 0; a comment says this was tested.
- Emulator: [ares, DREQ FIFO write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-external.cpp#L254-L256). The flag read back as 68S is cleared when the decremented length reaches 0.
- Emulator: [jgenesis, SH-2 DREQ FIFO read](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/registers.rs#L493-L498). The length is decremented on each SH-2 FIFO read and the flag read back as 68S is cleared at 0.
- Emulator (dissenting): [MAME, DREQ FIFO write with a zero count](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L517-L523). 68S is cleared only by a further FIFO write after the length has reached 0, not when the last word is taken.

## Notes

PicoDrive, ares and jgenesis clear 68S as the length reaches 0 (ares and PicoDrive count 68000 writes, jgenesis counts SH-2 reads). MAME clears it late, on the next FIFO write after the count is spent, so a program that polls 68S right after its last word sees it still set. Agreement is `consistent`, with MAME as a dissent. The length register is described in [A DREQ length of 0 means 65536 transfers](dreq-length-zero-is-65536.md).

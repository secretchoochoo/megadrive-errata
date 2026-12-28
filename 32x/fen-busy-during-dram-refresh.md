---
id: "32x-fen-busy-during-dram-refresh"
title: "FEN reads 1 during frame buffer DRAM refresh"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# FEN reads 1 during frame buffer DRAM refresh

FEN (bit 1 of the frame buffer control register, $A1518A on the 68000 side and $2000410A on the SH-2 side) reads 1 not only during an auto fill but also while the VDP refreshes the frame buffer DRAM. The VDP register latch timing figure shows FEN pulsing to 1 within each line, each pulse 40 SH-2 clocks wide. The text adds that the DRAM can still be accessed while FEN is 1 for a refresh.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.54 (PDF 56, figure 3.17 and the text below it); printed p.35 (PDF 37, FEN). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [jgenesis, DRAM refresh window](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/vdp.rs#L42-L44). A refresh window of about 40 SH-2 cycles starts at the start of HBlank on every line.
- Emulator: [jgenesis, frame buffer control read](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/vdp.rs#L704-L707). FEN reads 1 during an auto fill or during the refresh window.
- Emulator: [PicoDrive, frame buffer control read](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L692-L702). FEN is set on some reads to imitate pulses; a comment says pulses were seen on hardware across part of the line, even in VBlank.
- Emulator: [ares, frame buffer control read](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-external.cpp#L150-L159). FEN reads 1 while the Mega Drive VDP is in a refresh slot, as well as during a fill or a pending swap.

## Notes

ares, jgenesis and PicoDrive all make FEN read 1 outside an auto fill, which agrees with the page, so agreement is `consistent`. ares ORs the Mega Drive VDP's refresh-slot flag into FEN, so FEN pulses several times per line, which is closest to the figure; jgenesis has one refresh window per line at the start of HBlank, and PicoDrive sets FEN on a fixed fraction of reads. The figure draws several pulses per line, but the text gives neither their number nor their positions, so a program that waits for FEN to read 0 after a fill may also see short refresh pulses. ares does not drop frame buffer accesses during these pulses; its comment about a 40-cycle wait at the start of HBlank refers to that access path.

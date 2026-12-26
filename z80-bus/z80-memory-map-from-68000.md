---
id: "z80-bus-z80-memory-map-from-68000"
title: "Z80 area as seen from the 68000"
area: "z80-bus"
evidence: "test-rom"
agreement: "consistent"
---

# Z80 area as seen from the 68000

Seen from the 68000, Z80 sound RAM starts at $A00000 (8 KB, up to $A01FFF), the YM2612 registers are at $A04000 to $A04003, the bank register is at $A06000, and the range from $A08000 to $A0FFFF is marked as access-prohibited. Sound RAM must be accessed by byte, and the FM chip should be accessed by byte from the 68000 because of timing. The 68000 needs the Z80 bus granted to access Z80 RAM or the FM chip.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.77; p.8. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Community: [Plutiedev, using the Z80, constants](https://www.plutiedev.com/using-the-z80#stuff-we-need). Z80 RAM starts at $A00000 and is 8 KB; the bus request and reset registers are at $A11100 and $A11200.
- Community: [Plutiedev, using the Z80, loading a program](https://www.plutiedev.com/using-the-z80#loading-z80). Z80 RAM must be written with byte accesses; word accesses do not work.
- Community: [Plutiedev, using the Z80, accessing the YM2612](https://www.plutiedev.com/using-the-z80#z80-and-ym2612). The YM2612 is on the Z80 bus, so the 68000 must request the bus to reach it. This page does not give the bank register or prohibited ranges.
- Test ROM: [testpico (notaz), z80 ram long mirror](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L992-L1010). Writes bytes at $A01100 to $A01103, then a long word at $A03100, and expects $A01100 and $A01102 to hold the high byte of each word while the odd bytes keep their values. Z80 RAM therefore repeats every 8 KB in the 68000's view, and a word write stores only its high byte, at the even address.
- Test ROM: [testpico (notaz), z80 ram noreq write](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1012-L1029). A byte written to Z80 RAM while the bus is released is lost.
- Test ROM: [testpico (notaz), YM2612 status read from the 68000](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1410-L1424). The 68000 writes register 27H data at $A04001 and reads the timer flags in the status byte at $A04000.
- Test ROM result: [jgenesis issue 482, hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483). testpico 30a5783 run on a Model 2 VA2 console: all Mega Drive tests passed except time z80 vdp and time z80 bank rom. Covers: z80 ram long mirror; z80 ram noreq write; YM2612 status read from the 68000.

## Notes

The overview marks $A02000 to $A03FFF and $A04004 to $A05FFF as reserved or prohibited.

testpico at commit 30a5783 passed these three tests on a Model 2 VA2 console ([hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483)). The test ROM shows the reserved range from $A02000 mirroring Z80 RAM; it does not check the bank register address or the prohibited range from $A08000.

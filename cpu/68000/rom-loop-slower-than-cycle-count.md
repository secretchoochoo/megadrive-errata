---
id: "cpu-68000-rom-loop-slower-than-cycle-count"
title: "68000 code from ROM runs about 1.5% slower than its cycle counts"
area: "68000"
evidence: "test-rom"
agreement: "consistent"
---

# 68000 code from ROM runs about 1.5% slower than its cycle counts

On a Mega Drive, a 68000 loop running from cartridge ROM takes about 1.5% longer than its instruction cycle counts at the documented CPU clock predict. In testpico's timing test, a DBRA loop of 10,736 iterations at 10 clock periods each (about 107,360 clocks, sized by the test as 220 lines of 488 clocks) is started at the beginning of line 0, and the V counter must read 223 when it ends: about three lines, or 1.5%, later than the cycle count alone gives. The test passes on hardware. The Technical Overview gives the 68000 clock as 7.67 MHz (NTSC) and says the console generates DRAM refresh, but gives no figure for clock periods lost by the 68000.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.72 (version register, CPU clock 7.67 MHz NTSC and 7.60 MHz PAL); p.76 (memory mode register, internal DRAM refresh). Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Test ROM: [testpico (notaz), time loop](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1099-L1112). Waits for line 0, runs the loop helper with a count of 488 times 220 divided by 10, reads the V counter and expects exactly 223.
- Test ROM: [testpico (notaz), burn10](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/asmtools.S#L14-L20). The helper is a single DBRA loop on a data register, annotated as 10 clock periods per taken branch; it is linked into the ROM's code section.
- Test ROM result: [jgenesis issue 482, hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483). testpico 30a5783 run on a Model 2 VA2 console: all Mega Drive tests passed except time z80 vdp and time z80 bank rom. Covers: time loop; burn10.
- Emulator: [Genesis Plus GX, 68000 bus refresh constants](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.c#L10-L17). A refresh period of 126 68000 clocks and a delay of 2 clocks; the comment says the model is simplified, uses the ROM-access delay, and was adjusted to timing-sensitive games and a benchmark test ROM.
- Emulator: [Genesis Plus GX, refresh delay applied](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.c#L311-L316). Before an instruction executes, 2 clocks are added once per refresh period.
- Emulator: [BlastEm, refresh delay](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L517-L545). 2 clocks of delay are added for every 128 68000 clocks that elapse.

## Notes

testpico at commit 30a5783 passed this test on a Model 2 VA2 console ([hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483)); the run was on an NTSC console. The graded fact is the observable: the loop ends on line 223. The cause is not graded. Both emulators read attribute the loss to memory refresh stealing about 2 clocks in every 126 to 128 (1.6%), which matches the measured slowdown, but that mechanism is their model, tuned in Genesis Plus GX's case to software and a benchmark ROM, not a measurement. Genesis Plus GX's comment also says refresh costs differ between ROM and RAM accesses, so code running from work RAM may not lose the same share; this test covers ROM only.

The 10-clock figure for a taken DBRA is the test ROM's annotation; the Motorola timing tables were not re-read for this note. A ROM that runs the same loop from work RAM and from ROM, with the display blanked, and records the V counter after each would separate the two cases.

---
id: "sound-ym2612-timer-b-period"
title: "YM2612 timer B period"
area: "sound"
evidence: "test-rom"
agreement: "consistent"
---

# YM2612 timer B period

Timer B counts 8 bits loaded through register 26H and lasts 288 microseconds multiplied by (256 minus the loaded value), from 0.288 ms to 73.44 ms. That step of 288 microseconds equals 2304 chip clocks at the nominal 8 MHz the overview assumes, so on hardware its length scales with the actual chip clock. Timer A (registers 24H and 25H) lasts 18 microseconds multiplied by (1024 minus its value).

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.103 to p.104. Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), Sound Software Manual section (dated February 21, 1992) bound into this copy: PDF 116, timer A and timer B formulas. Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Community: [Plutiedev, YM2612 register reference, $26 timer B](https://www.plutiedev.com/ym2612-registers#reg-26). Timer B period is approximately (256 minus the value) times 300.34 microseconds; the page notes Sega's documented values assume 8 MHz while the chip runs at the 68000 clock (7.67 MHz NTSC).
- Emulator: [Genesis Plus GX, timer B and timer A base values](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/ym2612.c#L1542-L1550). Timer A reloads 1024 minus its value and timer B 16 times (256 minus its value), so the timer B step is 16 times the timer A step, the same ratio as the manual's 288 and 18 microseconds.
- Emulator: [Nuked-OPN2, timer B sub-counter](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/ym3438.c#L1115-L1157). The timer B counter advances once per 16 steps of a sub-counter, then counts up to overflow.
- Test ROM: [testpico (notaz), Z80 timer B run](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/z80_test.s80#L162-L178). The Z80 synchronises to a timer B overflow and saves the V counter, loads $C0 into 26H (64 counts), starts the timer through 27H and saves the V counter again when the overflow flag sets.
- Test ROM: [testpico (notaz), Z80 timer A run](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/z80_test.s80#L142-L159). Timer A is run the same way with 24H and 25H at 0 (1024 counts).
- Test ROM: [testpico (notaz), timer a z80 and timer b z80 checks](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1377-L1425). Both runs must advance the V counter by $27 to $29 on NTSC ($F4 to $F6 on PAL).
- Test ROM result: [jgenesis issue 482, hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483). testpico 30a5783 run on a Model 2 VA2 console: all Mega Drive tests passed except time z80 vdp and time z80 bank rom. Covers: Z80 timer B run; Z80 timer A run; timer a z80 and timer b z80 checks.
- Community: [SGDK, XGM2 driver header](https://github.com/Stephane-D/SGDK/blob/d63c5bd24088bf4ef0cdb8ff371e0399ad6023fb/src/snd/xgm2/drv_xgm2.s80#L49-L58). Derives the sample rate as the FM base clock divided by (1024 minus the timer A value), with the base clock taken as the chip input clock divided by 144 (7,670,453 Hz NTSC giving about 53.3 kHz, 7,600,489 Hz PAL giving about 52.8 kHz; that input clock is the master clock divided by 7), so the timer A step follows the real chip clock.

## Notes

At the real chip clock (the same clock as the 68000 divided down) the step is about 300 microseconds rather than 288, as the clock-scaling remark above implies.

The test ROM window in numbers: 64 timer B steps of 2304 chip clocks, with the chip clocked at the master clock divided by 7, are 1,032,192 master clocks, or 301.8 lines of 3420 master clocks. The NTSC V counter repeats six values once per frame, and the run starts a few lines after line 0, so it spans one such repeat and the counter advances by about 295.8, which is $27 to $28 modulo 256 and inside the window. A fixed 288 microsecond step would give about 289.4 NTSC lines and an advance near $1B, outside it. Timer A's 1024 steps of 144 clocks are the same 147,456 chip clocks. testpico at commit 30a5783 passed both tests on an NTSC Model 2 VA2 console ([hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483)), so on hardware the step follows the real chip clock, as stated above.

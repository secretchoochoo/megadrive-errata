---
id: "sound-ym2612-timer-control-register-27h"
title: "YM2612 register 27H timer control"
area: "sound"
evidence: "emulator"
agreement: "manual-wrong"
---

# YM2612 register 27H timer control

Register 27H bits 7 and 6 set the channel 3 mode (00 normal; 01 four separate operator frequencies; 10 the same plus CSM, where a timer A overflow keys channel 3 on; 11 the same as 01, as both cited emulators implement it). Bits 5 and 4 reset the timer B and timer A flags (writing 1 clears the flag), bits 3 and 2 enable the flag for timers B and A, and bits 1 and 0 load (start) timers B and A (1 starts the timer, 0 stops it). With enable clear a timer keeps cycling without setting its flag.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.104 to p.105. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Community: [Plutiedev, YM2612 register reference, $27](https://www.plutiedev.com/ym2612-registers#reg-27). Bit assignments match the note; mode 10 is listed as CSM mode, not as invalid.
- Emulator: [Nuked-OPN2, register 27H](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/ym3438.c#L398-L406). Bits 7-6 are the channel 3 mode, with CSM enabled when the mode equals 2 (binary 10); bits 5-4 reset, 3-2 enable and 1-0 load timers B and A.
- Emulator: [Genesis Plus GX, CSM mode check](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/ym2612.c#L797-L798). Mode 10 (top two bits 0x80) runs the CSM key control routine.
- Emulator: [Nuked-OPN2, channel 3 special mode](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/ym3438.c#L1298-L1301). Any nonzero channel 3 mode (01, 10 or 11) selects the per-operator frequencies.
- Emulator: [Genesis Plus GX, channel 3 frequency refresh](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/ym2612.c#L2015-L2019). Channel 3 uses one shared frequency only when both mode bits are 0; modes 01, 10 and 11 use per-operator frequencies.

## Notes

The manual (Overview p.104 to p.105) calls mode 1x invalid. Nuked-OPN2, Genesis Plus GX and Plutiedev all treat mode 10 as CSM mode (the channel 3 key is triggered by timer A overflow), and both emulators treat mode 11 like mode 01 (per-operator frequencies, no CSM), so that part of the manual is treated as an error. The overview says nobody at Sega used the timers and takes this description from the Japanese manual.

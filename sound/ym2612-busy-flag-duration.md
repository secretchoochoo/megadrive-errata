---
id: "sound-ym2612-busy-flag-duration"
title: "How long the YM2612 busy flag stays set after a write"
area: "sound"
evidence: "emulator"
agreement: "consistent"
---

# How long the YM2612 busy flag stays set after a write

The manual tells software to read the status byte before each write and wait until bit 7 (busy) returns to 0, but gives no duration. A write to a data port (4001 or 4003) sets the busy flag for 32 of the chip's internal clock steps, each step being 6 cycles of the chip's input clock: 192 input clocks, which with the chip clocked at the master clock divided by 7 is 1,344 master clocks, about 25 microseconds. A write to an address port (4000 or 4002) does not set the flag.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.99. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Emulator: [Nuked-OPN2, busy counter](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/ym3438.c#L224-L236). A detected data-port write starts the busy latch, a 5-bit counter advances once per internal clock while it is set, and the latch clears when the counter reaches 32; the status bit follows the latch one clock later. The write routine (L1346-L1360) flags data and address writes separately, and only the data flag starts the counter.
- Emulator: [Nuked-OPN2, clock step](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/README.md#L20). One internal clock is 6 master clocks of the chip.
- Emulator: [Genesis Plus GX, YM2612 write](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/sound.c#L112-L126). A data-port write sets the end of the busy period 32 chip steps after the next step boundary, a step being 7 times 6 master clocks (L44); address-port writes leave it alone. The status read (L131-L153) sets bit 7 until that point. This applies to the discrete and integrated YM2612 settings, not to the enhanced one.
- Emulator: [BlastEm, YM2612 data write](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/ym2612.c#L677-L680). A data write starts the busy period one chip step after the write; the period is 32 steps of 6 chip clocks (L23, L144-L145), and the status read (L1032-L1034) sets bit 7 inside it.

## Notes

Nuked-OPN2 is derived from a die of the YM3438, the CMOS version of the chip, and Genesis Plus GX models the YM2612 used in the console; BlastEm gives the same 32-step busy period as both. No test ROM with a published result times the busy flag. The point where the period starts differs slightly between the two (Nuked-OPN2 needs a clock to detect the write and shows busy one clock later; Genesis Plus GX rounds the write up to the next step, and BlastEm starts one step after the write), so the total seen by software can be a step longer than 32.

---
id: "sound-ym2612-dac-registers"
title: "YM2612 DAC registers"
area: "sound"
evidence: "emulator"
agreement: "manual-wrong"
---

# YM2612 DAC registers

Register 2AH takes the 8-bit DAC sample and register 2BH bit 7 enables the DAC. With the DAC enabled its output replaces FM channel 6, and sample timing is entirely up to software.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.92; p.101; p.103; p.107. Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), Sound Software Manual section (dated February 21, 1992) bound into this copy: section page 11 (PDF 115, part II note); section page 13 (PDF 117, DAC text). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Community: [Plutiedev, YM2612 register reference, $B4+ panning](https://www.plutiedev.com/ym2612-registers#reg-B4). The panning register exists per channel: $B4 for channels 1 and 4, $B5 for 2 and 5, $B6 for 3 and 6; the page also says bank 1 serves the last three channels.
- Emulator: [Nuked-OPN2, panning write](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/ym3438.c#L323-L327). The $B4 group is stored per channel, with the channel taken from the register address including the bank bit, so $B6 in the second bank is channel 6.
- Emulator: [Nuked-OPN2, DAC replaces the channel 6 output](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/ym3438.c#L969-L976). The DAC sample replaces only the channel 6 FM output; the pan bits latched for that slot are the ones stored for channel 6.
- Emulator: [Genesis Plus GX, panning write](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/ym2612.c#L1746-L1755). Pan masks are indexed by channel; the second bank offsets the channel by three.
- Emulator: [Genesis Plus GX, DAC replaces the channel 6 output](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/ym2612.c#L2057). With the DAC enabled the DAC value is placed in the channel 6 output.
- Emulator: [Genesis Plus GX, channel 6 output masked by its pan bits](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/ym2612.c#L2108). The channel 6 output, including the DAC value, is masked by the pan bits stored for channel 6 (index 5).

## Notes

Both manuals say the only channel 6 register that still affects the DAC is the stereo part of "register B4H" (Overview p.107; Sound Software Manual section page 13). The manuals' own register map says the second register bank repeats registers 30H to B4H for channels 4 to 6 (Overview p.101; Sound Software Manual section page 11), which makes B4H in that bank channel 4. Two emulators and Plutiedev agree that channel 6 stereo is B6H in the second bank (written through $4002 and $4003). The manual wording is treated as an error.

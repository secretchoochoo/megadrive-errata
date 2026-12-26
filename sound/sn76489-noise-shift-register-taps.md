---
id: "sound-sn76489-noise-shift-register-taps"
title: "SN76489 noise shift register width, taps and reset value"
area: "sound"
evidence: "emulator"
agreement: "consistent"
---

# SN76489 noise shift register width, taps and reset value

The manual excerpt does not give these details. Emulator sources use a 16-bit register whose white-noise feedback is the XOR of bits 0 and 3, and set it to 8000 hex (only the top bit set) on every write to the noise register.

## Sources

- *The SN76489 Sound Chip (excerpt)* (unknown), p.1. Inventory: `The_SN76489_Sound_Chip.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, PSG noise register type and tap mask](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/psg.c#L52-L54). The integrated (Genesis) PSG uses a shift register 16 bits wide with a tap mask of 0x9, bits 0 and 3.
- Emulator: [Genesis Plus GX, noise register write](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/psg.c#L289-L315). Every write to the noise control register resets the shift register to its top bit.
- Emulator: [BlastEm, noise register write](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/psg.c#L64-L78). A noise register write sets the shift register to 0x8000, a 16-bit register.
- Emulator: [BlastEm, noise shift](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/psg.c#L121-L126). The register rotates right; for white noise the new top bit is XORed with the tap at bit 3, matching the mask above.

## Notes

The excerpt is silent on the width, taps and reset value. Two emulators agree on a 16-bit register, white-noise taps on bits 0 and 3, and a reset to the top bit on every noise register write.

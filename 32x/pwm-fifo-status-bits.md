---
id: "32x-pwm-fifo-status-bits"
title: "PWM FIFO full and empty bits"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# PWM FIFO full and empty bits

In the left, right and mono pulse width registers ($A15134, $A15136 and $A15138 on the 68000 side), bit 15 reads as FIFO full and bit 14 reads as FIFO empty. Both are read-only; the pulse width itself is written in bits 11 to 0, which read back as undefined data.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.25 (PDF 27). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, pulse width register reads](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-external.cpp#L100-L119). Left, right and mono reads put full in bit 15 and empty in bit 14.
- Emulator: [jgenesis, pulse width register reads](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/pwm.rs#L310-L327). Full in bit 15 and empty in bit 14.
- Emulator: [MAME, pulse width register reads](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L840-L854). Returns per-channel status words, in which full is bit 15 and empty bit 14; the mono read is the AND of both channels.
- Emulator: [PicoDrive, pulse width register reads](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/pwm.c#L179-L200). Bit 15 is full and bit 14 empty for each channel.

## Notes

All four emulators use bit 15 for full and bit 14 for empty. For the mono register they combine the channels differently: ares and jgenesis report full if either channel is full and empty if both are empty, MAME requires both channels for either flag, and PicoDrive reports the right channel's state. The manual does not describe the mono combination. Agreement is `consistent` for the bit positions.

---
id: "32x-pwm-output-mode-3-not-allowed"
title: "PWM channel output setting 3 is not allowed"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# PWM channel output setting 3 is not allowed

Each PWM channel's two output-select bits in the PWM control register (RMD0 and RMD1 for the right channel, LMD0 and LMD1 for the left) choose off, left or right output. The value with both bits set is marked 'setting not allowed'. The manual gives no result for that setting: it does not say the write is ignored, and it does not describe a hang or a fault.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.24 (PDF 26). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, PWM output mode](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/pwm.cpp#L37-L47). Mode 3 outputs nothing.
- Emulator: [jgenesis, PWM output mode](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/pwm.rs#L18-L40). Value 3 is treated as off.
- Emulator: [MAME, PWM output mode](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L799-L821). Mode 3 shows an on-screen message, outputs nothing and carries on.
- Emulator: [PicoDrive, PWM mixer](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/pwm.c#L275-L279). Both channels at value 3 are treated as silence.

## Notes

A short line on the same page says 'both cannot be set to Lch or Rch'; its exact meaning is not spelled out. No emulator faults or hangs on the disallowed setting: ares, jgenesis and MAME output nothing for that channel (MAME also shows a message), and PicoDrive treats both channels at 3 as silence. These are choices for a setting the manual leaves without a defined result, and they agree with it only in that nothing stops. Agreement is `consistent`.

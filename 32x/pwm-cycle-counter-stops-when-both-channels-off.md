---
id: "32x-pwm-cycle-counter-stops-when-both-channels-off"
title: "The PWM cycle counter stops while both channels are off"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# The PWM cycle counter stops while both channels are off

The PWM cycle register at $A15132 sets the PWM period. The manual says the cycle counter does not run when both the left and right channel outputs are set to off in the PWM control register. The page does not say what else stops with it.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.24 (PDF 26). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, PWM step](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/pwm.cpp#L23-L35). FIFO reads and the timer count happen only while at least one channel is set to left or right.
- Emulator: [jgenesis, PWM tick](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/pwm.rs#L184-L186). The counters are stopped when both channels are off; a comment says so.
- Emulator: [MAME, PWM timer setup](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L768-L770). The PWM timer is not scheduled when all four output-select bits are 0.
- Emulator (dissenting): [PicoDrive, PWM control change](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/pwm.c#L34-L38). A comment says the FIFO should stop when the output select is 0 but that a test disagrees; the control value is not used to stop it.
- Emulator (dissenting): [PicoDrive, PWM FIFO and timer loop](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/pwm.c#L81-L93). The loop stops only for a zero cycle value, so periods and timer counts go on with both channels off.

## Notes

ares, jgenesis and MAME stop the counter with both channels off. PicoDrive keeps it running and its comment cites a 'mars test' program, with no published source or result to link. The emulators also differ when a channel is set to the disallowed value 3: ares and jgenesis treat it as off, while MAME runs the timer whenever any output-select bit is set; the manual does not cover that case (see [PWM channel output setting 3 is not allowed](pwm-output-mode-3-not-allowed.md)). Agreement is `consistent`, with PicoDrive as a dissent.

---
id: "32x-pwm-fifo-full-write-drops-oldest"
title: "A PWM FIFO write when full drops the oldest entry"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# A PWM FIFO write when full drops the oldest entry

Writing a pulse width while that channel's PWM FIFO is full does not stall or refuse the write. The oldest entry is discarded and the FIFO shifts by one entry, so the new value is kept.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.25 (PDF 27, note under the pulse width registers). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, PWM FIFO](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/m32x.hpp#L149-L162). Three-entry FIFO; a write when full purges the oldest entry.
- Emulator: [jgenesis, PWM FIFO push](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/pwm.rs#L110-L125). Three-entry FIFO; a push when full pops the front first.
- Emulator: [MAME, PWM FIFO write](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/mame/shared/mega32x.cpp#L869-L894). Three-entry FIFO; a write when full pops the oldest entry first.
- Emulator: [PicoDrive, PWM FIFO write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/pwm.c#L231-L264). A write with three entries queued advances the read index, dropping the oldest.

## Notes

The same note says each channel has three FIFO stages, and that with both channels off the cycle counter stops, so a FULL flag that has become 1 stays at 1 until a channel is turned on. All four emulators use a three-entry FIFO per channel and drop the oldest entry on a write when full. Agreement is `consistent`.

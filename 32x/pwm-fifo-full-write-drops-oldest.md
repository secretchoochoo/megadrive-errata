---
id: "32x-pwm-fifo-full-write-drops-oldest"
title: "A PWM FIFO write when full drops the oldest entry"
area: "32x"
evidence: "manual"
agreement: "open"
---

# A PWM FIFO write when full drops the oldest entry

Writing a pulse width while that channel's PWM FIFO is full does not stall or refuse the write. The oldest entry is discarded and the FIFO shifts by one entry, so the new value is kept.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.25 (PDF 27, note under the pulse width registers). Inventory: `32XUSHardwareManual.pdf`.

## Notes

The same note says each channel has three FIFO stages, and that with both channels off the cycle counter stops, so a FULL flag that has become 1 stays at 1 until a channel is turned on. Nothing beyond the manual was found, so agreement is `open`.

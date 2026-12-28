---
id: "32x-pwm-rtp-dreq1-enable"
title: "PWM control bit 7 (RTP) enables DREQ1"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# PWM control bit 7 (RTP) enables DREQ1

Bit 7 of the PWM control register, RTP, enables the DREQ1 request that the PWM block raises to the SH-2's on-chip DMA controller. It is 0 (off) after reset. The manual marks the bit as applying to the SH-2 side only, and the 68000 view of the register at $A15130 shows it as read-only.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.24 (PDF 26). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, SH-2 PWM control write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-internal.cpp#L245-L261). The SH-2 write sets RTP.
- Emulator: [ares, 68000 PWM control write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-external.cpp#L277-L289). The 68000 write leaves RTP unchanged.
- Emulator: [ares, PWM timer](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/pwm.cpp#L28-L34). DREQ1 follows RTP on each timer period.
- Emulator: [jgenesis, PWM control writes](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/pwm.rs#L84-L107). The 68000 cannot change RTP; the SH-2 can.
- Emulator: [jgenesis, PWM timer](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/pwm.rs#L236-L245). DREQ1 is raised when RTP is set.
- Emulator: [PicoDrive, PWM timer](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/pwm.c#L50-L57). With RTP set, each timer event raises DREQ1.

## Notes

ares, jgenesis and PicoDrive raise DREQ1 from the PWM timer when RTP is set, and ares and jgenesis let only the SH-2 change the bit. MAME's 68000 write leaves bit 7 unchanged, but no DREQ1 from the PWM was found in its source. Agreement is `consistent`.

The manual names RTP as the DREQ1 enable but gives no timing for the request. In ares, jgenesis and PicoDrive (the timer lines above), DREQ1 is raised on the same PWM timer event that raises the PWM interrupt, so at most once per PWM interrupt period. When the request is dropped again differs between them and is not settled here.

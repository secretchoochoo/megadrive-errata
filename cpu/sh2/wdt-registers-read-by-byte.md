---
id: "cpu-sh2-wdt-registers-read-by-byte"
title: "SH7604 WDT registers are read by byte access"
area: "sh2"
evidence: "emulator"
agreement: "open"
---

# SH7604 WDT registers are read by byte access

The SH7604 watchdog timer registers are read by byte access: WTCSR at H'FFFFFE80, WTCNT at H'FFFFFE81 and RSTCSR at H'FFFFFE83. The manual says a word or longword read does not return the correct value, without saying what it does return.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.321, Table 12.2 (PDF 337); printed p.325, section 12.2.4 (PDF 341). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [MAME, WTCSR/WTCNT read](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/devices/cpu/sh/sh7604.cpp#L1313-L1317). A read at H'FFFFFE80 returns WTCSR in the upper byte and WTCNT in the lower byte.
- Emulator: [ares, I/O word read](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/bus.cpp#L61-L66). A word read is built from two byte reads, so a word read at H'FFFFFE80 returns WTCSR then WTCNT.
- Emulator: [PicoDrive, SH-2 peripheral word read](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/sh2soc.c#L326-L335). A word read returns the two stored bytes side by side, WTCSR then WTCNT at H'FFFFFE80.

## Notes

The three emulators agree on byte reads and agree with one another on word reads, returning the two register bytes side by side. Since the manual says only that a word read is not correct, nothing here shows whether that combined value matches hardware, so agreement is `open`. A longword read of H'FFFFFE00-H'FFFFFEFF is an address error by Table 4.6 (printed p.71, PDF 87). Writes use other rules: [SH7604 WDT registers are written by word access only](wdt-registers-written-by-word-only.md).

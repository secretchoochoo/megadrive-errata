---
id: "cpu-sh2-wdt-write-key-selects-register"
title: "SH7604 WTCSR and WTCNT share one write address, selected by the upper byte"
area: "sh2"
evidence: "emulator"
agreement: "consistent"
---

# SH7604 WTCSR and WTCNT share one write address, selected by the upper byte

The SH7604 watchdog timer's control/status register (WTCSR) and counter (WTCNT) are both written by a word write to H'FFFFFE80. The upper byte of the word picks the register, H'A5 for WTCSR and H'5A for WTCNT, and the lower byte is the value written.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.321, section 12.1.4 and Table 12.2 (PDF 337); printed p.324-325, section 12.2.4 and figures 12.2-12.3 (PDF 340-341). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [MAME, WTCSR/WTCNT write](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/devices/cpu/sh/sh7604.cpp#L1324-L1356). The upper byte of the word written at H'FFFFFE80 selects WTCNT (H'5A) or WTCSR (H'A5); the lower byte is the value.
- Emulator: [ares, WTCSR/WTCNT write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/io.cpp#L682-L702). The byte at H'FFFFFE80 is kept as a select value, and the byte at H'FFFFFE81 goes to WTCSR when it is H'A5 and to WTCNT when it is H'5A.
- Emulator: [PicoDrive, SH-2 peripheral word write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/sh2soc.c#L465-L472). A word write at H'FFFFFE80 stores its lower byte in WTCSR when the upper byte is H'A5 and in WTCNT when it is H'5A.

## Notes

MAME, ares and PicoDrive all decode the key byte this way, so agreement is `consistent`. None of them is documented as acting on a word write at H'FFFFFE80 whose upper byte is neither key, and the manual does not say either. The access sizes are in [SH7604 WDT registers are written by word access only](wdt-registers-written-by-word-only.md) and [SH7604 WDT registers are read by byte access](wdt-registers-read-by-byte.md); RSTCSR has its own keys, in [SH7604 RSTCSR write keys](wdt-rstcsr-write-keys.md).

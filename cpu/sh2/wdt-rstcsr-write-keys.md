---
id: "cpu-sh2-wdt-rstcsr-write-keys"
title: "SH7604 RSTCSR write keys"
area: "sh2"
evidence: "emulator"
agreement: "conflict"
---

# SH7604 RSTCSR write keys

The SH7604 reset control/status register (RSTCSR) is written by a word write to H'FFFFFE82, and the upper byte decides what the write does. H'A5 in the upper byte with H'00 in the lower byte clears the watchdog overflow flag WOVF (bit 7) and leaves RSTE and RSTS alone. H'5A in the upper byte copies bits 6 and 5 of the lower byte into RSTE and RSTS and leaves WOVF alone.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.321, section 12.1.4 and Table 12.2 (PDF 337); printed p.324-325, section 12.2.4 and figures 12.2-12.3 (PDF 340-341). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [MAME, RSTCSR write](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/devices/cpu/sh/sh7604.cpp#L1358-L1372). H'A5 with bit 7 of the lower byte clear clears WOVF; H'5A copies bits 6 and 5 into RSTE and RSTS and keeps WOVF.
- Emulator (dissenting): [ares, RSTCSR write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/io.cpp#L704-L709). Any byte written at H'FFFFFE83 sets RSTS, RSTE and WOVF from its bits 5 to 7, with no key byte checked.
- Emulator (dissenting): [PicoDrive, SH-2 peripheral word write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/sh2soc.c#L477-L478). A word write anywhere other than H'FFFFFE80, H'FFFFFE82 included, is stored as written, with no key byte checked.

## Notes

Only MAME follows both keys; ares and PicoDrive take the written bits with no key, and ares can also set WOVF by writing a 1 in bit 7, where the manual allows only 0 to be written there. Two of the three dissent and neither dissent cites a hardware test, so agreement is `conflict` until a test ROM settles it. WTCSR and WTCNT use different keys at a different address: [SH7604 WTCSR and WTCNT share one write address, selected by the upper byte](wdt-write-key-selects-register.md).

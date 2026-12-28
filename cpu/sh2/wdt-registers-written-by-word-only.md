---
id: "cpu-sh2-wdt-registers-written-by-word-only"
title: "SH7604 WDT registers are written by word access only"
area: "sh2"
evidence: "emulator"
agreement: "conflict"
---

# SH7604 WDT registers are written by word access only

The SH7604 watchdog timer registers WTCSR, WTCNT and RSTCSR are written only by word access; the manual says they cannot be written by byte or longword access. The manual does not say what happens to the register when a byte write is made to one of their addresses.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.321, section 12.1.4 and Table 12.2 (PDF 337); printed p.324-325, section 12.2.4 and figures 12.2-12.3 (PDF 340-341); printed p.71, Table 4.6 (PDF 87). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator (dissenting): [MAME, WTCSR/WTCNT write](https://github.com/mamedev/mame/blob/e88844361c7de950ec9cddb62e1919d4b4f1d822/src/devices/cpu/sh/sh7604.cpp#L1324-L1327). A byte write is merged into the value latched from earlier writes at H'FFFFFE80 and the result is decoded, so a byte write takes effect when the merged upper byte is a key.
- Emulator (dissenting): [ares, WTCSR/WTCNT write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/io.cpp#L682-L702). Word writes are handled as two byte writes, so a byte H'A5 or H'5A at H'FFFFFE80 followed by a byte at H'FFFFFE81 writes the register.
- Emulator (dissenting): [PicoDrive, SH-2 peripheral byte write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/sh2soc.c#L416-L418). A byte write stores the byte at its address, so a byte at H'FFFFFE80 or H'FFFFFE81 replaces WTCSR or WTCNT with no key.

## Notes

All three emulators let byte writes change the registers, each in its own way, against the manual's word-only rule. None of them cites a hardware test for this case, and each path follows from how that emulator dispatches peripheral accesses in general, so the evidence is too thin to grade the manual wrong; agreement is `conflict`. For longword writes, Table 4.6 makes any longword access to H'FFFFFE00-H'FFFFFEFF an address error; ares raises that error only when built with its address error option ([ares, longword I/O write](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/sh7604/bus.cpp#L260-L265)). The key bytes are in [SH7604 WTCSR and WTCNT share one write address, selected by the upper byte](wdt-write-key-selects-register.md).

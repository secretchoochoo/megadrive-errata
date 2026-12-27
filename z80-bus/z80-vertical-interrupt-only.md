---
id: "z80-bus-z80-vertical-interrupt-only"
title: "The Z80 receives only the vertical interrupt"
area: "z80-bus"
evidence: "emulator"
agreement: "consistent"
---

# The Z80 receives only the vertical interrupt

The Z80's only interrupt source is the video vertical interrupt.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.90. Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), the bound-in Genesis Sound Software Manual (21 February 1992), its printed p.1 (PDF 105), the Interrupt part of the Z80 mapping section. Inventory: `GenesisSoftwareManual.pdf`. The same page is printed in `Genesis_Sound_Software_Manual_-_21-_02_-_1992.pdf` (PDF 5), which is the same text and counts once.

## Evidence

- Emulator: [Genesis Plus GX, vertical interrupt in the Mega Drive frame loop](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/system.c#L498-L521). The 68000 level 6 interrupt is raised only when register 1 bit 5 is set, but the Z80 interrupt line is asserted unconditionally and cleared at the end of the line; nothing else in the Mega Drive frame loop asserts it.
- Emulator: [Genesis Plus GX, master clock and cycles per line](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/system.h#L60-L65). NTSC master clock 53,693,175 Hz and 3,420 master cycles per line, so one line lasts about 63.7 µs.
- Emulator: [Genesis Plus GX, vertical interrupt cycle within the line](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L56-L58). The vertical interrupt (and with it the Z80 line) is raised 770 master cycles into the line in H32 mode and 788 in H40 mode.
- Emulator: [BlastEm, Z80 interrupt pulse](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L453-L466). The Z80's only interrupt pulse is scheduled from the VDP's next vertical interrupt, with a fixed width (the constant `Z80_INT_PULSE_MCLKS`).
- Emulator: [BlastEm, Z80 interrupt pulse width](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L31-L33). The pulse width is a fixed 2,573 master clocks, with 15 master clocks per Z80 clock; the source comment gives a measured value of about 171.5 Z80 clocks. That is about 47.9 µs at the NTSC master clock of 53,693,175 Hz.
- Emulator: [BlastEm, vdp_next_vint_z80](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L6450-L6507). Computes the time of the Z80 vertical interrupt without reading the vertical interrupt enable bit.

## Notes

The documents do not say whether that interrupt is gated by the 68000's vertical-interrupt enable bit (register 1 bit 5). Both emulators deliver it to the Z80 whatever that bit is set to. They differ on how long the line stays asserted: to the end of the line in Genesis Plus GX, a fixed pulse of about 171.5 Z80 clocks in BlastEm.

The Software Manual's sound section gives the interrupt a period of 16 ms and a length of "64ms". The printed unit cannot be right, since a 64 ms pulse could not fit in a 16 ms period. Reading it as 64 µs, about one scan line (63.7 µs at NTSC line timing), is an unverified interpretation. The two emulators differ in mechanism but agree in duration: Genesis Plus GX asserts the line 770 or 788 master cycles into the line and clears it at the end of that line, about 49 µs, and BlastEm uses a fixed pulse of 2,573 master clocks, about 47.9 µs. Both are near 48-49 µs, shorter than the manual's approximate 64 µs (one full line), so the manual's figure is about 15 µs (roughly a quarter) longer than either emulator. The note's claim, that the vertical interrupt is the Z80's only interrupt, is what the grade covers; the manual's pulse length is approximate and has a unit that cannot be right.

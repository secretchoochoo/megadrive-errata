---
id: "z80-bus-z80-bank-register-serial-write"
title: "Z80 bank register selects a 32 KB window of 68000 memory"
area: "z80-bus"
evidence: "emulator"
agreement: "manual-wrong"
---

# Z80 bank register selects a 32 KB window of 68000 memory

The Z80 sees 68000 memory through a 32 KB window at $8000 to $FFFF. The window's position is a 9-bit value giving 68000 address bits 23 down to 15, written to the bank register at Z80 address $6000 one bit per write, nine writes in all, using bit 0 of each write. The manual diagrams give the first write as A23; emulator sources shift each new bit in at the top instead, so the first write ends up as A15 and the ninth as A23.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.77; p.78; p.89. Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.78 (PDF 90). Inventory: `GenesisSoftwareManual.pdf`.
- *Genesis Technical Bulletins* (dates as given per bulletin), bulletin #13, dated 1991-09-09 (PDF 34). Inventory: `GenesisTechnicalBulletins.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, bank register write](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/genesis.c#L561-L563). Each write shifts the register right and inserts the new bit at the top (bit 23 of the address), so the first of nine writes ends up as A15 and the ninth as A23.
- Emulator: [BlastEm, bank register write](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L1329-L1330). A 9-bit register is shifted right with the new bit inserted at bit 8.
- Emulator: [Nuked-MD, Z80 bank register](https://github.com/nukeykt/Nuked-MD/blob/594ca2a494104df559a907db7c8f5602a93b2078/arbiter.c#L645). The die-derived arbiter shifts the 9-bit register right and inserts the new bit at bit 8.
- Emulator: [Nuked-MD, bank bits driven onto the address bus](https://github.com/nukeykt/Nuked-MD/blob/594ca2a494104df559a907db7c8f5602a93b2078/arbiter.c#L649-L651). The register's bit 0 lands at the lowest bank address bit (A15) and bit 8 at A23.

## Notes

The only manual statements of the order are diagrams: the Overview p.78 and Software Manual p.78 diagrams list the first write as A23 and the ninth as A15, and the Overview p.89 and the Sound Software Manual section (section page 1) draw nine rows from first to ninth with A23 and A15 at the ends without stating a direction. The text of Overview p.78 also gives the register as "8000", while its diagram, p.89 and the Software Manual give 6000. Three emulators, one of them derived from the die, shift each new bit in at the top, the reverse of the diagrams, so the manual order is treated as an error. A symmetric bank value is unaffected. No Technical Bulletin states the order. Bulletin #13 says the register must be written by the Z80, not the 68000; that claim is covered by the note on 68000 writes to the bank register.

---
id: "z80-bus-bank-register-68000-write"
title: "The 68000 can write the Z80 bank register at $A06000"
area: "z80-bus"
evidence: "emulator"
agreement: "consistent"
---

# The 68000 can write the Z80 bank register at $A06000

The Z80 bank register (Z80 address $6000) also appears to the 68000 at $A06000, and a 68000 write there, made while the 68000 holds the Z80 bus, shifts one bit into the register exactly as a Z80 write does. The Software Manual says the register can be set from the 68000. Bulletin #13 contradicts it, saying the bank must be set by the Z80; two emulators accept 68000 writes, in line with the manual.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.77 (PDF 89). Inventory: `GenesisSoftwareManual.pdf`.
- *Genesis Technical Bulletins* (dates as given per bulletin), bulletin #13, dated 1991-09-09 (PDF 34); and the 'Corrections to MD Manual, Page 77' item in the untitled pages after bulletin #6 (PDF 22). Inventory: `GenesisTechnicalBulletins.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, 68000 write to the Z80 area](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/mem68k.c#L176-L196). The 68000 byte-write handler for the Z80 area sends a write at offset $6000 to the bank register, using bit 0 of the data.
- Emulator: [BlastEm, 68000 write to the Z80 area](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L1303-L1330). With the Z80 bus held, a 68000 write to $A06000 shifts the bit into the 9-bit bank register.

## Notes

The manual's memory map from the 68000 side lists the bank register at $A06000 and says it can be set from the 68000, while warning not to access the Z80 bank window from the 68000. Bulletin #13 states the opposite for the register and says later manual versions would reflect it; the 1992 copy #229 still carries the original wording. The untitled correction page gives the same instruction and says its page numbers refer to the original Japanese manual. Neither bulletin gives a reason. The emulators do not show why Sega issued the instruction, and no test ROM result has been found; the note follows the emulators. The bit order of the register is covered by the note on the Z80 bank register.

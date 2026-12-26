---
id: "vdp-vsram-entry-width"
title: "VSRAM entries are 11 bits wide"
area: "vdp"
evidence: "emulator"
agreement: "manual-wrong"
---

# VSRAM entries are 11 bits wide

Each of the 40 vertical scroll RAM entries holds 11 bits: a word written to VSRAM reads back with bits 10 to 0 intact. The Technical Overview's terminology list describes VSRAM as 40 words of 10 bits, which is wrong; the same document's VSRAM access page shows an 11-bit value (VS10 to VS0), and its vertical scroll page says the scroll value is 11 bits, of which only 10 take effect outside interlace mode 2.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.12 (terminology, the 10-bit statement); p.33 (VSRAM access, VS10 to VS0); p.50 (vertical scroll, 11-bit value and the interlace cases). Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, VSRAM declaration](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L70). VSRAM is declared as 40 entries of 11 bits.
- Emulator: [Genesis Plus GX, VSRAM read](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L2554-L2555). A data port read from VSRAM keeps the low 11 bits of the stored entry.
- Emulator: [BlastEm, VSRAM bit mask](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.h#L38). The VSRAM mask is $7FF, 11 bits.
- Emulator: [BlastEm, VSRAM read](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L1319-L1324). A VSRAM read keeps the stored entry's low 11 bits.

## Notes

The vertical scroll page says only the low 10 bits of the value take effect outside interlace mode 2, which may be where the 10-bit figure on p.12 comes from; the entry still stores the 11th bit. The other five bits of a VSRAM read are not graded here: both emulators fill them from the VDP's write FIFO rather than returning zero.

No public test ROM with a recorded hardware result checks the width. Writing $FFFF to every entry and reading each back (expecting $07FF in the low 11 bits) would settle it.

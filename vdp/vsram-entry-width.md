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
- Emulator: [Nuked-MD, VSRAM write](https://github.com/nukeykt/Nuked-MD/blob/594ca2a494104df559a907db7c8f5602a93b2078/vdp.c#L3312-L3330). Each of the 40 entries is written in two parts, bits 7 to 0 and bits 10 to 8; no other bits of the written word are stored.
- Emulator: [Nuked-MD, VSRAM read](https://github.com/nukeykt/Nuked-MD/blob/594ca2a494104df559a907db7c8f5602a93b2078/vdp.c#L2740-L2746). A VSRAM read replaces bits 10 to 0 of the VDP's data word with the stored entry and leaves bits 15 to 11 as they were.

## Notes

The vertical scroll page says only the low 10 bits of the value take effect outside interlace mode 2, which may be where the 10-bit figure on p.12 comes from; the entry still stores the 11th bit. The other five bits of a VSRAM read are not graded here: Genesis Plus GX and BlastEm fill them from the VDP's write FIFO rather than returning zero.

MAME differs. At the commit of its 0.289 release, MAME [keeps VSRAM as 64 16-bit words](https://github.com/mamedev/mame/blob/f34f02505e32c1993c6a782b6814232cbfc74e36/src/devices/video/315_5313.cpp#L308), [stores the whole written word](https://github.com/mamedev/mame/blob/f34f02505e32c1993c6a782b6814232cbfc74e36/src/devices/video/315_5313.cpp#L449-L451) and [returns it unchanged on a read](https://github.com/mamedev/mame/blob/f34f02505e32c1993c6a782b6814232cbfc74e36/src/devices/video/315_5313.cpp#L949-L952), so all 16 bits of every entry read back. The die-derived Nuked-MD stores 11 bits, as Genesis Plus GX and BlastEm do. By the repository's rule for sources that disagree (one emulator built from die photographs settles a question), the 11-bit reading stands and the grade stays `manual-wrong`; MAME's reading is recorded here, not hidden.

This repository's VSRAM-width test ROM ([`vdp-vsram-entry-width`](../test-roms/vdp-vsram-entry-width/README.md), ROM SHA-256 beginning d196eb0c) writes $FFFF, $AAAA and $5555 to all 40 entries and reads each back. It gives 11 bits ($07FF) in BlastEm 1.0.0 and 16 bits ($FFFF) in MAME 0.289. Those runs show only what each emulator does and are not evidence about a console. No hardware result for the ROM has been published; a console run would settle the width directly.

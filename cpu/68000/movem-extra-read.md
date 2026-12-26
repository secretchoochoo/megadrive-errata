---
id: "cpu-68000-movem-extra-read"
title: "MOVEM from memory reads one word past the last register"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# MOVEM from memory reads one word past the last register

A MOVEM from memory to registers makes one more read bus cycle than the register list needs: after the last selected register is loaded, the 68000 reads the word that follows it, and discards the value. This applies to both sizes (the extra read is one word, also for MOVEM.L) and to a mask with no registers. If that word belongs to a device register whose read has a side effect, the side effect happens. The Motorola manual's MOVEM pages describe the transfer order and the address register update but not this read.

## Sources

- *Programmer's Reference Manual (includes CPU32 instructions), M68000PM/AD* (Rev. 1, Motorola), printed p.4-128 to p.4-130, MOVEM (PDF 232 to 234). Inventory: `Motorola_68000_Programmer's_Reference_Manual.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), MOVEM.w.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/MOVEM.w.json.bin). In all 653 memory-to-register vectors without an address error and with a data-space source (the PC-relative forms are not counted), the data reads number one more than the registers in the mask, and the last read is at the word after the last register's word.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), MOVEM.l.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/MOVEM.l.json.bin). In all 626 such vectors, two word reads per register are followed by one extra word read at the next address.
- Emulator: [Genesis Plus GX, m68k_op_movem_16_er_ai](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L15310-L15329). After the register loop, a word is read at the next address and not used; every memory-to-register MOVEM handler in this file does the same.
- Emulator: [BlastEm, generated 68000 core, MOVEM memory to registers](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k.cpu#L3071-L3112). After the per-register loads, a word read is made at the address that follows them.
- Emulator: [BlastEm, x86 JIT core, MOVEM](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k_core.c#L603-L612). The JIT-translated form also ends with one word read after the register loads.

## Notes

The test vectors were generated with MAME's microcoded 68000 core, so they count as one emulator. MAME, Genesis Plus GX and BlastEm (both of its cores) agree.

No public test ROM with a recorded hardware result checks the extra read on a Mega Drive. A MOVEM.W whose list ends just before a read-sensitive port would show it.

---
id: "cpu-68000-negx-flags"
title: "NEGX condition codes"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# NEGX condition codes

NEGX computes 0 minus the destination minus the X flag and stores the result in the destination (byte, word or long). N is the result's sign bit. Z is cleared when the result is nonzero and otherwise left as it was, so a chain of multi-precision operations accumulates Z; software normally sets Z first. V is set on signed overflow and C on a borrow. X is set equal to C. The flag table gives V as (destination MSB AND result MSB) and C as (destination MSB OR result MSB), which with the X term means C and X are set whenever the destination plus X is nonzero.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.128 (PDF 148). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.
- *Programmer's Reference Manual (includes CPU32 instructions), M68000PM/AD* (Rev. 1, Motorola), printed p.4-145 (PDF 249); printed p.3-18, flag computation table (PDF 89). Inventory: `Motorola_68000_Programmer's_Reference_Manual.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), NEGX.b.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/NEGX.b.json.bin). In 381 data-register vectors the final flags equal the manual's formulas (N from the result, V as destination MSB AND result MSB, C and X as destination MSB OR result MSB, Z cleared only when the result is nonzero).
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), NEGX.w.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/NEGX.w.json.bin). 393 of 393 data-register vectors match the same formulas.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), NEGX.l.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/NEGX.l.json.bin). 391 of 391 data-register vectors match the same formulas.
- Emulator: [Genesis Plus GX, m68k_op_negx_8_d](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L16757-L16769). Z is accumulated (cleared only on a nonzero result), V is destination AND result, C and X come from the carry of the subtraction.

## Notes

The two manuals agree. The flag table in Rev. 1 is the more compact statement of V and C.

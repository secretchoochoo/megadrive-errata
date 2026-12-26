---
id: "cpu-68000-move-byte-to-an-illegal"
title: "No byte-size MOVE to an address register; destination excludes An"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# No byte-size MOVE to an address register; destination excludes An

The MOVE destination field accepts only data-alterable modes, which exclude An, and MOVEA, the form that writes an address register, has only word and long sizes. So a byte-size move with an address register destination has no legal encoding on the MC68000. The same exclusion applies to the other data-alterable-only destinations such as CLR, NEG, NEGX and NOT, which do not accept An.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.107-108, MOVE (PDF 127-128); printed p.115, MOVEA (PDF 135). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.
- *Programmer's Reference Manual (includes CPU32 instructions), M68000PM/AD* (Rev. 1, Motorola), printed p.4-119, MOVEA (PDF 223). Inventory: `Motorola_68000_Programmer's_Reference_Manual.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, opcode table for MOVE.B with destination A0](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68ki_instruction_jump_table.h#L523-L530). Opcodes $1040 to $107F map to the illegal instruction handler; every MOVE.B opcode with destination mode 1, and every CLR, NEG, NEGX and NOT opcode with an An operand, does the same.
- Emulator: [BlastEm, MOVE decoder](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/68kinst.c#L721-L737). A byte-size MOVE with an address register destination (or source) decodes as invalid.
- Emulator: [BlastEm, generated core MOVEA pattern](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k.cpu#L2023-L2027). The MOVEA encoding is marked invalid for the byte size field.

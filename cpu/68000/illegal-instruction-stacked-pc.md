---
id: "cpu-68000-illegal-instruction-stacked-pc"
title: "Value of the stacked PC for an illegal instruction exception"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# Value of the stacked PC for an illegal instruction exception

The manuals do not state precisely which address is stacked for an illegal instruction or line-A/line-F exception. The general text says the stacked PC usually points at the next unexecuted instruction, and the privilege violation text says it is the address of the first word of the offending instruction. The illegal-instruction section says only that the group 2 frame is pushed. A hardware measurement or a cycle-accurate reference is needed to settle this.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.39 (PDF 59), p.40 (PDF 60), p.43 (PDF 63). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), ILLEGAL_LINEA.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/ILLEGAL_LINEA.json.bin). In all 2,500 line-A vectors the stacked PC is the address of the offending opcode word itself (offset 0).
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), ILLEGAL_LINEF.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/ILLEGAL_LINEF.json.bin). Same for line-F: stacked PC equals the opcode address in 2,500 of 2,500 vectors.
- Emulator: [Genesis Plus GX, A-line, F-line and illegal-instruction exceptions](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L1318-L1349). All three routines stack REG_PC minus 2, the address of the opcode word (REG_PC has already moved past it).

## Notes

Not a contradiction: the manual is silent or generic here.

Emulator evidence settles line-A and line-F: both stack the address of the offending opcode word, which matches the privilege-violation wording above rather than the generic next-instruction wording. The $4AFC illegal opcode is covered by Genesis Plus GX only (same behaviour); the test suite has no vectors for it.

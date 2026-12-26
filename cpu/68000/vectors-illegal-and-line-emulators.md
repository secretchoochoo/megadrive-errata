---
id: "cpu-68000-vectors-illegal-and-line-emulators"
title: "Vector numbers for illegal instruction, line 1010 and line 1111"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# Vector numbers for illegal instruction, line 1010 and line 1111

The illegal instruction exception uses vector 4 (address $10). Opcodes whose top four bits are 1010 use vector 10 (address $28) and those whose top four bits are 1111 use vector 11 (address $2C). The opcode word $4AFC is a defined illegal instruction that always takes vector 4.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.37, Table 4-2 (PDF 57); printed p.42, section 4.4.6 (PDF 62). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.
- *Programmer's Reference Manual (includes CPU32 instructions), M68000PM/AD* (Rev. 1, Motorola), printed p.4-107, ILLEGAL (PDF 211). Inventory: `Motorola_68000_Programmer's_Reference_Manual.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), ILLEGAL_LINEA.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/ILLEGAL_LINEA.json.bin). In 2,500 vectors the vector word is read from address $28 (vector 10).
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), ILLEGAL_LINEF.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/ILLEGAL_LINEF.json.bin). In 2,500 vectors the vector word is read from address $2C (vector 11).
- Emulator: [Genesis Plus GX, exception vector constants](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L27-L34). Defines illegal instruction as 4, line-A as 10 and line-F as 11. Vector 4 and the $4AFC opcode are covered by this emulator only.

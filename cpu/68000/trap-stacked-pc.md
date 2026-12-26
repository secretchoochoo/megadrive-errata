---
id: "cpu-68000-trap-stacked-pc"
title: "TRAP stacks the address of the following instruction"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# TRAP stacks the address of the following instruction

For TRAP and the other instruction-generated traps the stacked PC is the address of the instruction after the trapping one, and the stacked SR is the copy taken before S was set and T cleared. The vector number is formed from the instruction itself for TRAP #n.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.42, section 4.4.5 (PDF 62). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), TRAP.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/TRAP.json.bin). In all 2,500 vectors the stacked PC is the address of the TRAP opcode plus 2, the following instruction.
- Emulator: [Genesis Plus GX, m68ki_exception_trapN](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L1270-L1274). Stacks REG_PC, which already points past the opcode word.

---
id: "cpu-68000-rtr-restores-ccr-then-pc"
title: "RTR pops the condition codes, then the program counter"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# RTR pops the condition codes, then the program counter

RTR pulls a word from the stack into the condition code register, then a long word into the program counter. Only the user (CCR) byte of the status register is replaced; the system byte is unaffected. The previous CCR and PC are discarded.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.146 (PDF 166). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.
- *Programmer's Reference Manual (includes CPU32 instructions), M68000PM/AD* (Rev. 1, Motorola), printed p.4-168 (PDF 272). Inventory: `Motorola_68000_Programmer's_Reference_Manual.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), RTR.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/RTR.json.bin). In 1,285 vectors without an address error the final status register keeps its system byte and takes its low five bits from the popped word, and the final PC comes from the popped long word.
- Emulator: [Genesis Plus GX, m68k_op_rtr_32](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L19934-L19937). Pulls a word into the condition codes, then a long word into the PC.

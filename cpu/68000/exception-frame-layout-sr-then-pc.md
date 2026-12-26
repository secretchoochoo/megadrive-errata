---
id: "cpu-68000-exception-frame-layout-sr-then-pc"
title: "MC68000 group 1 and 2 exception frame is 6 bytes: SR, then PC"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# MC68000 group 1 and 2 exception frame is 6 bytes: SR, then PC

For interrupts, traps, illegal instructions, privilege violations and trace on the MC68000, only the status register and program counter are stacked. The status register sits at the lowest address (the new stack pointer), followed by the PC high word and then the PC low word, so the frame is 6 bytes. No format or vector-offset word exists on this CPU; that is MC68010 only.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.39, section 4.3.4 and Figure 4-5 (PDF 59). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), TRAP.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/TRAP.json.bin). In 2,500 vectors the final supervisor stack pointer is 6 bytes lower, with the status register word at the new stack pointer and the 32-bit PC at the next 4 bytes.
- Emulator: [Genesis Plus GX, m68ki_stack_frame_3word](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L1231-L1234). Pushes the PC long word first and the status register word second, which leaves SR at the lowest address.

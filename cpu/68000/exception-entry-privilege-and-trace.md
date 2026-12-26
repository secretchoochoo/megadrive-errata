---
id: "cpu-68000-exception-entry-privilege-and-trace"
title: "Exception entry sets supervisor state and clears trace"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# Exception entry sets supervisor state and clears trace

At the start of exception processing the processor keeps an internal copy of the status register, sets the S bit (so stacking uses the supervisor stack pointer) and clears the T bit, so the handler is not traced. Interrupt and reset exceptions also update the interrupt priority mask. The saved copy of the status register, not the modified one, is what gets stacked.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.40, section 4.3.5 (PDF 60); printed p.35, section 4.2.3 (PDF 55). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), TRAP.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/TRAP.json.bin). In 2,500 vectors the stacked status register equals the initial one, the final status register has S set and T clear.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), ILLEGAL_LINEA.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/ILLEGAL_LINEA.json.bin). Same result for line-A exceptions: stacked SR equals initial, S set, T clear (2,500 of 2,500).
- Emulator: [Genesis Plus GX, m68ki_init_exception](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L1215-L1227). Saves the old status register, clears the trace flag and enters supervisor mode; the saved copy is what the frame routines push.

---
id: "cpu-68000-illegal-instruction-exception-cycles"
title: "Illegal instruction exception processing takes 34 clock periods"
area: "68000"
evidence: "emulator"
agreement: "manual-wrong"
---

# Illegal instruction exception processing takes 34 clock periods

Entering the illegal instruction exception, including stacking, the vector fetch and fetching the first two words of the handler, is listed as 34 clock periods (4 reads, 3 writes). Privilege violation and trace are also 34, TRAPV is 34, divide by zero is 42 and a TRAP instruction is 38.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.195, Table D-14 (PDF 215). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), TRAP.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/TRAP.json.bin). All 2,500 TRAP vectors take 34 clock periods; Table D-14 lists 38.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), ILLEGAL_LINEA.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/ILLEGAL_LINEA.json.bin). All 2,500 line-A vectors take 34 clock periods, matching the table's illegal instruction figure.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), TRAPV.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/TRAPV.json.bin). The 1,250 vectors that take the TRAPV exception run 34 clock periods, matching the table.
- Emulator: [Genesis Plus GX, exception cycle table (TRAP #0 to #15)](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L626-L641). Sets 34 clock periods for every TRAP vector; the comment on TRAP #0 says the value was changed from 38.
- Emulator: [Genesis Plus GX, exception cycle table (illegal instruction, TRAPV, privilege violation, trace)](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L598-L603). Gives 34 for illegal instruction, TRAPV, privilege violation and trace, and 38 for divide by zero and CHK, where Table D-14 lists 42 and 44.

## Notes

Assumes 4-clock bus cycles with no wait states.

Table D-14 lists the TRAP instruction at 38 clock periods. Two emulators (MAME's microcoded core, via the test vectors, and Genesis Plus GX) both use 34, so the 38 figure is treated as a manual error. The other figures in the paragraph above agree with the emulators, apart from divide by zero (42) and CHK (44): Genesis Plus GX uses 38 for both, but no pinned test here covers them, so those two are unconfirmed.

---
id: "cpu-68000-jsr-jmp-cycles-by-mode"
title: "JSR and JMP timing by addressing mode"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# JSR and JMP timing by addressing mode

JMP takes 8 clock periods for (An), 10 for d16(An), 14 for d8(An,Xn), 10 for absolute short, 12 for absolute long, 10 for d16(PC) and 14 for d8(PC,Xn). JSR takes 16, 18, 22, 18, 20, 18 and 22 clock periods for the same modes in the same order.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.193, Table D-10 (PDF 213). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), JMP.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/JMP.json.bin). Excluding address-error cases, the vectors give 8, 10, 14, 10, 12, 10, 14 clock periods for (An), d16(An), d8(An,Xn), absolute short, absolute long, d16(PC), d8(PC,Xn), as in the note.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), JSR.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/JSR.json.bin). Excluding address-error cases, the vectors give 16, 18, 22, 18, 20, 18, 22 for the same modes, as in the note.
- Emulator: [Genesis Plus GX, JSR and JMP opcode table rows](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L25096-L25101). Cycle column: JSR 16, 18, 22 and JMP 8, 10, 14 for (An), d16(An), d8(An,Xn).
- Emulator: [Genesis Plus GX, JSR and JMP opcode table rows (absolute and PC-relative)](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L25465-L25472). Cycle column: JSR 18, 20, 18, 22 and JMP 10, 12, 10, 14 for the remaining modes.
- Emulator (dissenting): [BlastEm, generated core JSR and JMP](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k.cpu#L2906-L2943). Computes the target with an address routine that reads each extension word as a separate 4-clock bus access, then adds 4 clocks and a prefetch (and the two return-address writes for JSR). That gives JSR 16, 20, 22, 20, 24, 20, 22 and JMP 8, 12, 14, 12, 16, 12, 14 for (An), d16(An), d8(An,Xn), absolute short, absolute long, d16(PC), d8(PC,Xn): 2 more than the manual for one extension word without an index, 4 more for absolute long.

## Notes

Assumes 4-clock bus cycles. Emulators that charge a separate prefetch for each extension word can differ from these figures.

BlastEm's generated 68000 core, which its Makefile selects on hosts other than x86 ([build selection](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/Makefile#L247-L256)), disagrees with the manual, the vectors and Genesis Plus GX for the modes with a displacement or absolute address and no index, as listed under Evidence. Its address routine ([m68k_calc_ea](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k.cpu#L2681-L2735)) reads each extension word as a bus access of its own. Its x86 core charges per-mode counts that match the manual's JMP figures ([x86 core JMP and JSR](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k_core.c#L214-L281)). Two accurate sources agree with the manual, so the grade stands, and the dissent is recorded here rather than hidden.

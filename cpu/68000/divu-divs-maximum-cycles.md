---
id: "cpu-68000-divu-divs-maximum-cycles"
title: "DIVU and DIVS timing"
area: "68000"
evidence: "emulator"
agreement: "manual-wrong"
---

# DIVU and DIVS timing

The manual (Programmer's Reference Manual p.189, Table D-4) lists DIVU as 140 clock periods and DIVS as 158, plus the source effective-address time, and says the divide algorithm gives less than 10 percent difference between the best and worst cases. The time in fact depends strongly on the operands. With a data-register source and no overflow, DIVU takes 76 to 136 clock periods and DIVS 122 to 156, so the spread is far wider than 10 percent and the manual's 140 and 158 are never reached by the divide itself. An overflow ends the instruction early: 10 clock periods for DIVU, and 16 (non-negative dividend) or 18 (negative dividend) for DIVS when the overflow is visible from the dividend's high word.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.189, Table D-4 (PDF 209), with its note on divide timing. Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), DIVU.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/DIVU.json.bin). Of 2,500 random vectors, 371 have a data-register source. The 184 that do not overflow take 88 to 132 clock periods, a spread of a third; all 187 overflows take 10. The longest vector in the file is 140 including the source effective-address time (an indexed source).
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), DIVS.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/DIVS.json.bin). Of 372 vectors with a data-register source, the 78 that do not overflow take 126 to 148 clock periods; the 195 overflows caught from the dividend's high word take 16 (96 vectors, non-negative dividend) or 18 (99, negative dividend); the other 99 overflow only after the full division and take 126 to 146. The longest vector in the file is 158 including the effective-address time.
- Emulator: [Genesis Plus GX, UseDivuCycles](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L11-L48). Models DIVU as 76 clock periods plus 2 or 4 for each of 15 quotient steps, depending on the partial remainder, so a register-source DIVU takes 76 to 136. A dividend smaller than the divisor (quotient 0) gives the 136 maximum.
- Emulator: [Genesis Plus GX, UseDivsCycles](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L50-L91). Models DIVS with sign-dependent terms and 2 clock periods for each zero among the upper 15 bits of the absolute quotient; without overflow a register-source DIVS takes 122 to 156, and a negative dividend with a positive divisor and a quotient of 0 or -1 gives the 156 maximum. An overflow seen from the dividend's high word costs 16, or 18 with a negative dividend.
- Emulator: [Genesis Plus GX, m68k_op_divu_16_d](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L8207-L8234). A DIVU overflow costs 10 clock periods and skips the quotient-step count.

## Notes

The two models agree cycle for cycle: the Genesis Plus GX counts equal the vectors' lengths in all 371 DIVU and all 372 DIVS vectors with a data-register source, overflows included (the files hold no divide-by-zero case with a register source). The vectors' own register-source maxima, 132 and 148, are the largest values in a random sample; the 136 and 156 maxima come from the Genesis Plus GX model, whose operands for them (a zero quotient for DIVU, a zero or minus-one quotient from a negative dividend for DIVS) the sample does not contain. Either way the divide alone stays 4 (DIVU) and 2 (DIVS) clock periods under the manual's figures, so they work as ceilings, but the 10 percent claim is contradicted: even the sampled vectors spread from 88 to 132 for DIVU and from 126 to 148 for DIVS.

Flags on overflow are covered by [DIVU and DIVS flags on overflow and divide by zero](div-overflow-and-zero-flags.md).

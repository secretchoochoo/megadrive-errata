---
id: "cpu-68000-bcd-invalid-operand-results"
title: "ABCD, SBCD and NBCD with invalid BCD digits"
area: "68000"
evidence: "test-rom"
agreement: "consistent"
---

# ABCD, SBCD and NBCD with invalid BCD digits

The manuals list N and V as undefined for ABCD, SBCD and NBCD, and give Z as cleared when the result is nonzero and otherwise unchanged. They do not say what the result byte or the C flag should be when an operand contains a non-decimal nibble, so behaviour on such inputs is not specified here.

## Sources

- *Programmer's Reference Manual (includes CPU32 instructions), M68000PM/AD* (Rev. 1, Motorola), printed p.4-2 (PDF 106); printed p.3-18 (PDF 89). Inventory: `Motorola_68000_Programmer's_Reference_Manual.pdf`.
- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.51 (PDF 71), Table A-1. Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), ABCD.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/ABCD.json.bin). 1,040 register-to-register vectors have a non-decimal nibble in an operand. The Genesis Plus GX ABCD routine gives the same result byte, C, X, N and V in all of them.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), SBCD.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/SBCD.json.bin). 1,018 register-to-register vectors with a non-decimal nibble; the Genesis Plus GX SBCD routine matches all of them on the result byte and all five flags checked.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), NBCD.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/NBCD.json.bin). 251 data-register vectors with a non-decimal nibble; the Genesis Plus GX NBCD routine matches all of them.
- Emulator: [Genesis Plus GX, ABCD register form](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L147-L172). Adds the low nibbles and X, adds 6 if the low sum exceeds 9, then adds the high nibbles and subtracts $A0 with carry when the total exceeds $9F; it applies no digit validity check.
- Emulator: [Genesis Plus GX, SBCD register form](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L19947-L19978). The subtraction counterpart, with the same nibble-wise correction and no validity check.
- Emulator: [Genesis Plus GX, NBCD data-register form](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L16030-L16061). Negates with X and adds a $9A correction, again with no validity check.
- Test ROM: [68k-bcd-verifier (flamewing), exhaustive ABCD, SBCD and NBCD loops](https://github.com/flamewing/68k-bcd-verifier/blob/39a01be528b0744302bf1dc9b3463fc22a3fc45f/test-bcd.asm#L45-L91). Runs ABCD and SBCD on every pair of byte operands and NBCD on every byte, each with the four combinations of X and Z set or clear (register forms), and compares the result byte and all five flags with a reference table. The author reports that real hardware passes every case.
- Test ROM result: [68k-bcd-verifier README, hardware statement](https://github.com/flamewing/68k-bcd-verifier/blob/39a01be528b0744302bf1dc9b3463fc22a3fc45f/README.md#L5-L10). The README states that a Model 1 and a Model 3 VA2 Genesis pass all cases. Covers: exhaustive ABCD, SBCD and NBCD loops.

## Notes

The listed flag rules are covered by other notes.

The manuals leave invalid digits unspecified, and two independent models (MAME's microcoded core, through the vectors, and Genesis Plus GX) produce the same deterministic result for them: the decimal adjust is applied nibble by nibble whatever the digit values, so the result byte and C follow from that arithmetic. The comparison covered the register forms only; the memory forms (-(Ay),-(Ax)) use the same arithmetic in Genesis Plus GX but were not checked against the vectors here.

The test ROM result is the author's statement that a Model 1 and a Model 3 VA2 Genesis pass all cases and that the reference data came from a Model 1 ([68k-bcd-verifier README](https://github.com/flamewing/68k-bcd-verifier/blob/39a01be528b0744302bf1dc9b3463fc22a3fc45f/README.md#L5-L10)). The same README lists Genesis Plus GX among the emulators that pass. The reference model ([bcd-emul.cc](https://github.com/flamewing/68k-bcd-verifier/blob/39a01be528b0744302bf1dc9b3463fc22a3fc45f/bcd-emul.cc#L52-L130)) clears Z on a nonzero result and otherwise leaves it unchanged, as the manuals describe, and gives defined values for N and V, which the manuals leave undefined.

---
id: "cpu-68000-div-overflow-and-zero-flags"
title: "DIVU and DIVS flags on overflow and divide by zero"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# DIVU and DIVS flags on overflow and divide by zero

On overflow V is set, C is cleared and the destination is left unchanged. N and Z are undefined when an overflow occurs. Division by zero takes the divide-by-zero trap, and in Rev. 1 N, Z and V are also listed as undefined in that case. X is never affected.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.92 (PDF 112). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.
- *Programmer's Reference Manual (includes CPU32 instructions), M68000PM/AD* (Rev. 1, Motorola), printed p.4-96 (PDF 200). Inventory: `Motorola_68000_Programmer's_Reference_Manual.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), DIVU.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/DIVU.json.bin). 187 of 2,500 DIVU vectors with a data-register divisor overflow; in all of them V is set, C is cleared and the destination is unchanged. N and Z are not constrained by the manual.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), DIVS.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/DIVS.json.bin). 195 signed overflow cases with a data-register divisor give the same result: V set, C cleared, destination unchanged.
- Emulator: [Genesis Plus GX, m68k_op_divu_16_d](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L8207-L8234). Overflow sets V, clears C and leaves the destination alone; divide by zero clears C and takes the zero-divide exception. The routine also sets N on overflow, which the manual lists as undefined.

## Notes

Because N and Z are undefined, an implementation that sets them to any value on overflow is within the specification.

Genesis Plus GX sets N on overflow (its comment ties this to a Genesis game); the manual lists N as undefined there, so either value is within the specification.

An overflow also ends the instruction early (10 clock periods for DIVU, 16 or 18 for DIVS when caught from the dividend's high word); the timing is in [DIVU and DIVS timing](divu-divs-maximum-cycles.md).

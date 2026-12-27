---
id: "cpu-68000-div-overflow-and-zero-flags"
title: "DIVU and DIVS flags on overflow and divide by zero"
area: "68000"
evidence: "emulator"
agreement: "conflict"
---

# DIVU and DIVS flags on overflow and divide by zero

On overflow V is set, C is cleared and the destination is left unchanged. N and Z are undefined when an overflow occurs. Division by zero takes the divide-by-zero trap, and in Rev. 1 N, Z and V are also listed as undefined in that case. X is never affected. The manual's "C always cleared" line does not say whether that holds when the divide-by-zero trap is taken, and emulators split on it (see Notes).

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.92 (PDF 112). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.
- *Programmer's Reference Manual (includes CPU32 instructions), M68000PM/AD* (Rev. 1, Motorola), printed p.4-96 (PDF 200). Inventory: `Motorola_68000_Programmer's_Reference_Manual.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), DIVU.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/DIVU.json.bin). 187 of 2,500 DIVU vectors with a data-register divisor overflow; in all of them V is set, C is cleared and the destination is unchanged. N and Z are not constrained by the manual.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), DIVS.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/DIVS.json.bin). 195 signed overflow cases with a data-register divisor give the same result: V set, C cleared, destination unchanged.
- Emulator: [Genesis Plus GX, m68k_op_divu_16_d](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L8207-L8234). Overflow sets V, clears C and leaves the destination alone; divide by zero clears C and takes the zero-divide exception. The routine also sets N on overflow, which the manual lists as undefined.
- Emulator: [Moira, execDivWord](https://github.com/dirkwhoffmann/Moira/blob/a029fe02f748ada12db04375f336a6c195825e0f/Moira/MoiraExec_cpp.h#L4488-L4512). On a zero divisor it sets C to 0 (for DIVS through its move-flags helper, for DIVU directly), sets V to 0 and sets N and Z from the dividend (DIVU) or to N clear, Z set (DIVS), then takes the zero-divide exception. Together with the helpers at lines 1283-1331 of the same pinned commit's Moira/MoiraALU_cpp.h, this is the 68000-core path; no MAME branch applies here.
- Emulator: [ares, instructionDIVU](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/m68000/instructions.cpp#L515-L521). On a zero divisor the routine idles, prefetches and takes the exception without writing any flag, so C keeps its earlier value. DIVS (same file, lines 437-443) does the same.
- Emulator: [BlastEm, divu and divs in m68k.cpu](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k.cpu#L1235-L1238). On a zero source it clears N, Z and V only and traps to vector 5, so C and X keep their earlier values. The divs entry, lines 1253-1256, is identical. The flag-update syntax names only the listed flags, per the pinned cpu_dsl.py lines 2371-2391.

## Notes

SingleStepTests: the pinned DIVU and DIVS files (2,500 vectors each) contain no zero-divisor vectors. None has a data-register divisor of zero, and none of the exception-frame cases stacks a 6-byte group-1 frame; the only 14-byte frames are address errors. So the vectors say nothing about C, N, Z or V on divide by zero.

Divide by zero and C: Genesis Plus GX and Moira clear C before the trap; ares and BlastEm leave it as it was. The manual's "C always cleared" is the only wording, and it is not specific to the trap. The sources disagree and nothing found settles it, so the note is `conflict` for this point. The overflow facts above are unaffected. N, Z and V on a zero divisor are listed as undefined in Rev. 1, and the same four emulators also differ there (GPGX leaves them, BlastEm clears them, Moira derives N and Z from the dividend, ares leaves them).

Because N and Z are undefined, an implementation that sets them to any value on overflow is within the specification.

Genesis Plus GX sets N on overflow (its comment ties this to a Genesis game); the manual lists N as undefined there, so either value is within the specification.

An overflow also ends the instruction early (10 clock periods for DIVU, 16 or 18 for DIVS when caught from the dividend's high word); the timing is in [DIVU and DIVS timing](divu-divs-maximum-cycles.md).

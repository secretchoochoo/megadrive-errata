---
id: "cpu-68000-move-from-sr-cycles"
title: "MOVE from SR timing: register 6, memory 8 plus effective address"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# MOVE from SR timing: register 6, memory 8 plus effective address

MOVE from SR to a data register takes 6 clock periods (1 read). To memory it takes 8 clock periods (1 read, 1 write) plus the effective-address time, so a predecrement destination (6 extra for a word) comes to 14.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.194, Table D-12 (PDF 214); printed p.187, Table D-1 (PDF 207). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), MOVEfromSR.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/MOVEfromSR.json.bin). Excluding address-error cases the vectors give 6 for Dn, 12 for (An) and (An)+, 14 for -(An), 16 for d16(An) and absolute short, 18 for d8(An,Xn), 20 for absolute long.
- Emulator: [Genesis Plus GX, MOVE from SR opcode table rows](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L24968-L24973). Cycle column 6, 12, 12, 14, 16, 18 for Dn, (An), (An)+, -(An), d16(An), d8(An,Xn).
- Emulator (dissenting): [BlastEm, generated core MOVE from SR](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k.cpu#L2069-L2087). Charges a read of the destination operand, 4 internal clocks, the write and a prefetch, each bus access 4 clocks. That gives 6 for Dn, as the manual does, but 4 more than the manual for every memory form: 16 for (An), 18 for -(An), 24 for absolute long.

## Notes

On the MC68000 MOVE from SR is not a privileged instruction; it became privileged on the MC68010 (fourth edition printed p.112-113, PDF 132-133; Rev. 1 printed p.4-125, PDF 229).

BlastEm's generated 68000 core, which its Makefile selects on hosts other than x86 ([build selection](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/Makefile#L247-L256)), disagrees with the manual, the vectors and Genesis Plus GX: it charges 4 more clock periods for MOVE from SR to memory, 18 rather than 14 for -(An). Two accurate sources agree with the manual, so the grade stands, and the dissent is recorded here rather than hidden. The generated core charges 4 clocks per bus access ([read and write costs](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k_util.c#L26-L28)).

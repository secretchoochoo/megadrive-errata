---
id: "cpu-68000-rtr-cycle-count"
title: "RTR takes 20 clock periods"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# RTR takes 20 clock periods

On the MC68000 RTR is listed at 20 clock periods, made of 5 bus reads and no writes, assuming 4-clock memory cycles with no wait states.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.194, Table D-12 (PDF 214). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), RTR.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/RTR.json.bin). 1,285 of 2,500 vectors run without an address error and every one takes 20 clock periods.
- Emulator: [Genesis Plus GX, RTR opcode table row](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L25464). Cycle column 20.

## Notes

Rev. 1 has no per-instruction timing tables, so only the fourth edition is cited.

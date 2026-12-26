---
id: "cpu-68000-interrupt-entry-cycles-44"
title: "Interrupt exception processing takes 44 clock periods"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# Interrupt exception processing takes 44 clock periods

Interrupt exception processing is listed at 44 clock periods (5 reads, 3 writes), assuming the interrupt acknowledge cycle takes 4 clock periods. The figure covers stacking, the vector fetch and the first two handler instruction words.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.195, Table D-14 (PDF 215). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, autovector interrupt timing](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L1384-L1431). The comment gives 44 clock periods plus a wait that depends on the alignment with the E clock; the table charges 50 to 59 in total, that is 44 plus 6 to 15.
- Emulator: [BlastEm, x86 core interrupt entry](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k_core_x86.c#L3159-L3208). Charges 6 internal clocks, the SR write, a 4-clock acknowledge, 4 idle clocks, two PC writes, two vector reads and 10 more for two prefetches and idle time: 44 clock periods with 4-clock bus cycles.
- Emulator: [BlastEm, Mega Drive interrupt acknowledge](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L1005-L1012). The console answers with VPA, so 5 to 14 clocks are added on top of the core's 4-clock acknowledge; the comment says measurements suggest 9 to 18 for the acknowledge.

## Notes

A system that answers the acknowledge with an autovector (VPA) and waits for the E clock takes longer than 4 clocks for the acknowledge, and these manuals give no figure for that wait. Both emulators use 44 as the base and add a variable wait on top for the Mega Drive, which answers every interrupt with VPA: 6 to 15 clocks in Genesis Plus GX, 5 to 14 in BlastEm.

The Genesis Plus GX exception table also lists 44 for the seven autovector levels (m68kcpu.h lines 619 to 625), but the interrupt routine charges the table above instead. BlastEm's generated interpreter core (`m68k.cpu`, `m68k_interrupt`) charges fewer clocks in its interrupt routine than its x86 core; the figure cited here is the x86 core's.

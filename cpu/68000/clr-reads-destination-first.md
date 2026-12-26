---
id: "cpu-68000-clr-reads-destination-first"
title: "CLR to memory reads the destination before clearing it"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# CLR to memory reads the destination before clearing it

On the MC68000, CLR with a memory destination performs a read bus cycle at the destination address before the write of zero, for byte, word and long sizes (a long clear reads both words before writing them). The read is a real bus cycle, so a CLR aimed at a device register whose read has a side effect triggers that side effect as well as the write. The Motorola manual states the read in a note on the CLR page; the instruction's description and operation line mention only the write.

## Sources

- *Programmer's Reference Manual (includes CPU32 instructions), M68000PM/AD* (Rev. 1, Motorola), printed p.4-73 to p.4-74, CLR, with the note on p.4-74 (PDF 177 to 178). Inventory: `Motorola_68000_Programmer's_Reference_Manual.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), CLR.b.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/CLR.b.json.bin). In all 2,099 vectors with a memory destination, the bus log has a data read at the destination address before the write.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), CLR.w.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/CLR.w.json.bin). The same holds in all 1,098 memory-destination vectors without an address error: one data read at the destination, then one write there.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), CLR.l.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/CLR.l.json.bin). In all 1,130 memory-destination vectors without an address error, two data reads come before the two writes, each write at an address already read.
- Emulator: [BlastEm, generated 68000 core, CLR](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k.cpu#L2126-L2145). CLR fetches its destination operand through the same routine as the read-modify-write instructions before storing zero.
- Emulator: [BlastEm, generated 68000 core, memory operand fetch](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k.cpu#L237-L258). A memory destination is read with a byte, word or long bus read when it is fetched.

## Notes

The test vectors were generated with MAME's microcoded 68000 core (per the [SingleStepTests README](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/README.md#L2)), so they count as one emulator, not as a hardware capture. Genesis Plus GX does not model the read: its CLR handlers write zero without one ([m68k_op_clr_16_ai](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L5954-L5962)). BlastEm's x86 JIT core, like its generated core, reads a memory destination before operating on it ([translate_m68k_op](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k_core_x86.c#L433-L436)). The omission is a simplification rather than a reading of the hardware, but code that clears a read-sensitive register behaves differently on Genesis Plus GX.

No public test ROM with a recorded hardware result checks this on a Mega Drive. A CLR.W aimed at a port whose read changes state, with the state checked afterwards, would show it.

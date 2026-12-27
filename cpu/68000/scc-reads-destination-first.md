---
id: "cpu-68000-scc-reads-destination-first"
title: "Scc to memory reads the destination byte before writing it"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# Scc to memory reads the destination byte before writing it

On the MC68000, Scc with a memory destination performs a read bus cycle at the destination address before it writes the result byte, whether the condition is true or false. The read is a real bus cycle, so an Scc aimed at a device register whose read has a side effect triggers that side effect as well as the write. Both manuals state the read in a note on the Scc page; the operation line and the description mention only the write. The timing table agrees: a memory destination counts 2 reads and 1 write, the same as CLR.B, and the time is the same for a true and a false condition.

## Sources

- *Programmer's Reference Manual (includes CPU32 instructions), M68000PM/AD* (Rev. 1, Motorola), printed p.4-173, Scc, in the note on the page (PDF 277). Inventory: `Motorola_68000_Programmer's_Reference_Manual.pdf`.
- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.149, Scc, note 1 (PDF 169); printed p.201, Table E-7, Scc rows (PDF 221). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), Scc.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/Scc.json.bin). In all 2,096 vectors with a memory destination, the bus log has one data read at the destination address, then one write to the same address; the 404 data-register vectors have no data read. For (An) the vectors take 12 clock periods under every one of the 16 conditions.
- Emulator: [ares, M68000 Scc instruction](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/m68000/instructions.cpp#L1189-L1196). The handler reads the destination byte, prefetches, then writes zero or all ones depending on the condition.
- Emulator: [Moira, 68000 Scc to memory](https://github.com/dirkwhoffmann/Moira/blob/a029fe02f748ada12db04375f336a6c195825e0f/Moira/MoiraExec_cpp.h#L5370-L5376). The 68000 path fetches the destination operand with the read-operand routine, then writes the result byte.
- Emulator: [BlastEm, generated 68000 core, Scc](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k.cpu#L3247-L3257). Scc fetches its destination operand through the same routine CLR uses, which reads a memory destination, then saves the result byte.
- Emulator (dissenting): [Genesis Plus GX, Scc handlers](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kops.h#L20179-L20182). The false-condition handler for (An) writes zero without a read.

## Notes

The test vectors were generated with MAME's microcoded 68000 core (per the [SingleStepTests README](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/README.md#L2)), so they count as one emulator, not as a hardware capture. ares and BlastEm are written independently of them (BlastEm's memory operand fetch is the [routine cited for CLR](clr-reads-destination-first.md)). Moira's author also compares it against the MAME vectors, so its agreement counts for less as independent evidence; its [operand read routine](https://github.com/dirkwhoffmann/Moira/blob/a029fe02f748ada12db04375f336a6c195825e0f/Moira/MoiraDataflow_cpp.h#L284-L311) does read memory at the effective address.

Genesis Plus GX models the time (12 clock periods for (An)) but not the read, as with [CLR](clr-reads-destination-first.md). The omission is a simplification rather than a reading of the hardware, but code that applies Scc to a read-sensitive register behaves differently there.

In Table E-7 the memory column's false row reads 12(2/1) in the scanned page image; text extraction of the page garbles it. For a data register the table gives 8 for a false and 10 for a true condition.

No public test ROM with a recorded hardware result checks this on a Mega Drive. An Scc aimed at a port whose read changes state, with the state checked afterwards, would show it.

---
id: "cpu-68000-interrupt-sampling-after-sr-write"
title: "When a pending interrupt is taken after the mask is lowered"
area: "68000"
evidence: "test-rom"
agreement: "consistent"
---

# When a pending interrupt is taken after the mask is lowered

The manual says pending interrupts are detected between instruction executions and are taken when their level is higher than the current mask, with level 7 non-maskable. It does not say whether an interrupt that became takeable because an instruction lowered the mask is taken before the next instruction or one instruction later.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.41, section 4.4.2 (PDF 61). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, m68ki_set_sr](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L1199-L1209). Every status register write (MOVE to SR, ANDI to SR, RTE) checks for a takeable interrupt at once, so an interrupt unmasked by the write is taken before the next instruction.
- Emulator: [Genesis Plus GX, newly raised interrupt](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.c#L232-L253). An interrupt raised while the mask already allows it runs one more instruction first ("One instruction delay before interrupt").
- Emulator: [BlastEm, x86 core status register write](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k_core_x86.c#L2894-L2913). A status register write marks the pending state as an SR change.
- Emulator: [BlastEm, x86 core interrupt latency](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k_core_x86.c#L3139-L3156). A newly raised interrupt is latched and taken one instruction later ("implement 1 instruction latency"); when the pending state is an SR change the latch is skipped and the interrupt is taken at once.
- Emulator: [BlastEm, generated core m68k_interrupt](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/m68k.cpu#L174-L186). Has the same SR-change case, but nothing in `m68k.cpu` sets that marker, so an interrupt unmasked by a status register write goes through the same one-instruction latch as a newly raised one.
- Test ROM: [testpico (notaz), irq both umask](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1577-L1611). With a vertical and a horizontal interrupt pending and the mask at 7, a MOVE to SR that lowers the mask to 0 is followed directly by a read of the VDP status word. The test expects the vertical interrupt pending bit (status bit 7) to read 0 in that read, which holds only if the interrupt was taken before the read, and expects each handler to have run once.
- Test ROM: [testpico (notaz), MOVE to SR then read helper](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/asmtools.S#L112-L118). The helper is a `move.w d0,sr` followed at once by `move.w (a0),d0`, with no instruction between them.
- Test ROM: [testpico (notaz), irq ack v-h](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1613-L1652). Lowering the mask to 5 with a level 6 vertical interrupt pending gives the same result: the status read in the next instruction already shows the pending bit clear.
- Test ROM result: [jgenesis issue 482, hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483). testpico 30a5783 run on a Model 2 VA2 console: all Mega Drive tests passed except time z80 vdp and time z80 bank rom. Covers: irq both umask; MOVE to SR then read helper; irq ack v-h.

## Notes

The exact latency after a status register write is not specified by these manuals.

Genesis Plus GX and BlastEm's x86 core take an interrupt unmasked by a status register write before the next instruction, while keeping a one-instruction delay for an interrupt that arrives while already unmasked. BlastEm's generated interpreter core, which BlastEm builds on targets without the x86 core, takes it one instruction later. A test ROM result settles the point. testpico at commit 30a5783 passed every Mega Drive test except two Z80 timing tests on a Model 2 VA2 console (a 32X was attached; the ROM switches it off before the Mega Drive tests) according to the [hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483). On that console an interrupt unmasked by a status register write was taken before the next instruction, as Genesis Plus GX and BlastEm's x86 core model it; BlastEm's generated core differs. This rests on one console and one report.

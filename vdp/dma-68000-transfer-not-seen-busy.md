---
id: "vdp-dma-68000-transfer-not-seen-busy"
title: "The 68000 does not see DMA busy after its own memory-to-VRAM DMA"
area: "vdp"
evidence: "test-rom"
agreement: "consistent"
---

# The 68000 does not see DMA busy after its own memory-to-VRAM DMA

After the 68000 writes the command that starts a DMA from 68000 memory to VRAM, the first status read it makes already has bit 1 (DMA busy) clear. The 68000 is held off the bus while the transfer runs and resumes with the busy bit reading 0, so for this mode the busy bit is never seen set by the 68000 itself, unlike a VRAM fill or copy, which run while the 68000 continues and report busy until they end. The Technical Overview says the 68000 is stopped during a memory-to-VRAM DMA and lists bit 1 as DMA busy, without saying what the bit shows when the 68000 resumes. The test ROM listed below, run on a Model 2 VA2 console, shows bit 1 clear after memory-to-VRAM transfers of 1, 4 and 8 words; longer transfers and CRAM or VSRAM destinations are not covered by that run and rest on the two emulators, whose model covers every length and destination.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.19 (status register, bit 1); p.36 (memory to VRAM, the 68000 is stopped); p.37 (DMA set-up steps). Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Test ROM: [testpico (notaz), dma no busy](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L826-L850). Starts three 68000-to-VRAM DMAs of 1, 4 and 8 words, reads the status word immediately after each start command and expects bit 1 clear in all three reads.
- Test ROM result: [jgenesis issue 482, hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483). testpico 30a5783 run on a Model 2 VA2 console: all Mega Drive tests passed except time z80 vdp and time z80 bank rom. Covers: dma no busy.
- Emulator: [Genesis Plus GX, DMA start](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L714-L737). For a DMA from the 68000 bus the 68000 is made to wait until the DMA's end cycle, and the busy bit is set only for fill and copy, the modes during which the 68000 can read it.
- Emulator: [BlastEm, DMA length countdown](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L1164-L1170). When the length reaches zero the DMA run flag and the command bit that drives the busy bit are both cleared, before the 68000 is released.
- Emulator: [BlastEm, status busy bit](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L6168-L6170). Bit 1 reflects that command bit.

## Notes

testpico at commit 30a5783 passed its DMA-busy test on a Model 2 VA2 console (hardware run report above; the ROM reports only failing tests, and the two listed are Z80 timing tests). The grade is `test-rom` for that case. The test covers short transfers (1, 4 and 8 words) to VRAM started near line 0; longer transfers and CRAM or VSRAM destinations are not tested. The instant the 68000 resumes, relative to the last writes into VRAM, is a separate and unsettled point (see the DMA resume note). The fill case is covered by the status register note.

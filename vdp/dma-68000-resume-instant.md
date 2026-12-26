---
id: "vdp-dma-68000-resume-instant"
title: "When the 68000 resumes after a memory-to-VRAM DMA"
area: "vdp"
evidence: "emulator"
agreement: "conflict"
---

# When the 68000 resumes after a memory-to-VRAM DMA

During a DMA from 68000 memory to VRAM, CRAM or VSRAM the 68000 is held off the bus, but the instant it gets the bus back is disputed. One reading holds the 68000 until the transfer has been written in full. The other releases it as soon as the VDP has read the last source word from 68000 memory, while up to a write FIFO's worth of words are still waiting to be written into video memory. The difference decides whether the 68000's first VDP access after the DMA can meet a FIFO that is not yet empty. The Technical Overview says all 68000 processing stops during this DMA and lists the steps as the VDP taking the bus, the transfer, and the VDP releasing the bus, without timing the release against the last write.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.36 (memory to VRAM, the 68000 is stopped); p.37 (DMA set-up steps F to H). Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, DMA duration](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L700-L706). The DMA's length in cycles is computed from the number of bytes to write and the per-line transfer rate.
- Emulator: [Genesis Plus GX, 68000 held to the DMA end](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L708-L718). For a DMA from the 68000 bus the 68000's cycle counter is moved to that end cycle, so it resumes when the whole transfer has been written.
- Emulator: [BlastEm, 68000 held while the DMA runs](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L1074-L1079). After a control port write that starts a DMA, the 68000 waits only while the VDP's DMA run flag is set.
- Emulator: [BlastEm, source word read into the FIFO](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L1343-L1357). Each 68000-to-VDP DMA step reads one source word into a FIFO entry, which is written to video memory a fixed latency later, and then counts the length down.
- Emulator: [BlastEm, run flag cleared at length zero](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L1164-L1170). The run flag clears when the last source word has been read, so the 68000 is released with that word and any before it still in the FIFO.

## Notes

The two emulators agree on everything a program sees right after the DMA except this timing: both report bit 1 of the status word clear when the 68000 resumes (see the note on DMA busy after a 68000 transfer). Neither is die-derived, and the die-derived Nuked-MD was not read for this point, so it stays open.

No public test ROM with a recorded hardware result times it. A ROM that starts a memory-to-VRAM DMA of a few words during active display and, in the first instructions after the start command, reads the status word (bit 9, write FIFO empty) and the HV counter would settle it: a FIFO not yet empty, or an H counter earlier than the full write time, supports the second reading.

---
id: "vdp-dma-register-map-and-modes"
title: "DMA registers 19 to 23 and the three DMA modes"
area: "vdp"
evidence: "test-rom"
agreement: "consistent"
---

# DMA registers 19 to 23 and the three DMA modes

Registers 19 and 20 hold the 16-bit transfer length low and high. Registers 21, 22 and 23 hold the source word address (bits 1 to 23, low, middle and high). Register 23 bits 7 and 6 select the mode: 0x is 68000 memory to VRAM/CRAM/VSRAM, 10 is VRAM fill and 11 is VRAM copy. Register 15 is the address increment. Register 1 bit 4 must be 1 for a DMA to run and should be 1 only while one is in progress. The two start differently. A copy starts as soon as the destination address command has been written. A fill is armed by the destination address command and starts when the fill value is then written to the data port at $C00000 (both manuals list the destination address and the fill data as one setup step, after which the DMA starts, and show the fill data as a 16-bit write to $C00000). The end of either is seen by status bit 1 returning to 0. While a fill or copy runs the CPU may not access the VDP other than the PSG, the HV counter and the status register.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.17 (PDF 27); printed p.28 to p.29 (PDF 38 to 39, VRAM fill); printed p.30 to p.33 (PDF 40 to 43). Inventory: `GenesisSoftwareManual.pdf`.
- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.38 to p.39 (VRAM fill); p.44 (VRAM copy). Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Community: [Plutiedev, VDP command reference, Start DMA](https://www.plutiedev.com/vdp-commands#dma). Copy and transfer start as soon as the destination command is written; for a fill, the fill value must be written to $C00000 afterwards to start it.
- Community: [Plutiedev, VDP register reference, DMA registers](https://www.plutiedev.com/vdp-registers#93xx). Length in registers $93 and $94, source in $95 to $97, with the top two bits of $97 selecting transfer, fill or copy; $81 bit 4 allows DMA.
- Emulator: [Genesis Plus GX, DMA fill pending until the data write](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L835-L842). A fill is marked pending when the destination command is written.
- Emulator: [Genesis Plus GX, fill triggered by the data port write](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L2481-L2497). The pending fill starts when the next data port write completes.
- Test ROM: [testpico (notaz), DMA register setup](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L376-L386). Writes the length to registers 19 and 20 and the source word address to registers 21, 22 and 23 for the 68000-to-VRAM, CRAM and VSRAM transfers whose results the DMA tests check.
- Test ROM: [testpico (notaz), dma fill3 even](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L698-L726). Register 23 at $80 selects fill; the destination command arms it and the data write of $1122 starts it, and the bytes written with an increment of 3 are checked.
- Test ROM: [vdp-basic-tests (jsgroth), VRAM fill with increment 2](https://github.com/jsgroth/hw-test-roms/blob/15f775c3981bda853c9a5c9e27b3d8edea6208d5/genesis/vdp-basic-tests/src/main.c#L438-L462). The same fill set-up with register 15 at 2; the filled words are checked after waiting on status bit 1.
- Test ROM: [vdp-basic-tests (jsgroth), VRAM copy helper](https://github.com/jsgroth/hw-test-roms/blob/15f775c3981bda853c9a5c9e27b3d8edea6208d5/genesis/vdp-basic-tests/src/md.c#L168-L180). Register 23 at $C0 selects copy, which starts with the destination command alone and is awaited on status bit 1. The sprite tests draw with it and are judged by eye.
- Test ROM result: [jgenesis issue 482, hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483). testpico 30a5783 run on a Model 2 VA2 console: all Mega Drive tests passed except time z80 vdp and time z80 bank rom. Covers: DMA register setup; dma fill3 even.
- Test ROM result: [vdp-basic-tests README, hardware statement](https://github.com/jsgroth/hw-test-roms/blob/15f775c3981bda853c9a5c9e27b3d8edea6208d5/genesis/vdp-basic-tests/README.md#L7). The README states that all tests pass on actual hardware. Covers: VRAM fill with increment 2; VRAM copy helper.

## Notes

testpico at commit 30a5783 passed its DMA tests on a Model 2 VA2 console ([hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483)), and the [vdp-basic-tests README](https://github.com/jsgroth/hw-test-roms/blob/15f775c3981bda853c9a5c9e27b3d8edea6208d5/genesis/vdp-basic-tests/README.md#L7) states that all its tests pass on actual hardware. Neither isolates the rule that register 1 bit 4 must be set for a DMA to run.

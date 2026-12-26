---
id: "vdp-status-register-bit-layout"
title: "VDP status register bit layout"
area: "vdp"
evidence: "test-rom"
agreement: "consistent"
---

# VDP status register bit layout

The status word is read from the control port at $C00004. In the low byte, bit 7 is the vertical-interrupt-happened flag, bit 6 is sprite overflow, bit 5 is sprite collision, bit 4 is odd-frame in interlace, bit 3 is vertical blanking, bit 2 is horizontal blanking, bit 1 is DMA busy and bit 0 is PAL mode. In the high byte, bit 9 is write-FIFO empty and bit 8 is write-FIFO full. Bit 1 stays set until a running DMA, fill or copy has finished.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.11 (PDF 21). Inventory: `GenesisSoftwareManual.pdf`.
- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.44. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, status register read](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L1218-L1253). The comment lists bit 0 PAL, 1 DMA busy, 2 HBlank, 3 VBlank, 4 odd field, 5 sprite collision, 6 sprite overflow, 7 vertical interrupt, 8 FIFO full and 9 FIFO empty; the code clears the DMA busy bit only once the DMA has finished.
- Emulator: [BlastEm, vdp_status](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L6133-L6175). Builds the word with the same assignments: $200 FIFO empty, $100 FIFO full, $80 vertical interrupt pending, $40 sprite overflow, $20 collision, $10 odd field, $8 vertical blanking, $4 horizontal blanking, $2 DMA in progress, $1 PAL.
- Test ROM: [testpico (notaz), vdp status reg vb](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L968-L989). Bit 3 reads 1 on line 242 and, with the display disabled, still on line 4; it reads 0 on line 4 once the display is enabled again.
- Test ROM: [testpico (notaz), dma zero len + fill](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L502-L511). Bit 1 must read 1 in a status read taken right after a VRAM fill was started (the read is made at boot by the routine above it).
- Test ROM: [testpico (notaz), time hblank h40](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1302-L1317). Bit 2 is checked set during horizontal blanking and clear after it.
- Test ROM: [testpico (notaz), irq ack v-h](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1613-L1652). Bit 7 reads 1 while the vertical interrupt is pending and 0 once it has been taken.
- Test ROM result: [jgenesis issue 482, hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483). testpico 30a5783 run on a Model 2 VA2 console: all Mega Drive tests passed except time z80 vdp and time z80 bank rom. Covers: vdp status reg vb; dma zero len + fill; time hblank h40; irq ack v-h.

## Notes

The same page describes the sprite overflow flag with the figures 17 (32-cell mode) and 21 (40-cell mode), while the sprite capacity table gives 16 and 20 per line; see the sprite capacity note.

Bits 15 to 10 are not covered by this note; see the status bits 15 to 10 note. Both emulators treat them as open bus; BlastEm's comment says they reflect the 68000's prefetch.

testpico at commit 30a5783 passed these tests on a Model 2 VA2 console ([hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483)). It also waits on bit 9 (write FIFO empty) between steps. It does not check bits 0, 4, 5, 6 or 8.

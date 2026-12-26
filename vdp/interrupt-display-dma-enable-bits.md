---
id: "vdp-interrupt-display-dma-enable-bits"
title: "Register 0 and 1 enable bits"
area: "vdp"
evidence: "test-rom"
agreement: "consistent"
---

# Register 0 and 1 enable bits

Register 0 bit 4 enables the horizontal interrupt (68000 level 4, with the line count in register 10). Register 1 bit 6 enables the display, bit 5 enables the vertical interrupt (68000 level 6), bit 4 enables DMA and bit 3 selects 30-row (PAL) height. Register 11 bit 3 enables the external interrupt (level 2).

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.13 (PDF 23). Inventory: `GenesisSoftwareManual.pdf`.
- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.44. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Community: [Plutiedev, VDP register reference, mode set register 1](https://www.plutiedev.com/vdp-registers#80xx). Register 0 bit 4 enables the horizontal interrupt.
- Community: [Plutiedev, VDP register reference, mode set register 2](https://www.plutiedev.com/vdp-registers#81xx). Register 1 bit 6 enables display, bit 5 the vertical interrupt, bit 4 DMA, bit 3 selects the 30-row mode.
- Community: [Plutiedev, VDP register reference, mode set register 3](https://www.plutiedev.com/vdp-registers#8Bxx). Register 11 bit 3 enables the external interrupt. The page does not give the interrupt levels.
- Test ROM: [testpico (notaz), irq4 / line](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1513-L1575). Sets register 0 bit 4 ($10) and counts horizontal interrupts: with register 10 at 0 there are 225 a frame, from line 0 to line 224, and a reload value of 17 takes effect.
- Test ROM: [testpico (notaz), irq both umask](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1577-L1611). Sets register 1 bit 5 ($20) together with the display bit and expects one vertical interrupt to be taken.
- Test ROM: [testpico (notaz), vdp status reg vb](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L968-L989). Clearing register 1 bit 6 keeps the vertical blanking flag set on an active line; setting it again clears the flag.
- Test ROM: [vdp-basic-tests (jsgroth), VDP interrupt enable delay](https://github.com/jsgroth/hw-test-roms/blob/15f775c3981bda853c9a5c9e27b3d8edea6208d5/genesis/vdp-basic-tests/src/main.c#L221-L264). Writes $8014 and then $8174 (register 0 bit 4, then register 1 bits 6, 5 and 4) with both interrupts pending and checks which handlers run.
- Test ROM result: [jgenesis issue 482, hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483). testpico 30a5783 run on a Model 2 VA2 console: all Mega Drive tests passed except time z80 vdp and time z80 bank rom. Covers: irq4 / line; irq both umask; vdp status reg vb.
- Test ROM result: [vdp-basic-tests README, hardware statement](https://github.com/jsgroth/hw-test-roms/blob/15f775c3981bda853c9a5c9e27b3d8edea6208d5/genesis/vdp-basic-tests/README.md#L7). The README states that all tests pass on actual hardware. Covers: VDP interrupt enable delay.

## Notes

testpico at commit 30a5783 passed these tests on a Model 2 VA2 console ([hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483)), and the [vdp-basic-tests README](https://github.com/jsgroth/hw-test-roms/blob/15f775c3981bda853c9a5c9e27b3d8edea6208d5/genesis/vdp-basic-tests/README.md#L7) states that all its tests pass on actual hardware. Neither checks register 1 bit 3 (30-row mode) or register 11 bit 3 (external interrupt), and register 1 bit 4 is set in these writes without its effect being isolated.

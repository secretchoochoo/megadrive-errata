---
id: "vdp-hv-counter-read-and-stop-bit"
title: "HV counter word and the counter-stop bit"
area: "vdp"
evidence: "emulator"
agreement: "consistent"
---

# HV counter word and the counter-stop bit

The word at $C00008 returns the vertical counter in its high byte and the horizontal counter in its low byte; in non-interlace mode the vertical counter is bits 7 to 0 and the horizontal counter is bits 8 to 1. In interlace mode the vertical counter's bit layout shifts. Register 0 bit 1 (M3) set to 1 freezes the value read at $C00008; cleared, the read follows the running counters. The counters themselves keep running: with M3 set the readable value is a latch, which takes a new value when the external HL input is triggered (a light gun or other peripheral). The manual's register table calls the bit a counter stop, and its HV counter section of the same manual calls it a latch mode set by the HL trigger.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.12 (PDF 22); printed p.13 (PDF 23); printed p.25 (PDF 35, HV counter section); printed p.10 (PDF 20, external interrupt). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Community: [Plutiedev, VDP register reference, mode set register 1](https://www.plutiedev.com/vdp-registers#80xx). Register 0 bit 1 (M3) freezes the HV counter. This covers the stop bit only, not the counter bit layout.
- Emulator: [Nuked-MD, HV counter read latches](https://github.com/nukeykt/Nuked-MD/blob/594ca2a494104df559a907db7c8f5602a93b2078/vdp.c#L1464-L1517). In mode 5 with M3 clear, the latches that feed the $C00008 read are loaded from the counters continuously; with M3 set, the horizontal and vertical latches load only on an edge of the light-pen (HL) input, so the read holds its value while the counters run on.
- Emulator: [Nuked-MD, HL input wiring](https://github.com/nukeykt/Nuked-MD/blob/594ca2a494104df559a907db7c8f5602a93b2078/fc1004.c#L246). The VDP's light-pen input is the HL line from the I/O chip.
- Emulator: [Genesis Plus GX, register 0 write](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L1614-L1635). In mode 5, setting bit 1 stores the current HV value in a latch and clearing it returns the read to the free-running counters.
- Emulator: [Genesis Plus GX, HV counter read](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L1420-L1436). While the latch is set, mode 5 reads return the latched value; the light gun code (input_hw/lightgun.c) replaces the latch when the gun fires.

## Notes

The manual does not give the jump points of the counters during blanking; see the [V counter jump](v-counter-jump-in-vertical-blank.md) and [H counter jump](h-counter-jump-in-horizontal-blank.md) notes.

The register table on printed p.12 says M3 stops the counters, and the external interrupt section on p.10 says an HL interrupt stops them; the HV counter section on p.25 describes the same bit as a counter latch mode, with the counter latched by the HL trigger. The die-derived Nuked-MD and Genesis Plus GX both model the latch reading: display timing and the counters continue, and only the value presented at $C00008 is held. The p.12 wording is loose rather than wrong in effect, since software sees a frozen value either way. In mode 4 Nuked-MD holds only the horizontal latch and lets the vertical one follow the counter, as the Genesis Plus GX read routine also does. The p.25 text says the latch is taken when HL goes high; in Nuked-MD the latch loads on a falling edge of the input, and the I/O chip drives HL low to signal an interrupt. That polarity difference is read from source only and is not graded here.

---
id: "z80-bus-z80-vertical-interrupt-only"
title: "The Z80 receives only the vertical interrupt"
area: "z80-bus"
evidence: "emulator"
agreement: "consistent"
---

# The Z80 receives only the vertical interrupt

The Z80's only interrupt source is the video vertical interrupt.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.90. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, vertical interrupt in the Mega Drive frame loop](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/system.c#L498-L521). The 68000 level 6 interrupt is raised only when register 1 bit 5 is set, but the Z80 interrupt line is asserted unconditionally and cleared at the end of the line; nothing else in the Mega Drive frame loop asserts it.
- Emulator: [BlastEm, Z80 interrupt pulse](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L453-L466). The Z80's only interrupt pulse is scheduled from the VDP's next vertical interrupt, with a fixed width (the comment gives a measured value of about 171.5 Z80 clocks).
- Emulator: [BlastEm, vdp_next_vint_z80](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L6450-L6507). Computes the time of the Z80 vertical interrupt without reading the vertical interrupt enable bit.

## Notes

The documents do not say whether that interrupt is gated by the 68000's vertical-interrupt enable bit (register 1 bit 5). Both emulators deliver it to the Z80 whatever that bit is set to. They differ on how long the line stays asserted: to the end of the line in Genesis Plus GX, a fixed pulse of about 171.5 Z80 clocks in BlastEm.

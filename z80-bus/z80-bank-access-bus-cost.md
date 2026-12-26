---
id: "z80-bus-z80-bank-access-bus-cost"
title: "Cost to the 68000 of a Z80 access through the bank window"
area: "z80-bus"
evidence: "emulator"
agreement: "conflict"
---

# Cost to the 68000 of a Z80 access through the bank window

The documents say the Z80 reaches 68000 memory through the bank window and that the 68000 must not access the window area itself, but they give no cycle cost to the 68000 for a Z80 banked access, and no wait cost for a 68000 access to the Z80 area.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.77 to p.78, p.89. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, Z80 access to the 68000 bus](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/memz80.c#L95-L113). A banked Z80 access waits out any running DMA and then adds an average of 3 Z80 clocks to the Z80; nothing is added to the 68000's cycle count.
- Emulator: [BlastEm, z80_read_bank](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L1786-L1797). A banked Z80 access adds 3 Z80 clocks of arbitration delay to the Z80 and 8 clocks to the 68000; the comment calls the 68000 figure an estimate that needs a new logic analyser capture. The write path does the same.
- Emulator: [Genesis Plus GX, 68000 access to the Z80 area](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/mem68k.c#L140-L144). Each 68000 byte read of the Z80 area adds one 68000 clock ("Z80 bus access latency"); writes do the same.
- Emulator: [BlastEm, 68000 access to the Z80 area](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L1494-L1496). "Access to Z80 memory incurs a one 68K cycle wait state"; the write path does the same.
- Community: [Kabuto, Mega Drive hardware notes, section 'The bus system' and its footnote 1](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit). Measured on a Model 1 console: a Z80 access to 68000 memory is delayed by 2 to 5 Z80 cycles, about 3.3 on average, and the 68000 loses about 11 of its own cycles on average for each such access. The footnote gives a model of the delay from the 68000 releasing the bus to the grant.
- Community: [Red Eyes technical write-up, section 'Audio player'](https://docs.google.com/document/d/17pX_PS5uXSWoaS71JurC-DSKIV8ZAzlaP4o1jXbJ9CA/edit#heading=h.3rsbvvd8aoqa). Gives the average Z80 delay as 3 to 3.3 Z80 cycles depending on the console model, and says each Z80 ROM access briefly pauses the 68000.

## Notes

Cycle costs for these accesses must come from measurement.

For a 68000 access to the Z80 area the two emulators agree on a one-clock wait. For a Z80 access through the bank window they agree on about 3 Z80 clocks of delay to the Z80, but disagree on the cost to the 68000: Genesis Plus GX charges nothing, BlastEm charges 8 clocks and marks that figure as an estimate. That part stays unsettled.

A community measurement puts the 68000's average loss near 11 of its cycles per Z80 access, which is non-zero like BlastEm's charge but larger than its estimate of 8; the Z80-side figure of about 3.3 is close to the 3 clocks both emulators add, but that is not independent agreement: the Genesis Plus GX comment on its 3-clock average cites this same document. Both write-ups come from the same author, and community evidence cannot settle an emulator disagreement, so the note stays in conflict.

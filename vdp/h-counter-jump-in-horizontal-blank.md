---
id: "vdp-h-counter-jump-in-horizontal-blank"
title: "H counter jump during horizontal blanking"
area: "vdp"
evidence: "emulator"
agreement: "consistent"
---

# H counter jump during horizontal blanking

The H counter in the low byte of $C00008 is bits 8 to 1 of a 9-bit pixel counter, and it does not run straight from $00 to $FF. In 32-cell mode it counts $00 to $93, jumps to $E9 and counts on to $FF before wrapping to $00: 171 values a line. In 40-cell mode it counts $00 to $B6, jumps to $E4 and counts on to $FF: 211 values a line, with $B6 and $E4 each held for half the time of the others, because the jump happens between two odd pixel counts. The jump falls in horizontal blanking. The Technical Overview gives the counter's range only as 0 to 7FH (32-cell) and 0 to 9FH (40-cell), the active display, and gives no jump point.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.35 (HV counter, counter data by display mode); p.21 ($C00008 bit layout). Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Emulator: [Nuked-MD, H counter reload values](https://github.com/nukeykt/Nuked-MD/blob/594ca2a494104df559a907db7c8f5602a93b2078/vdp.c#L2041-L2072). When the counter is reloaded it takes 466 ($1D2) in 32-cell mode and 457 ($1C9) in 40-cell mode (register 0 bit 0 clear, its normal setting).
- Emulator: [Nuked-MD, reload trigger](https://github.com/nukeykt/Nuked-MD/blob/594ca2a494104df559a907db7c8f5602a93b2078/vdp.c#L1909-L1910). The reload is armed at count 363 in 40-cell mode and 294 in 32-cell mode and takes effect one step later, so the last counts before the jump are 364 ($16C) and 295 ($127).
- Emulator: [Nuked-MD, counter step](https://github.com/nukeykt/Nuked-MD/blob/594ca2a494104df559a907db7c8f5602a93b2078/vdp.c#L2128-L2133). The 9-bit counter either increments or loads the reload value, and wraps at 511.
- Emulator: [Nuked-MD, H counter byte](https://github.com/nukeykt/Nuked-MD/blob/594ca2a494104df559a907db7c8f5602a93b2078/vdp.c#L1517). The byte read as the H counter is the 9-bit counter shifted right by one, which turns $127 and $1D2 into $93 and $E9, and $16C and $1C9 into $B6 and $E4.
- Emulator: [Genesis Plus GX, 32-cell H counter table](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/hvc.h#L199-L203). In the table of H counter values by cycle, $93 is followed by $E9, the only jump other than the wrap from $FF to $00 (171 distinct values).
- Emulator: [Genesis Plus GX, 40-cell H counter table](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/hvc.h#L436-L440). $B6 is followed by $E4, the only other jump (211 distinct values); $B6 and $E4 each fill half as many cycles as their neighbours.
- Emulator: [Genesis Plus GX, H counter read](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L1446-L1447). An unlatched read takes the H counter from that table by the cycle within the line.
- Emulator: [BlastEm, 32-cell slot advance](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L3545-L3549). In 32-cell mode the slot counter goes from 147 ($93) to 233 ($E9).
- Emulator: [BlastEm, H counter read](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L5871-L5885). In mode 5 the H counter read is the slot counter itself.

## Notes

BlastEm agrees in 32-cell mode but not in 40-cell mode: there its slot counter goes from 182 to 229 ([vdp.c](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L3467-L3471)), so it reads $B6 then $E5 and never shows $E4. The die-derived Nuked-MD and Genesis Plus GX both give $E4, so the 40-cell value is graded on their side by the rule for settling disagreements; the BlastEm reading is kept here, not hidden. The comment at the top of testpico's helper [hcnt2linear.c](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/hcnt2linear.c#L4-L6) gives the same two progressions as Nuked-MD (pixel counts $000 to $127 then $1D2 to $1FF, and $000 to $16C then $1C9 to $1FF); it is a host tool, not a test, and has no hardware result.

No public test ROM with a recorded hardware result reads the H counter byte: testpico's timing tests read only the V counter byte. A ROM that reads $C00008 in a tight loop with interrupts off, in each mode, and records the distinct low-byte values and the value that follows $93 or $B6 would settle the 40-cell point.

The V counter jump is in the V counter jump note; the counter word layout and the latch bit are in the HV counter note.

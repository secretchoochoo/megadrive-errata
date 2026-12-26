---
id: "vdp-v-counter-jump-in-vertical-blank"
title: "V counter jump during vertical blanking"
area: "vdp"
evidence: "test-rom"
agreement: "consistent"
---

# V counter jump during vertical blanking

The V counter read in the high byte of $C00008 is not a plain line number. On an NTSC console in 28-row (224-line) mode it counts from $00 to $EA, jumps back to $E5 and counts on to $FF before returning to $00, so 262 lines carry only 256 distinct values and $E5 to $EA appear twice in a frame. Vertical blanking (status bit 3) is set from line $E0 (224) and clears at $FF, the line before $00. In PAL 28-row mode the counter passes $FF, wraps to $00, reaches $02 and then jumps to $CA. The manual gives the bit layout of the counter word but no jump point.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.25 (PDF 35, HV counter section); printed p.12 to p.13 (PDF 22 to 23). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, V counter overflow values](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L160-L168). For mode 5 with 224 lines the counter's last value before the jump is $EA (NTSC) and $102 (PAL); the read routine (L1457-L1461) subtracts the frame's line count from any later line, so NTSC line 235 reads $E5 and PAL line 259 reads $CA.
- Test ROM: [testpico (notaz), time V counter](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1254-L1283). Records every V counter value that does not follow the previous one, or that changes the vertical blanking bit, over one frame, and expects line 223 with blanking clear, line 224 with blanking set, $EA followed by $E5 on NTSC ($02 followed by $CA on PAL), blanking still set at $FE and clear at $FF, then $00, with 261 increments in all (312 on PAL).
- Test ROM result: [jgenesis issue 482, hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483). testpico 30a5783 run on a Model 2 VA2 NTSC console: all Mega Drive tests passed, time V counter included, except time z80 vdp and time z80 bank rom. Covers: time V counter.

## Notes

The test ROM result covers the NTSC 224-line case only. The PAL values rest on Genesis Plus GX and on the test's expected values, which no published PAL run confirms. The 240-line PAL mode and interlace, where the counter's low bit is replaced, are not covered by the test.

The H counter in the low byte also jumps once per line; that is a separate note ([H counter jump during horizontal blanking](h-counter-jump-in-horizontal-blank.md)), which also records the one-value disagreement between emulators in 40-cell mode.

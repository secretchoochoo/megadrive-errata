---
id: "32x-vdp-fill-time-word-count"
title: "32X VDP auto fill time counts words, not the length register value"
area: "32x"
evidence: "emulator"
agreement: "consistent"
---

# 32X VDP auto fill time counts words, not the length register value

The 32X manual gives the auto fill execution time as 7 + 3 x length cycles. The auto fill length register holds the number of words minus 1 (0 to 255), and the fill page does not say whether length is that register value or the word count, nor which clock the cycles are counted in.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.51 (PDF 53, fill function and Figure 3.14); printed p.36 (PDF 38, auto fill length register). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, auto fill start](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/vdp.cpp#L86-L89). The busy time is 7 + 3 x (register value + 1), and the fill writes register value + 1 words.
- Emulator: [ares, busy time count-down](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/sh7604.cpp#L61-L69). The busy count is one shared counter that each SH-2's step decrements, so with both SH-2s running it runs down by the clocks of either processor.
- Emulator: [jgenesis, auto fill length register](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/vdp/registers.rs#L159-L166). The length is stored as register value + 1, the number of words.
- Emulator: [jgenesis, auto fill busy time](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/vdp.rs#L737-L739). The busy time is 7 + 3 x the stored word count in SH-2 clock cycles, converted to master clock cycles.

## Notes

ares and jgenesis both read length as the word count (register value + 1): a fill of one word starts a busy time of 10 in both. The agreement covers the word count only, not the elapsed time. jgenesis converts the SH-2 cycles to master clock time, while ares decrements one shared counter from both SH-2s' steps, so with both processors running its fill ends sooner than the same count on one SH-2 clock timeline. On the word-count reading the two agree and the manual is not contradicted, so agreement is `consistent`; the reading is still an emulator choice, not a hardware measurement. Figure 3.14 on printed p.51 counts differently: its example, with length 10H, labels the 1st and 2nd word and then the 3rd to 16th word, which is 16 words, while printed p.36 and the two emulators cited above give 17 (register value + 1). The figure is the outlier, and no measurement settles it. The wait for FEN after a fill is in [Software waits for FEN to clear after a 32X VDP auto fill](vdp-fill-wait-for-fen.md), and the fill address pattern is in [32X VDP fill increments only address bits A8 to A1](vdp-fill-address-increment.md).

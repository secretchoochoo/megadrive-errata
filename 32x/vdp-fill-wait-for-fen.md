---
id: "32x-vdp-fill-wait-for-fen"
title: "Software waits for FEN to clear after a 32X VDP auto fill"
area: "32x"
evidence: "emulator"
agreement: "conflict"
---

# Software waits for FEN to clear after a 32X VDP auto fill

A write to the auto fill data register starts a fill of the frame buffer. The manual tells software to check that FEN (bit 1 of the frame buffer control register) reads 0 before it accesses the frame buffer again, and says the SH-2 must not access the frame buffer during the fill because the VDP and SH-2 accesses conflict. It does not say what an access, or a write to a fill register, does while the fill is running.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.35 (PDF 37, FEN and the wait); printed p.36 (PDF 38, fill registers); printed p.51 (PDF 53, fill function). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, auto fill start](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/vdp.cpp#L86-L88). A fill started while the previous one is still busy is ignored; the busy time is 7 + 3 x (length + 1).
- Emulator: [ares, SH-2 fill register writes](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-internal.cpp#L315-L336). Length, address and data writes are taken whenever the SH-2 has frame buffer access, busy or not.
- Emulator: [jgenesis, fill register writes](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/vdp.rs#L540-L546). Every write to the data register starts a fill, with no busy check.
- Emulator: [jgenesis, fill busy time](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/vdp.rs#L737-L739). The busy period is 7 + 3 x length SH-2 cycles, with a comment citing the official documents.
- Emulator: [PicoDrive, fill data write](https://github.com/notaz/picodrive/blob/91a378c503e3ae7fa1966b19b55b18f234b98f60/pico/32x/memory.c#L749-L764). The fill is done at once on each data write; FEN is set for a short time only for fills longer than 8 words started from the SH-2 side.

## Notes

None of the linked emulators stalls or faults on a fill-register write during a fill. They differ on a data write while FEN is still 1: ares ignores it, while jgenesis and PicoDrive start a new fill. MAME fills at once and models no busy period, so it says nothing about the case. With the manual silent and the emulators split, agreement is `conflict`. The fill-function page also gives a fill time of 7 + 3 x length cycles without saying whether length is the register value or the word count; ares and jgenesis both use the word count, as set out in [32X VDP auto fill time counts words, not the length register value](vdp-fill-time-word-count.md). The address pattern of a fill is in [32X VDP fill increments only address bits A8 to A1](vdp-fill-address-increment.md).

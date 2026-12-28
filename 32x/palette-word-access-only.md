---
id: "32x-palette-word-access-only"
title: "The 32X palette takes word accesses only"
area: "32x"
evidence: "emulator"
agreement: "conflict"
---

# The 32X palette takes word accesses only

The 32X colour palette can be accessed in words only, from both the 68000 and the SH-2 side; byte access is not allowed.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.14 (PDF 16, 68000 side); printed p.15 (PDF 17, figure 3.2); printed p.16 (PDF 18, SH-2 side). Inventory: `32XUSHardwareManual.pdf`.

## Evidence

- Emulator: [ares, palette write from the SH-2](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-internal.cpp#L346-L356). A byte write lands in its byte lane of the palette word (upper or lower), with no rejection.
- Emulator: [ares, palette write from the 68000](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/io-external.cpp#L374-L382). The same byte-lane write is accepted from the 68000 side.
- Emulator: [jgenesis, SH-2 palette write](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/bus.rs#L525-L536). SH-2 writes to the palette, byte size included, go through the shared register write helper while the SH-2 owns the VDP.
- Emulator: [jgenesis, SH-2 byte write helper](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/bus.rs#L139-L147). A byte write reads the word, replaces the addressed byte and writes the word back, so the byte write takes effect.
- Emulator: [jgenesis, 68000 palette write](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/s32x-core/src/api.rs#L549-L563). While the 68000 owns the VDP, a byte write to the palette reads the word, replaces the addressed byte and writes the word back.

## Notes

The manual does not say what a byte access does, and does not say how a 32-bit SH-2 access to the palette is carried out. ares and jgenesis agree with each other that a byte write from either CPU, while that CPU has palette access, simply changes the addressed byte, which does not match a palette that takes word accesses only; neither cites a hardware test. The manual states a rule for software rather than a hardware result, so agreement is `conflict`, not `manual-wrong`, until a test ROM shows what a byte write does.

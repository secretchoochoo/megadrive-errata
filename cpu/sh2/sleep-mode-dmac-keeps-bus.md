---
id: "cpu-sh2-sleep-mode-dmac-keeps-bus"
title: "An active SH7604 DMA transfer keeps using the bus in sleep mode"
area: "sh2"
evidence: "emulator"
agreement: "consistent"
---

# An active SH7604 DMA transfer keeps using the bus in sleep mode

In SH7604 sleep mode only the CPU stops; the on-chip peripheral modules keep running. A DMA transfer that is running when SLEEP is executed therefore continues, and the external address bus, data bus and bus control signals keep changing with the DMA cycles while the CPU sleeps.

## Sources

- *SH7604 Hardware Manual* (ADE-602-085C Rev. 4.0, Hitachi), printed p.389, section 14.3.1 (PDF 405); printed p.564, Table A.1, note under the table (PDF 580). Inventory: `SH7604_Hardware_Manual.pdf`.

## Evidence

- Emulator: [ares, SLEEP instruction](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/component/processor/sh2/instructions.cpp#L689-L696). SLEEP steps the program counter back onto itself, so the CPU re-runs it until an exception, instead of stopping the core.
- Emulator: [ares, 32X SH-2 step](https://github.com/ares-emulator/ares/blob/620acad1fa87ad7e04abc1994621e21932693064/ares/md/m32x/sh7604.cpp#L41-L43). Each step runs one instruction, then the interrupt controller and the DMAC, so a running DMA transfer keeps advancing while SLEEP repeats.
- Emulator: [jgenesis, SLEEP instruction](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/instructions.rs#L62-L68). SLEEP moves the program counter back so the instruction repeats until an interrupt is taken.
- Emulator: [jgenesis, SH-2 execute loop](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/cpu/sh2-emu/src/lib.rs#L147-L151). DMA is ticked at the start of every execution slice, whatever the CPU is running, so a transfer goes on while SLEEP repeats.

## Notes

The pin-state table shows the bus pins idle in sleep mode, and its note makes the exception for a running DMA transfer (and for refresh). ares and jgenesis both keep an active DMA transfer running while the CPU sleeps, so agreement is `consistent` for that part. Both implement SLEEP as an instruction that rewinds the program counter and repeats, not as a halted state, so DMA keeps running as a side effect of that loop rather than from a modelled sleep mode. Neither models the bus pins, so the bus-signal part rests on the manual alone. What ends sleep mode is in [SH7604 sleep mode ends on an accepted interrupt](sleep-mode-wake.md) and [A DMA address error ends SH7604 sleep mode](sleep-mode-dma-address-error-wake.md).

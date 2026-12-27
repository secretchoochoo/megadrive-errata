---
id: "vdp-write-fifo-depth"
title: "VDP write FIFO depth"
area: "vdp"
evidence: "emulator"
agreement: "consistent"
---

# VDP write FIFO depth

The Software Manual gives the VDP's write FIFO as four words deep and says that a tight loop of writes during active scan fills it, after which the CPU ends up waiting to write. It lists maximum waits per display mode, which this note does not grade. Two emulators with unrelated code bases both use a four-entry queue. Both also hold the 68000 when a write arrives with all four entries occupied, and release it when the oldest entry has been processed, which frees a slot.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.24 (PDF 34, 'Access timing', page footer Rev. 02/20/92). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, FIFO storage](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L149-L150). The FIFO is declared as an array of four 16-bit words with a write index.
- Emulator: [Genesis Plus GX, FIFO write](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L2203-L2207). Each data port write stores a word at the write index, which then advances modulo four.
- Emulator: [Genesis Plus GX, full FIFO wait](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L2457-L2467). A write that arrives before the oldest entry's read-out time moves the 68000 clock forward to that time, so the CPU waits until the oldest entry has been processed.
- Emulator: [jgenesis, FIFO length](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/genesis-components/src/vdp/fifo.rs#L66-L74). The FIFO length constant is 4 and the buffer is an array of that many entries.
- Emulator: [jgenesis, write while full](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/genesis-components/src/vdp.rs#L1033-L1037). A data port write that finds the FIFO full is parked in a side queue instead of being pushed.
- Emulator: [jgenesis, CPU halt](https://github.com/jsgroth/jgenesis/blob/0c8b052428efc1567d902694ca8e70481edf4bf8/backend/genesis-components/src/vdp.rs#L1884-L1888). The VDP asks for the 68000 to be halted while any parked write remains.

## Notes

The FIFO depth is the same in both emulators and in the manual, so the note is graded `consistent`. Genesis Plus GX models the wait by comparing the CPU clock with per-entry read-out times; jgenesis models it by pausing the CPU until a pop lets the parked write enter. The two models give the same observable result (the write completes only after an entry frees) but differ in how the release time is computed.

The manual page (printed p.24, PDF 34 of this scan) states both the four-word depth and that the CPU waits once the FIFO has filled. It does not say what frees the wait; that detail, and the release when the oldest entry is processed, come from the emulators. The word and byte behaviour of entries, such as a VRAM word taking two slots to commit, is not covered here. The status word reports the FIFO as full and empty through bits 8 and 9; see the status register note.

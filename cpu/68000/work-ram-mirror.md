---
id: "cpu-68000-work-ram-mirror"
title: "Work RAM repeats through $E00000 to $FFFFFF"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# Work RAM repeats through $E00000 to $FFFFFF

The 64 KB of 68000 work RAM answers at every 64 KB step of the range $E00000 to $FFFFFF, not only at $FF0000 to $FFFFFF: only the low 16 address bits select a byte, so $E01234 and $FF1234 reach the same location. The Technical Overview's 68000 memory map places work RAM in the block from $E00000, and its detail column marks $E00000 to $FEFFFF as access prohibited with work RAM at $FF0000 to $FFFFFF; it does not say what the prohibited range returns.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.7 (68000 memory map). Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, work RAM mapping](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/genesis.c#L101-L108). Each of the 32 64 KB pages from $E0 to $FF points at the same 64 KB work RAM buffer.
- Emulator: [BlastEm, base memory map](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L3232). The range $E00000 to $FFFFFF maps to work RAM with an address mask of $FFFF; the 32X and Pico maps use the same entry.

## Notes

The prohibited marking is a rule for software, so the mirror does not contradict it. Software that relies on the mirror, or a stray pointer into $E00000 to $FEFFFF, reads and writes work RAM.

No public test ROM with a recorded hardware result checks the mirror. Writing a value through $E0xxxx and reading it back through $FFxxxx (and the reverse) would settle it.

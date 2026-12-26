---
id: "sound-ym2612-ports-and-busy-flag"
title: "YM2612 ports and status read"
area: "sound"
evidence: "emulator"
agreement: "manual-wrong"
---

# YM2612 ports and status read

From the Z80 the chip is at addresses 4000 hex to 4003 hex: 4000 selects a register and 4001 carries data for part I (channels 1 to 3 and the global registers), 4002 selects and 4003 carries data for part II (channels 4 to 6). Registers made of a high and a low part, such as the 10-bit timer A value, take the high part first. The status byte (bit 7 busy flag, 1 while the chip cannot accept data; the low bits report timer overflows) is only reliably read at address 4000. The manual says a read of any of the four addresses returns it, but Bulletin #11 tells developers to read the busy flag from 4000 only, because a read from 4001 can wrongly report "not busy" on the YM2612. Other addresses return status only on some console revisions.

## Sources

- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.99; p.90. Inventory: `GenesisTechnicalOverview.pdf`.
- *Genesis Technical Bulletins* (dates as given per bulletin), bulletin #11, dated 1991-09-09 (PDF 32). Inventory: `GenesisTechnicalBulletins.pdf`.

## Evidence

- Community: [Plutiedev, YM2612 register reference, ports](https://www.plutiedev.com/ym2612-registers). Bank 0 is accessed at $A04000/1 and bank 1 at $A04002/3 from the 68000, with bank 1 serving the last three channels.
- Community: [Plutiedev, hardware issues, YM2612 status register](https://www.plutiedev.com/hardware-issues#ym2612-status). The status register must be read only from $A04000 (68000) or $4000 (Z80) and only bits 7, 1 and 0 are meaningful; reads from other addresses, and bits 6 to 2, behave differently between chip revisions.
- Emulator: [Genesis Plus GX, status read](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/sound.c#L131-L153). On a discrete YM2612 setting the status is returned only for address 0 (4000h); a read of any other address returns 0. The integrated-chip setting returns status for every address.
- Emulator: [Nuked-OPN2, status read](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/ym3438.c#L1381-L1427). Status is returned for port 0 always; for ports 1 to 3 only when the chip type enables read mode, otherwise the read returns 0 or stale data.
- Emulator: [Nuked-OPN2, read-mode flag](https://github.com/nukeykt/Nuked-OPN2/blob/335747d78cb0abbc3b55b004e62dad9763140115/ym3438.h#L39). The flag that enables status reads on any port is documented as applying to the TeraDrive, MD1 VA7 and MD2, not to a discrete YM2612.
- Emulator: [Genesis Plus GX, timer A overflow flag](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/sound/ym2612.c#L791). Timer A overflow sets status bit 0; timer B (L812) sets bit 1.
- Emulator: [BlastEm, status read](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/ym2612.c#L1021-L1038). Port 0 returns the live status; ports 1 to 3 return the last status byte read from port 0, which decays to 0 after 225,000 chip steps (L148, about 9.45 million master clocks) without a port-0 read. With a console model whose FM chip setting ends in 3834 (the integrated chip) every port returns the live status.
- Community: [SGDK, YM2612_readStatus](https://github.com/Stephane-D/SGDK/blob/d63c5bd24088bf4ef0cdb8ff371e0399ad6023fb/src/ym2612.c#L107-L114). Reads status from 4000 only; the comment says status is on port 0 only for the YM3438 but on all four ports for the YM2612, the reverse of the emulators. chip split.
- Community: [SGDK, YM2612_write](https://github.com/Stephane-D/SGDK/blob/d63c5bd24088bf4ef0cdb8ff371e0399ad6023fb/src/ym2612.c#L118-L135). Polls the busy flag before each write and then pads with a fixed delay; the comment says the flag is not updated at once after a write and that the delay is needed on Model 2 consoles.
- Community: [Kabuto, Mega Drive hardware notes, section 'The YM2612'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit). Calls the busy flag useless and gives a minimum spacing of about 33.6 Z80 cycles between writes to registers 30H and above, which sit in a rotating shift register.

## Notes

The Technical Overview (p.99) says reading "from any of the four locations" returns status, and the same page tells software to read from any address to test the busy flag. Bulletin #11 corrects this. Genesis Plus GX and the die-derived Nuked-OPN2 both return status at 4000 on every chip type and at the other addresses only for the integrated chips found in later consoles (TeraDrive, MD1 VA7, MD2), so the manual wording is treated as an error for the discrete chip. BlastEm takes a third approach for ports 1 to 3, returning a stale copy of the last port-0 status, which still agrees that only port 0 is reliable. Plutiedev gives the same advice and adds that only bits 7, 1 and 0 are meaningful. The same advice appears in the untitled pages after bulletin #6 (PDF 20) and in the complement pages bound into the Software Manual copy #229 (PDF 146); both are versions of the bulletin's own text, not an independent source.

The Overview's status diagram lists the two overflow flags as A then B from left to right, which would put timer A in bit 1. Both emulators set timer A in bit 0 and timer B in bit 1, the same order as register 27H, so that diagram is probably reversed; this is read from emulator source only and no test confirms it.

SGDK also reads status from 4000 only, but its comment assigns the all-ports behaviour to the discrete YM2612 and port-0-only to the YM3438, the opposite of the emulators. The emulator reading is kept; the comment is recorded as a contradicting community statement. Both community sources treat the busy flag as unreliable on its own.

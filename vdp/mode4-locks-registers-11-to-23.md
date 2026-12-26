---
id: "vdp-mode4-locks-registers-11-to-23"
title: "Registers 11 to 23 ignore writes unless register 1 bit 2 is set"
area: "vdp"
evidence: "emulator"
agreement: "consistent"
---

# Registers 11 to 23 ignore writes unless register 1 bit 2 is set

VDP registers 11 to 23 can be written only while register 1 bit 2 (the mode 5, Genesis display mode bit) is 1. While that bit is 0 the VDP is in the Master System compatible mode 4, which uses only registers 0 to 10, and writes to registers 11 to 23 are discarded. Software must therefore set register 1 bit 2 before it programs registers 11 to 23.

## Sources

- *Genesis Technical Bulletins* (dates as given per bulletin), Addendum 4 in the addenda that follow bulletin #5 (dated 1990-11-26), item 2, 'Compatibility With The MKIII Mode' (PDF 18). Inventory: `GenesisTechnicalBulletins.pdf`.
- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.13 (PDF 23), register 1 and the two register-setting modes. Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Emulator: [Genesis Plus GX, register write in mode 4](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L1553-L1557). A write to a register above 10 returns without effect when register 1 bit 2 is clear; the comment names games that depend on it.
- Emulator: [BlastEm, register write limit](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.c#L5887-L5890). Outside mode 5 only registers below 0xB (0 to 10) are written.
- Community: [Kabuto, Mega Drive hardware notes, section 'Mode 4'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.45lte86n9jdk). In mode 4 every register outside the Master System set is disabled, values written before the switch are kept, and the DMA registers cannot be reached. The author marks the size of the Master System set (about 10 registers) as uncertain.

## Notes

The Software Manual says the VDP has registers 0 to 23 and two register-setting modes (mode 4 and mode 5), but does not say that registers 11 to 23 are locked in mode 4. The bulletin addendum gives the rule with a double negative ('cannot be written over, unless bit 2 of Register #1 is not set'); its stated reasons (mode 4 uses registers 0 to 10, the Genesis mode is active when the bit is 1, registers 11 to 23 are masked in mode 4) fix the meaning as above. The addendum also says the registers are 0 at power-up; that is not covered by this note.

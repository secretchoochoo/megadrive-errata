---
id: "z80-bus-bus-request-register-a11100"
title: "Z80 bus request register $A11100"
area: "z80-bus"
evidence: "test-rom"
agreement: "manual-wrong"
---

# Z80 bus request register $A11100

Bit 8 of the word at $A11100 requests the Z80 bus: writing $0100 asks for it and $0000 releases it. After requesting, software waits until bit 8 reads 0, which means the Z80 has stopped and its memory can be accessed; reading 1 means the Z80 is still running. At power-on reset the 68000 has the Z80 bus.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.76 (PDF 88). Inventory: `GenesisSoftwareManual.pdf`.
- *Genesis Technical Bulletins* (dates as given per bulletin), bulletin #3, dated 1990-08-02 (PDF 4). Inventory: `GenesisTechnicalBulletins.pdf`.
- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.90 to p.91. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Community: [Plutiedev, using the Z80, communicating with the Z80](https://www.plutiedev.com/using-the-z80#communicating). The wait loop tests bit 0 of the byte at $A11100 and keeps waiting while it is nonzero, so a granted bus reads 0 in that bit.
- Emulator: [Genesis Plus GX, BUSACK read](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/mem68k.c#L337-L351). Bit 0 is cleared when the bus has been requested and granted and set otherwise.
- Emulator: [BlastEm, BUSREQ read](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L1573-L1575). The value read is the inverse of the bus acknowledge, so 0 means the 68000 has the bus.
- Test ROM: [testpico (notaz), z80 ram noreq write](https://github.com/notaz/megadrive/blob/30a578371c9f5a1f3e36d56038e4934c647a930d/testpico/main.c#L1012-L1029). Releases the bus by writing $0000 to $A11100, writes Z80 RAM (a write the test expects to be lost), then writes $0100 and loops while bit 8 of the word at $A11100 reads 1, and expects to read back the value written before the release. The loop ends and the read succeeds only if bit 8 reads 0 once the bus is granted.
- Test ROM result: [jgenesis issue 482, hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483). testpico 30a5783 run on a Model 2 VA2 console: all Mega Drive tests passed except time z80 vdp and time z80 bank rom. Covers: z80 ram noreq write.
- Community: [SGDK, Z80_isBusTaken and Z80_requestBus](https://github.com/Stephane-D/SGDK/blob/d63c5bd24088bf4ef0cdb8ff371e0399ad6023fb/src/z80_ctrl.c#L52-L79). Writes $0100 to request the bus and then waits while bit 8 reads 1; bit 8 read as 0 is treated as bus granted, the Software Manual's polarity.

## Notes

The Technical Overview (p.91) lists the read value the other way round (1 for 'the 68000 can access'); the Software Manual and its repeated polling recipe use 0. Genesis Plus GX and BlastEm both return 0 in bit 0 once the Z80 bus is granted, the Software Manual's polarity, so the Overview wording is treated as an error on this point. Bulletin #3 warns that if an interrupt handler also requests the bus, interrupts must be disabled around a main-line request, otherwise the handler's release can free the bus too early and corrupt Z80 RAM.

testpico at commit 30a5783 passed this test, and the other Z80 tests that wait with the same loop, on a Model 2 VA2 console ([hardware run report](https://github.com/jsgroth/jgenesis/issues/482#issuecomment-3058213483)). The test ROM therefore supports the Software Manual's polarity on hardware. It does not test the power-on owner of the bus.

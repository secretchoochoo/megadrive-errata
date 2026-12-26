---
id: "z80-bus-io-access-corrupts-z80-bank-cycle"
title: "A 68000 access to $A100xx can corrupt a Z80 access to 68000 memory"
area: "z80-bus"
evidence: "community"
agreement: "consistent"
---

# A 68000 access to $A100xx can corrupt a Z80 access to 68000 memory

If the 68000 accesses the I/O area $A10000 to $A100FF (version register, controller ports) just before the Z80 takes the 68000 bus through its bank window, the Z80's bus cycle is cut short and the Z80 reads or writes bad data. The documented remedy is to hold the Z80 bus request ($A11100 = $0100) around every 68000 access to $A100xx, then release it.

## Sources

- *Genesis Technical Bulletins* (dates as given per bulletin), bulletin #4, dated 1990-09-07 (PDF 7); Addendum 3, 'abstract from page 1', in the addenda that follow bulletin #5 (dated 1990-11-26) (PDF 13 to 14). Inventory: `GenesisTechnicalBulletins.pdf`.
- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), the bound-in complement pages marked VER 2.0 1991/07/09, complement p.14 (PDF 142). Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Community: [SGDK, HALT_Z80_ON_IO option](https://github.com/Stephane-D/SGDK/blob/d63c5bd24088bf4ef0cdb8ff371e0399ad6023fb/inc/config.h#L62-L68). The option is on by default and holds the Z80 bus during controller port accesses; the comment says some consoles (some Model 2 units) need it to avoid a rare Z80 corruption when the Z80 uses the main bus during a 68000 I/O port access.
- Community: [SGDK, controller code Z80 guard](https://github.com/Stephane-D/SGDK/blob/d63c5bd24088bf4ef0cdb8ff371e0399ad6023fb/src/joy.c#L16-L24). With the option set, the controller code requests the Z80 bus and waits for it before touching the ports, and releases it afterwards unless it was already held.

## Notes

The addendum and the complement page are two translations of one Sega text; bulletin #4 is a short Sega of America summary of the same problem, so the documents are counted as one source. Bulletin #4 describes the effect differently: without the bus request the Z80 wait state changes from 250 ns to 110 ns, and the shorter time makes the Z80 misread. The addendum adds that software synchronised to the vertical interrupt is not affected if the bad access pattern never occurs. The main manual sections on the I/O area and the Z80 do not mention the problem. No emulator source modelling the shortened cycle has been read.

SGDK applies the documented remedy by default and describes the same failure. Neither it nor the bulletins measure the shortened cycle.

---
id: "vdp-vram-cram-vsram-access-word-or-long"
title: "VRAM, CRAM and VSRAM accesses are word or long only"
area: "vdp"
evidence: "emulator"
agreement: "manual-wrong"
---

# VRAM, CRAM and VSRAM accesses are word or long only

Data accesses to video RAM, color RAM and vertical scroll RAM through the VDP data port are valid only as words or long words (a long access is two consecutive word accesses). The manuals describe byte writes, with the high byte written to $C00000 and the low byte to $C00001, but a byte write does not store a single byte: Sega's later corrections withdraw byte access, and emulators turn a byte write into a word write that carries the same byte in both halves.

## Sources

- *Genesis Technical Bulletins* (dates as given per bulletin), bulletin #13, dated 1991-09-09 (PDF 34); and the 'Corrections To The Manual' item in the untitled pages after bulletin #6 (PDF 22). Inventory: `GenesisTechnicalBulletins.pdf`.
- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.19 to p.23 (PDF 29 to 33), the statements corrected; and the bound-in complement pages marked VER 2.0 1991/07/09, complement p.19 (PDF 147), which withdraw them. Inventory: `GenesisSoftwareManual.pdf`.

## Evidence

- Community: [Plutiedev, VDP setup, the VDP ports](https://www.plutiedev.com/vdp-setup#what-we-need). The VDP ports are described as accessible as 16-bit or 32-bit (a long access being two 16-bit accesses). The page does not say that byte access fails.
- Emulator: [Genesis Plus GX, 68000 byte write to the VDP](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/mem68k.c#L1458-L1466). A byte write to the data port is passed on as a word write with the byte copied into both halves; the same is done for the control port.
- Emulator: [BlastEm, 68000 byte write to the VDP](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/genesis.c#L1158-L1161). A byte write to the data or control port becomes a word write of the byte in both halves.

## Notes

The Technical Overview (p.30 to p.33) carries the same byte-access text as the Software Manual. Bulletin #13 says the correction applies to Version 1.0 of the manual and that later versions would carry it; the 1992 copy #229 still has the byte-access text in its main section, though its bound-in complement (dated 1991-07-09) tells readers to disregard it. The untitled correction page gives the bulletin's reason: after the address is set, a CPU word access such as an instruction fetch makes the VDP treat the next access as a word access; it adds that its page numbers (22 to 27) are those of the original Japanese manual. The emulators do not model that mechanism; they simply never store a single byte, so the manual's recipe of two byte writes would instead write two words, each with a duplicated byte, and advance the address twice. Two emulators agree with the bulletin against the manuals, so the manual wording is treated as an error.

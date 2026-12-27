---
id: "cpu-68000-vectors-divide-chk-trapv"
title: "Vector numbers for divide by zero, CHK and TRAPV"
area: "68000"
evidence: "emulator"
agreement: "consistent"
---

# Vector numbers for divide by zero, CHK and TRAPV

Division by zero by DIVU or DIVS takes vector 5 (address $14), a failed CHK takes vector 6 (address $18) and TRAPV with V set takes vector 7 (address $1C). TRAP #n uses vector 32 plus n.

## Sources

- *M68000 16/32-Bit Microprocessor Programmer's Reference Manual* (fourth edition, Motorola), printed p.37, Table 4-2 (PDF 57); printed p.42, section 4.4.5 (PDF 62). Inventory: `M68000_16_32_Bit_Microprocessor_Programmer's_Reference_Manual_4th_Edition.pdf`.
- *Programmer's Reference Manual (includes CPU32 instructions), M68000PM/AD* (Rev. 1, Motorola), printed p.4-69, CHK (PDF 173); printed p.4-191, TRAPV (PDF 295). Inventory: `Motorola_68000_Programmer's_Reference_Manual.pdf`.

## Evidence

- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), CHK.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/CHK.json.bin). In 1,235 vectors that take the exception the vector word is read from address $18 (vector 6).
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), TRAPV.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/TRAPV.json.bin). In the 1,250 vectors that take the exception the vector word is read from address $1C (vector 7). The pinned README says the TRAPV vectors are not verified and show a trigger oddity that may depend on the S bit, so this row only shows where the vector word is read and does not decide the TRAPV claim. The pinned README says the TRAPV vectors are not verified and show a trigger oddity that may depend on the S bit, so this row only shows where the vector word is read and does not decide the TRAPV claim.
- Emulator: [SingleStepTests m68000 v1 (vectors generated with MAME's microcoded 68000 core), TRAP.json.bin](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/v1/TRAP.json.bin). In 2,500 vectors TRAP #n reads its vector from $80 plus 4n (vector 32 plus n).
- Emulator: [Genesis Plus GX, exception vector constants](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/m68k/m68kcpu.h#L27-L39). Defines divide by zero as 5, CHK as 6, TRAPV as 7 and the TRAP base as 32. The divide-by-zero vector is covered by this emulator only.
- Emulator: [SingleStepTests m68000 (vectors generated with MAME's microcoded 68000 core), README verification status](https://github.com/SingleStepTests/m68000/blob/64b253116a3de04aaac4346c43680960dc9b67e5/README.md#L4-L10). Says every test file except TAS and TRAPV is verified good, and its author notes a trigger problem in the TRAPV vectors that may depend on the S bit. A caveat on the TRAPV row above, not support for any claim.

## Notes

The SingleStepTests README (last Evidence bullet) says the TRAPV vectors are not verified, so the TRAPV vector claim (vector 7, address $1C) does not rest on them: it also rests on the two Motorola manuals (the vector table and the TRAPV pages) and on the Genesis Plus GX constants. The CHK and TRAP claims each have two independent emulators, and the divide-by-zero claim is covered by Genesis Plus GX only. The grade stays at `emulator` for the note as a whole, with the TRAPV vector word read from $1C the part least supported by emulation.

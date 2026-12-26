| SPDX-License-Identifier: MIT
|
| Test ROM for the note z80-bus-z80-bank-register-serial-write.
| Question: in which order do the nine one-bit writes to the Z80 bank
| register at Z80 address $6000 fill 68000 address bits A23 to A15?
|
| The Z80 writes the nine bits 0,0,0,0,0,1,0,0,0 (first to ninth) and
| reads four bytes at Z80 $8100, offset $100 in the bank window. Every
| 32 KB bank of this ROM from 1 to 32 holds the tag "BK" and its bank
| number (68000 address / $8000) at offset $100, so the bytes read name
| the bank that was selected.
|   first write = A23 (the manual diagrams): bank 8, 68000 $040000
|   first write = A15 (shift in at the top): bank 32, 68000 $100000
|
| Result: the whole palette is set to one colour, so the screen shows it.
|   blue    = the test did not finish (code 0)
|   green   = bank 8 was read, as the manual diagrams give (code 1)
|   red     = bank 32 was read: the first write became A15 (code 2)
|   yellow  = any other bytes were read (code 3)
|   magenta = a 68000 exception was taken (code 4)
| The same result is written to work RAM at $FF0000 (layout in README.md).
|
| The Z80 program is written here as bytes, assembled by hand from the
| Z80 instruction set; the mnemonic is beside each line.
|
| Build with build.sh (GNU as and ld for m68k). No BIOS, game code or
| assets are used.

        .set    RESULT,     0x00FF0000      | result block in work RAM
        .set    R_MAGIC,    0               | long 'ERRT'
        .set    R_CODE,     4               | word result code
        .set    R_VECTOR,   6               | word vector number, 0 if none
        .set    R_READ,     8               | 4 bytes the Z80 read at $8100
        .set    R_SEQ,      12              | word: the nine bits written,
                                            |   first write in bit 8
        .set    R_SIZE,     14

        .set    ROM_END,    0x107FFF        | 1 MiB + 32 KiB: bank 32 is in ROM
        .set    STACK_TOP,  0x00FFFE00
        .set    VDP_DATA,   0x00C00000
        .set    VDP_CTRL,   0x00C00004
        .set    Z80_RAM,    0x00A00000
        .set    Z80_BUSREQ, 0x00A11100
        .set    Z80_RESET,  0x00A11200

        .set    Z_OUT,      0x1000          | Z80 address of the 4 bytes read
        .set    Z_DONE,     0x1004          | Z80 address of the done flag
        .set    DONE,       0xA5

        .set    BANK_MANUAL, 8              | $040000 / $8000
        .set    BANK_SHIFT, 32              | $100000 / $8000

        .set    BLUE,       0x0E00          | CRAM format: ----BBB-GGG-RRR-
        .set    GREEN,      0x00E0
        .set    RED,        0x000E
        .set    YELLOW,     0x00EE
        .set    MAGENTA,    0x0E0E

        .text
        .global start

| ---------------------------------------------------------------- vectors
        .org    0x000
        .long   STACK_TOP                   | 0: initial SSP
        .long   start                       | 1: initial PC
        .set    vn, 2
        .rept   62                          | 2..63: one stub per vector
        .long   stubs + (vn - 2) * 8
        .set    vn, vn + 1
        .endr

| ----------------------------------------------------------------- header
        .org    0x100
        .ascii  "SEGA MEGA DRIVE "          | system type (16)
        .ascii  "(C)MDER 2026.DEC"          | copyright and date (16)
        .ascii  "ERRATA TEST Z80 BANK REGISTER BIT ORDER         " | (48)
        .ascii  "ERRATA TEST Z80 BANK REGISTER BIT ORDER         " | (48)
        .ascii  "GM 00000000-00"            | serial (14)
        .word   0                           | checksum, patched by build.sh
        .ascii  "J               "          | I/O support (16)
        .long   0x00000000, ROM_END         | ROM start, end
        .long   0x00FF0000, 0x00FFFFFF      | RAM start, end
        .ascii  "            "              | no SRAM (12)
        .ascii  "            "              | modem (12)
        .ascii  "                                        " | notes (40)
        .ascii  "JUE             "          | region (16)
        .org    0x200                       | fails if the header runs past $1FF

| ------------------------------------------------------------- vector stubs
| Each stub is 8 bytes: it loads its vector number into D7 and joins
| the common handler.
stubs:
        .set    vn, 2
        .rept   62
        move.w  #vn, %d7
        bra.w   exception
        .set    vn, vn + 1
        .endr
        .if     . - stubs - 62 * 8
        .error  "vector stubs are not 8 bytes each"
        .endif

| ------------------------------------------------------------------ start
start:
        move.w  #0x2700, %sr                | supervisor, interrupts masked

        | TMSS: a console whose version register has a non-zero low
        | nibble needs 'SEGA' at $A14000 before the VDP can be used.
        | This is the only $A100xx access, made before the Z80 runs.
        move.b  0x00A10001, %d0
        andi.b  #0x0F, %d0
        beq.s   1f
        move.l  #0x53454741, 0x00A14000     | 'SEGA'
1:
        | Result block: magic, then zeros (code 0 = not finished).
        lea     RESULT, %a1
        moveq   #R_SIZE / 2 - 1, %d1
2:      clr.w   (%a1)+
        dbra    %d1, 2b
        lea     RESULT, %a1
        move.l  #0x45525254, R_MAGIC(%a1)   | 'ERRT'
        move.w  #0b000001000, R_SEQ(%a1)    | the z80_bits sequence below

        lea     VDP_CTRL, %a5
        lea     VDP_DATA, %a4
        | The reset button does not reset the VDP, so a DMA started before
        | a reset may still be running (Genesis Technical Bulletins,
        | bulletin #12). Wait until the DMA busy bit, status bit 1, is
        | clear (Genesis Software Manual, printed p.11). Reading the
        | status also clears a pending command. Control and data port
        | writes made while a DMA runs are lost; status reads stay
        | available. There is no time limit; a DMA that never ends leaves
        | code 0 (not finished) in the result block.
7:      move.w  (%a5), %d0
        btst    #1, %d0
        bne.s   7b
        | Write registers 0 to 23 in order from vdp_regs.
        lea     vdp_regs(%pc), %a0
        move.w  #0x8000, %d0                | register 0 write command
        moveq   #23, %d1
9:      move.b  (%a0)+, %d0
        move.w  %d0, (%a5)
        addi.w  #0x0100, %d0                | next register
        dbra    %d1, 9b
        move.w  #BLUE, %d0
        bsr.w   set_colour

        | Load the Z80 program (Genesis Software Manual, printed p.76:
        | bus request at $A11100, reset at $A11200). Request the bus with
        | the Z80 out of reset, wait for the grant (bit 8 reads 0), copy
        | the program, clear the result bytes, then hold reset, release
        | the bus and release reset so the Z80 starts at address 0.
        move.w  #0x0100, Z80_BUSREQ
        move.w  #0x0100, Z80_RESET
10:     btst    #0, Z80_BUSREQ
        bne.s   10b
        lea     z80_prog(%pc), %a0
        lea     Z80_RAM, %a2
        move.w  #z80_end - z80_prog - 1, %d1
11:     move.b  (%a0)+, (%a2)+
        dbra    %d1, 11b
        lea     Z80_RAM + Z_OUT, %a2
        moveq   #4, %d1                     | 4 result bytes and the flag
12:     clr.b   (%a2)+
        dbra    %d1, 12b
        move.w  #0x0000, Z80_RESET
        move.w  #0x0000, Z80_BUSREQ
        move.w  #255, %d1                   | hold reset for a while
13:     dbra    %d1, 13b
        move.w  #0x0100, Z80_RESET

        | Wait for the Z80's done flag. Each check takes the bus, reads
        | the flag and gives the bus back; a delay between checks leaves
        | the Z80 free to run. There is no time limit: if the Z80 never
        | finishes, the code stays 0 and the screen blue.
14:     move.w  #1023, %d1
15:     dbra    %d1, 15b
        move.w  #0x0100, Z80_BUSREQ
16:     btst    #0, Z80_BUSREQ
        bne.s   16b
        move.b  Z80_RAM + Z_DONE, %d0
        cmpi.b  #DONE, %d0
        beq.s   17f
        move.w  #0x0000, Z80_BUSREQ
        bra.s   14b
17:     | The bus is held from here on; the Z80 has stopped in its loop.
        lea     Z80_RAM + Z_OUT, %a2
        lea     R_READ(%a1), %a3
        moveq   #3, %d1
18:     move.b  (%a2)+, (%a3)+
        dbra    %d1, 18b

        | Classify the 4 bytes: "BK" then the bank number as a word.
        cmpi.w  #0x424B, R_READ(%a1)        | "BK"
        bne.s   other
        cmpi.w  #BANK_MANUAL, R_READ + 2(%a1)
        bne.s   19f
        move.w  #1, R_CODE(%a1)
        move.w  #GREEN, %d0
        bra.s   finish
19:     cmpi.w  #BANK_SHIFT, R_READ + 2(%a1)
        bne.s   other
        move.w  #2, R_CODE(%a1)
        move.w  #RED, %d0
        bra.s   finish
other:
        move.w  #3, R_CODE(%a1)
        move.w  #YELLOW, %d0
        bra.s   finish

| Common exception handler, D7 = vector number.
exception:
        lea     STACK_TOP, %sp              | do not return
        lea     RESULT, %a1
        move.w  %d7, R_VECTOR(%a1)
        move.w  #4, R_CODE(%a1)
        lea     VDP_CTRL, %a5
        lea     VDP_DATA, %a4
        move.w  #MAGENTA, %d0

finish:
        bsr.w   set_colour
5:      bra.s   5b                          | done: stay here

| Write D0 to all 64 CRAM entries, so whatever is on screen shows it.
set_colour:
        move.l  #0xC0000000, (%a5)          | CRAM write, address 0
        moveq   #63, %d1
6:      move.w  %d0, (%a4)
        dbra    %d1, 6b
        rts

| --------------------------------------------------------- Z80 program
| Runs from Z80 address 0. Labels below are 68000 addresses; Z80
| addresses are taken relative to z80_prog.
z80_prog:
        .byte   0xF3                        | di
        .byte   0x31, 0x00, 0x20            | ld sp,$2000
        .byte   0x21, 0x00, 0x60            | ld hl,$6000 (bank register)
        .byte   0x11                        | ld de,z80_bits
        .byte   (z80_bits - z80_prog) & 0xFF, (z80_bits - z80_prog) >> 8
        .byte   0x06, 9                     | ld b,9
z80_loop:
        .byte   0x1A                        | ld a,(de)
        .byte   0x77                        | ld (hl),a: bit 0 is the bank bit
        .byte   0x13                        | inc de
        | In a .byte list GAS gives '.' as the address of the byte being
        | emitted, so the offset byte is at '.', and the next instruction
        | at . + 1.
        .byte   0x10, (z80_loop - (. + 1)) & 0xFF | djnz z80_loop
        .byte   0x21, 0x00, 0x81            | ld hl,$8100 (window offset $100)
        .byte   0x11, Z_OUT & 0xFF, Z_OUT >> 8 | ld de,Z_OUT
        .byte   0x01, 0x04, 0x00            | ld bc,4
        .byte   0xED, 0xB0                  | ldir
        .byte   0x3E, DONE                  | ld a,DONE
        .byte   0x32, Z_DONE & 0xFF, Z_DONE >> 8 | ld (Z_DONE),a
z80_halt:
        .byte   0x18, 0xFE                  | jr z80_halt
z80_bits:                                   | first write first
        .byte   0, 0, 0, 0, 0, 1, 0, 0, 0
z80_end:
        .if     z80_end - z80_prog > Z_OUT
        .error  "Z80 program overlaps its result bytes"
        .endif
        .even

| Values for VDP registers 0 to 23 (Genesis Software Manual, register
| descriptions, printed p.12 to p.23). The whole palette is later set to
| one colour, and shadow and highlight are off, so whatever the planes,
| the window or sprites draw from VRAM, CRAM or VSRAM, every pixel shows
| that colour.
vdp_regs:
        .byte   0x04    | 0: H interrupt off, HV counter read not latched (M3 = 0)
        .byte   0x44    | 1: display on, V interrupt off, DMA off, V28, mode 5
        .byte   0x30    | 2: plane A name table $C000
        .byte   0x3C    | 3: window name table $F000
        .byte   0x07    | 4: plane B name table $E000
        .byte   0x6C    | 5: sprite table $D800
        .byte   0x00    | 6: unused
        .byte   0x00    | 7: backdrop = palette 0 colour 0
        .byte   0x00    | 8: unused
        .byte   0x00    | 9: unused
        .byte   0xFF    | 10: H interrupt counter
        .byte   0x00    | 11: no external interrupt, full-screen scroll
        .byte   0x81    | 12: H40, no interlace, no shadow/highlight
        .byte   0x3F    | 13: H scroll table $FC00
        .byte   0x00    | 14: unused
        .byte   0x02    | 15: auto-increment 2
        .byte   0x01    | 16: planes 64 x 32 cells
        .byte   0x00    | 17: window H position 0 (left edge)
        .byte   0x00    | 18: window V position 0 (top edge)
        .byte   0x00    | 19: DMA length low
        .byte   0x00    | 20: DMA length high
        .byte   0x00    | 21: DMA source low
        .byte   0x00    | 22: DMA source mid
        .byte   0x00    | 23: DMA source high, mode 68000 to VDP
vdp_regs_end:
        .if     vdp_regs_end - vdp_regs - 24
        .error  "vdp_regs needs 24 values"
        .endif

| ------------------------------------------------------------ bank tags
| Banks 1 to 32: "BK" and the bank number at offset $100 of each bank.
        .set    bk, 1
        .rept   32
        .org    bk * 0x8000 + 0x100
        .ascii  "BK"
        .word   bk
        .set    bk, bk + 1
        .endr

| --------------------------------------------------------------- padding
        .org    ROM_END + 1

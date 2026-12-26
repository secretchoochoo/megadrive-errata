| SPDX-License-Identifier: MIT
|
| Test ROM for the note vdp-vram-cram-vsram-access-word-or-long.
| Question: what do two byte writes to the VDP data port, $AB to $C00000
| and then $CD to $C00001, store in VRAM?
|
| Result: the whole palette is set to one colour, so the screen shows it.
|   blue    = the test did not finish (code 0)
|   green   = VRAM word 0 is $ABCD and words 1 to 3 are untouched, as the
|             manual's byte-access text describes (code 1)
|   red     = word 0 is $ABAB and word 1 is $CDCD: each byte write was
|             stored as a word with the byte in both halves (code 2)
|   yellow  = any other VRAM contents (code 3)
|   magenta = an exception was taken (code 4)
| The same result is written to work RAM at $FF0000 (layout in README.md).
|
| Build with build.sh (GNU as and ld for m68k). No BIOS, game code or
| assets are used.

        .set    RESULT,     0x00FF0000      | result block in work RAM
        .set    R_MAGIC,    0               | long 'ERRT'
        .set    R_CODE,     4               | word result code
        .set    R_VECTOR,   6               | word vector number, 0 if none
        .set    R_BEFORE,   8               | 4 words: VRAM $0000-$0007 before
        .set    R_AFTER,    16              | 4 words: VRAM $0000-$0007 after
        .set    R_SIZE,     24

        .set    ROM_END,    0x1FFF          | 8 KiB ROM
        .set    STACK_TOP,  0x00FFFE00
        .set    VDP_DATA,   0x00C00000
        .set    VDP_CTRL,   0x00C00004

        .set    VRAM_W0,    0x40000000      | VRAM write, address 0
        .set    VRAM_R0,    0x00000000      | VRAM read, address 0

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
        .ascii  "ERRATA TEST VDP DATA PORT BYTE WRITE            " | (48)
        .ascii  "ERRATA TEST VDP DATA PORT BYTE WRITE            " | (48)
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
        | Write registers 0 to 23 in order from vdp_regs. Register 1 sets
        | mode 5 before registers 11 to 23 are written, which mode 4
        | would ignore. Register 15 sets the auto-increment to 2.
        lea     vdp_regs(%pc), %a0
        move.w  #0x8000, %d0                | register 0 write command
        moveq   #23, %d1
9:      move.b  (%a0)+, %d0
        move.w  %d0, (%a5)
        addi.w  #0x0100, %d0                | next register
        dbra    %d1, 9b
        move.w  #BLUE, %d0
        bsr.w   set_colour

        | Known contents: VRAM $0000-$0007 = $1111 $2222 $3333 $4444,
        | written as words, then read back as the "before" values.
        move.l  #VRAM_W0, (%a5)
        move.w  #0x1111, (%a4)
        move.w  #0x2222, (%a4)
        move.w  #0x3333, (%a4)
        move.w  #0x4444, (%a4)
        lea     R_BEFORE(%a1), %a2
        bsr.w   read_vram

        | The test: set the VRAM write address to 0, then the manual's
        | byte recipe, high byte to $C00000 and low byte to $C00001.
        move.l  #VRAM_W0, (%a5)
        move.b  #0xAB, (%a4)                | byte write to $C00000
        move.b  #0xCD, 1(%a4)               | byte write to $C00001

        lea     R_AFTER(%a1), %a2
        bsr.w   read_vram

        | Compare. A "before" mismatch means the word writes themselves
        | did not land; that counts as "other" (code 3).
        lea     R_BEFORE(%a1), %a2
        lea     expect_before(%pc), %a3
        bsr.w   compare4
        bne.s   other
        lea     R_AFTER(%a1), %a2
        lea     expect_manual(%pc), %a3
        bsr.w   compare4
        bne.s   10f
        move.w  #1, R_CODE(%a1)
        move.w  #GREEN, %d0
        bra.s   finish
10:     lea     R_AFTER(%a1), %a2
        lea     expect_doubled(%pc), %a3
        bsr.w   compare4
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

| Read the 4 words at VRAM $0000 into (A2)+.
read_vram:
        move.l  #VRAM_R0, (%a5)
        moveq   #3, %d1
3:      move.w  (%a4), (%a2)+
        dbra    %d1, 3b
        rts

| Compare 4 words at (A2) with (A3). Z set if all equal.
compare4:
        moveq   #3, %d1
4:      cmpm.w  (%a2)+, (%a3)+
        dbne    %d1, 4b
        rts

| Write D0 to all 64 CRAM entries, so whatever is on screen shows it.
set_colour:
        move.l  #0xC0000000, (%a5)          | CRAM write, address 0
        moveq   #63, %d1
6:      move.w  %d0, (%a4)
        dbra    %d1, 6b
        rts

expect_before:
        .word   0x1111, 0x2222, 0x3333, 0x4444
expect_manual:                              | one word written, as the manual says
        .word   0xABCD, 0x2222, 0x3333, 0x4444
expect_doubled:                             | two words, byte in both halves
        .word   0xABAB, 0xCDCD, 0x3333, 0x4444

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

| --------------------------------------------------------------- padding
        .org    ROM_END + 1

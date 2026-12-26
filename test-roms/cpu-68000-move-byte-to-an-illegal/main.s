| SPDX-License-Identifier: MIT
|
| Test ROM for the note cpu-68000-move-byte-to-an-illegal.
| Question: does the opcode word $1040 (MOVE.B D0,A0, which has no legal
| encoding) raise the illegal instruction exception, vector 4?
|
| Result: the whole palette is set to one colour, so the screen shows it.
|   blue   = the test did not finish (code 0)
|   green  = vector 4 was taken, as the manual implies (code 1)
|   red    = no exception; the opcode ran as an instruction (code 2)
|   yellow = a different exception was taken (code 3)
| The same result is written to work RAM at $FF0000 (layout in README.md).
|
| Build with build.sh (GNU as and ld for m68k). No BIOS, game code or
| assets are used.

        .set    RESULT,     0x00FF0000      | result block in work RAM
        .set    R_MAGIC,    0               | long 'ERRT'
        .set    R_CODE,     4               | word result code
        .set    R_VECTOR,   6               | word vector number, 0 if none
        .set    R_TESTPC,   8               | long address of the test opcode
        .set    R_A0,       12              | long A0 after the opcode (code 2)
        .set    R_FRAME,    16              | 3 words: SR, stacked PC (long)
        .set    R_SIZE,     22

        .set    ROM_END,    0x1FFF          | 8 KiB ROM
        .set    STACK_TOP,  0x00FFFE00
        .set    VDP_DATA,   0x00C00000
        .set    VDP_CTRL,   0x00C00004

        .set    BLUE,       0x0E00          | CRAM format: ----BBB-GGG-RRR-
        .set    GREEN,      0x00E0
        .set    RED,        0x000E
        .set    YELLOW,     0x00EE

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
        .ascii  "ERRATA TEST MOVE.B TO AN                        " | (48)
        .ascii  "ERRATA TEST MOVE.B TO AN                        " | (48)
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

        | VDP setup. The reset button does not reset the VDP, so every
        | register is written; nothing left by earlier software is used.
        lea     VDP_CTRL, %a5
        lea     VDP_DATA, %a4
        | The reset button does not reset the VDP, so a DMA started before
        | a reset may still be running (Genesis Technical Bulletins,
        | bulletin #12). Wait until the DMA busy bit, status bit 1, is
        | clear (Genesis Software Manual, printed p.11). Reading the
        | status also clears a pending command. Control and data port
        | writes made while a DMA runs are lost; status reads stay
        | available. There is no time limit: any real DMA finishes, in a
        | time that depends on its length and type, and one that never
        | ends leaves code 0 (not finished) in the result block above,
        | with the opcode not run.
7:      move.w  (%a5), %d0
        btst    #1, %d0
        bne.s   7b
        | Write registers 0 to 23 in order from vdp_regs. Register 1 sets
        | mode 5 before registers 11 to 23 are written, which mode 4
        | would ignore.
        lea     vdp_regs(%pc), %a0
        move.w  #0x8000, %d0                | register 0 write command
        moveq   #23, %d1
9:      move.b  (%a0)+, %d0
        move.w  %d0, (%a5)
        addi.w  #0x0100, %d0                | next register
        dbra    %d1, 9b
        move.w  #BLUE, %d0
        bsr.w   set_colour

        | The test. D0 and A0 hold known values first.
        move.l  #0x000000AA, %d0
        movea.l #0x12345678, %a0
        move.l  #test_op, R_TESTPC(%a1)
test_op:
        .word   0x1040                      | MOVE.B D0,A0: no legal encoding

        | Reaching here means no exception was taken.
        move.l  %a0, R_A0(%a1)
        move.w  #2, R_CODE(%a1)
        move.w  #RED, %d0
        bra.s   finish

| Common exception handler, D7 = vector number.
exception:
        lea     RESULT, %a1
        move.w  %d7, R_VECTOR(%a1)
        lea     R_FRAME(%a1), %a2
        movea.l %sp, %a3
        moveq   #2, %d1                     | SR and PC: the vector 4 frame
3:      move.w  (%a3)+, (%a2)+
        dbra    %d1, 3b
        lea     STACK_TOP, %sp              | do not return to the opcode
        lea     VDP_CTRL, %a5
        lea     VDP_DATA, %a4
        cmpi.w  #4, %d7
        bne.s   4f
        move.w  #1, R_CODE(%a1)
        move.w  #GREEN, %d0
        bra.s   finish
4:      move.w  #3, R_CODE(%a1)
        move.w  #YELLOW, %d0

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

| Values for VDP registers 0 to 23 (Genesis Software Manual, register
| descriptions, printed p.12 to p.23). The whole palette is later set to
| one colour, and shadow and highlight are off, so whatever the planes,
| the window (wherever registers 17 and 18 place it) or sprites draw from VRAM, CRAM or VSRAM left before a reset,
| every pixel shows that colour.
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

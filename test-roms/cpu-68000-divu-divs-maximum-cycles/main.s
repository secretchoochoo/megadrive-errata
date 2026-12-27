| SPDX-License-Identifier: MIT
|
| Test ROM for the note cpu-68000-divu-divs-maximum-cycles.
| Question: does the time of DIVU and DIVS depend on the operands, by
| much more than the manual's "less than 10 percent" between best and
| worst case (manual: DIVU 140 and DIVS 158 clock periods with a data
| register source)?
|
| Method: seven loops run for 30 frames each, counted by the vertical
| interrupt. Each loop reloads the dividend and then runs one item:
| nothing (base), one NOP, two NOPs, or one DIVU or DIVS with a data
| register source and operands that the emulators make the slowest or
| the fastest case without overflow. The NOP loops turn iteration counts
| into clock periods (a NOP is 4), and the two-NOP loop checks that scale.
|   DIVU slow: $00000000 / $0001   DIVU fast: $FFFEFFFF / $FFFF
|   DIVS slow: $FFFFFFFF / $7FFF   DIVS fast: $00007FFF / $0001
|
| Result: the whole palette is set to one colour, so the screen shows it.
|   blue    = the test did not finish (code 0)
|   green   = for both instructions the slow and fast cases differ by
|             less than the threshold (DIVU 37, DIVS 25 clock periods):
|             the manual's near-constant time (code 1)
|   red     = both differ by more, and all four times are within 3 clock
|             periods of the emulators' 136, 76, 156 and 122 (code 2)
|   yellow  = both differ by more, but the times do not match those
|             four values (code 3)
|   cyan    = one instruction differs by more and the other does not
|             (code 6)
|   magenta = an unexpected 68000 exception was taken (code 4)
|   white   = the control failed: a count is too small or the NOP scale
|             is wrong, so the timing cannot be trusted (code 5)
| The same result and the raw counts are written to work RAM at $FF0000
| (layout in README.md).
|
| Build with build.sh (GNU as and ld for m68k). No BIOS, game code or
| assets are used.

        .set    RESULT,     0x00FF0000      | result block in work RAM
        .set    R_MAGIC,    0               | long 'ERRT'
        .set    R_CODE,     4               | word result code
        .set    R_VECTOR,   6               | word vector number, 0 if none
        .set    R_FRAMES,   8               | word frames per loop
        .set    R_VERSION,  10              | word version register byte
        .set    R_CBASE,    12              | long iterations, base loop
        .set    R_CNOP,     16              | long iterations, one NOP
        .set    R_CNOP2,    20              | long iterations, two NOPs
        .set    R_CUS,      24              | long iterations, DIVU slow
        .set    R_CUF,      28              | long iterations, DIVU fast
        .set    R_CSS,      32              | long iterations, DIVS slow
        .set    R_CSF,      36              | long iterations, DIVS fast
        .set    R_XNOP2,    40              | word two NOPs, clock periods x16
        .set    R_XUS,      42              | word DIVU slow, x16
        .set    R_XUF,      44              | word DIVU fast, x16
        .set    R_XSS,      46              | word DIVS slow, x16
        .set    R_XSF,      48              | word DIVS fast, x16
        .set    R_SPREADU,  50              | word DIVU slow minus fast, x16, signed
        .set    R_SPREADS,  52              | word DIVS slow minus fast, x16, signed
        .set    R_SIZE,     54

        .set    FRAMES,     30              | frames per loop
        .set    MINCOUNT,   1000            | smaller counts fail the control
        .set    FRAMECNT,   0x00FFFF00      | word, incremented by the V interrupt

        .set    ROM_END,    0x1FFF          | 8 KiB ROM
        .set    STACK_TOP,  0x00FFFE00
        .set    VDP_DATA,   0x00C00000
        .set    VDP_CTRL,   0x00C00004
        .set    Z80_BUSREQ, 0x00A11100
        .set    Z80_RESET,  0x00A11200

        .set    BLUE,       0x0E00          | CRAM format: ----BBB-GGG-RRR-
        .set    GREEN,      0x00E0
        .set    RED,        0x000E
        .set    YELLOW,     0x00EE
        .set    MAGENTA,    0x0E0E
        .set    WHITE,      0x0EEE
        .set    CYAN,       0x0EE0

        | Classification bounds, clock periods x16.
        .set    SPLIT_U,    37 * 16         | DIVU: manual spread 14 at most, emulators 60
        .set    SPLIT_S,    25 * 16         | DIVS: manual spread 15 at most, emulators 34
        .set    NEAR,       3 * 16          | match to an emulator value

        .text
        .global start

| ---------------------------------------------------------------- vectors
| Vector 30 (level 6, the V interrupt) goes to the frame counter. Every
| other vector has its own stub; vector 5 (divide by zero) is one of
| them, and no operand here is zero.
        .org    0x000
        .long   STACK_TOP                   | 0: initial SSP
        .long   start                       | 1: initial PC
        .set    vn, 2
        .rept   62                          | 2..63
        .if     vn == 30
        .long   vint
        .else
        .long   stubs + (vn - 2) * 8
        .endif
        .set    vn, vn + 1
        .endr

| ----------------------------------------------------------------- header
        .org    0x100
        .ascii  "SEGA MEGA DRIVE "          | system type (16)
        .ascii  "(C)MDER 2026.DEC"          | copyright and date (16)
        .ascii  "ERRATA TEST DIVU AND DIVS CYCLES                " | (48)
        .ascii  "ERRATA TEST DIVU AND DIVS CYCLES                " | (48)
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
| the common handler. Stubs exist for every vector from 2 to 63, also
| for those the table sends elsewhere.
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

| V interrupt: count frames.
vint:
        addq.w  #1, FRAMECNT
        rte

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
        move.w  #FRAMES, R_FRAMES(%a1)
        moveq   #0, %d0
        move.b  0x00A10001, %d0
        move.w  %d0, R_VERSION(%a1)
        clr.w   FRAMECNT

        | Hold the Z80 in reset and leave its bus to it, so it makes no
        | access to the 68000 bus during the timing (Genesis Software
        | Manual, printed p.76).
        move.w  #0x0000, Z80_RESET
        move.w  #0x0000, Z80_BUSREQ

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

        | Timing. The V interrupt is on (register 1) and the mask lets
        | level 6 through. Each loop leaves its count in D2.
        move.w  #0x2500, %sr
        bsr.w   loop_base
        move.l  %d2, R_CBASE(%a1)
        bsr.w   loop_nop
        move.l  %d2, R_CNOP(%a1)
        bsr.w   loop_nop2
        move.l  %d2, R_CNOP2(%a1)
        moveq   #0, %d4                     | DIVU slow: quotient 0
        moveq   #1, %d5
        bsr.w   loop_divu
        move.l  %d2, R_CUS(%a1)
        move.l  #0xFFFEFFFF, %d4            | DIVU fast: quotient $FFFF
        move.l  #0x0000FFFF, %d5
        bsr.w   loop_divu
        move.l  %d2, R_CUF(%a1)
        moveq   #-1, %d4                    | DIVS slow: -1 / 32767, quotient 0
        move.l  #0x00007FFF, %d5
        bsr.w   loop_divs
        move.l  %d2, R_CSS(%a1)
        move.l  #0x00007FFF, %d4            | DIVS fast: 32767 / 1
        moveq   #1, %d5
        bsr.w   loop_divs
        move.l  %d2, R_CSF(%a1)
        move.w  #0x2700, %sr
        move.w  #0x8144, (%a5)              | register 1: V interrupt off

        | Convert. With C a count, R(C) = $FFFFFFFF / C is proportional
        | to the time of one iteration. One NOP adds 4 clock periods, so
        | an item's time in clock periods x16 is
        | 64 * (R(item) - R(base)) / (R(one NOP) - R(base)).
        | Time spent in the V interrupt, and any other delay that grows
        | with elapsed time, scales every loop alike and cancels.
        lea     R_CBASE(%a1), %a0
        moveq   #6, %d1                     | seven counts
3:      cmpi.l  #MINCOUNT, (%a0)+
        bcs.w   control_failed
        dbra    %d1, 3b
        move.l  R_CBASE(%a1), %d0
        bsr.w   recip
        move.l  %d0, %d4                    | D4 = R(base)
        move.l  R_CNOP(%a1), %d0
        bsr.w   recip
        sub.l   %d4, %d0
        ble.w   control_failed              | one NOP must slow the loop
        move.l  %d0, %d5                    | D5 = 4-clock step
        lea     R_CNOP2(%a1), %a0           | counts: two NOPs, then the divides
        lea     R_XNOP2(%a1), %a3
        moveq   #4, %d3                     | five items
4:      move.l  (%a0)+, %d0
        bsr.w   item_x16
        move.w  %d0, (%a3)+
        dbra    %d3, 4b

        | Control: two NOPs must come out at 8 clock periods, within
        | half a clock period (x16: 120 to 136).
        move.w  R_XNOP2(%a1), %d0
        cmpi.w  #120, %d0
        bcs.w   control_failed
        cmpi.w  #136, %d0
        bhi.w   control_failed

        | Spreads, slow minus fast. D2 bit 0: DIVU spread at or above its
        | split; bit 1: the same for DIVS.
        moveq   #0, %d2
        move.w  R_XUS(%a1), %d0
        sub.w   R_XUF(%a1), %d0
        move.w  %d0, R_SPREADU(%a1)
        cmpi.w  #SPLIT_U, %d0
        blt.s   5f
        bset    #0, %d2
5:      move.w  R_XSS(%a1), %d0
        sub.w   R_XSF(%a1), %d0
        move.w  %d0, R_SPREADS(%a1)
        cmpi.w  #SPLIT_S, %d0
        blt.s   6f
        bset    #1, %d2
6:      tst.b   %d2
        beq.s   res_manual
        cmpi.b  #3, %d2
        bne.s   res_mixed
        | Both depend on the operands: compare with the emulator values.
        lea     R_XUS(%a1), %a0
        lea     emu_x16(%pc), %a3
        moveq   #3, %d3
7:      move.w  (%a0)+, %d0
        sub.w   (%a3)+, %d0
        bpl.s   8f
        neg.w   %d0
8:      cmpi.w  #NEAR, %d0
        bhi.s   res_other
        dbra    %d3, 7b
        move.w  #2, R_CODE(%a1)
        move.w  #RED, %d0
        bra.w   finish
res_manual:
        move.w  #1, R_CODE(%a1)
        move.w  #GREEN, %d0
        bra.w   finish
res_mixed:
        move.w  #6, R_CODE(%a1)
        move.w  #CYAN, %d0
        bra.w   finish
res_other:
        move.w  #3, R_CODE(%a1)
        move.w  #YELLOW, %d0
        bra.w   finish

| The emulators' times, clock periods x16, in the order DIVU slow, DIVU
| fast, DIVS slow, DIVS fast (see README.md for the sources).
emu_x16:
        .word   136 * 16, 76 * 16, 156 * 16, 122 * 16

control_failed:
        lea     RESULT, %a1
        move.w  #5, R_CODE(%a1)
        move.w  #WHITE, %d0
        bra.w   finish

| --------------------------------------------------------- timed loops
| Each loop waits for a frame to begin, then runs until FRAMES more V
| interrupts have been counted, adding 1 to D2 per iteration. Every
| iteration reloads D0 from D4 (the dividend), so each divide sees the
| same operands; D5 holds the divisor. The loops differ only in the item
| passed to the macro.
        .macro  TIMED name, item1="", item2=""
\name:
        bsr.w   sync_frame
1:      move.l  %d4, %d0
        \item1
        \item2
        addq.l  #1, %d2
        cmp.w   (%a2), %d3
        bne.s   1b
        rts
        .endm

        TIMED   loop_base
        TIMED   loop_nop,  "nop"
        TIMED   loop_nop2, "nop", "nop"
        TIMED   loop_divu, "divu.w %d5, %d0"
        TIMED   loop_divs, "divs.w %d5, %d0"

| Wait for the next V interrupt; return A2 = frame counter, D3 = the
| count at which the loop stops, D2 = 0.
sync_frame:
        lea     FRAMECNT, %a2
        move.w  (%a2), %d0
1:      cmp.w   (%a2), %d0
        beq.s   1b
        move.w  (%a2), %d3
        addi.w  #FRAMES, %d3
        moveq   #0, %d2
        rts

| ----------------------------------------------------------- arithmetic
| D0 = $FFFFFFFF / D0 (D0 at least MINCOUNT). Uses D1, D6, D7.
recip:
        move.l  %d0, %d1
        moveq   #-1, %d0
        bra.s   udiv32

| D0 = item time x16 from its count in D0, with D4 = R(base) and
| D5 = R(one NOP) - R(base). An item faster than the base loop fails
| the control. Uses D1, D6, D7.
item_x16:
        bsr.s   recip
        sub.l   %d4, %d0
        bcs.w   control_failed
        lsl.l   #6, %d0                     | fits: R is under 2^23
        move.l  %d5, %d1
        bsr.s   udiv32
        cmpi.l  #0xFFFF, %d0
        bls.s   1f
        move.l  #0xFFFF, %d0
1:      rts

| Unsigned 32-bit division by shift and subtract: D0 / D1, quotient in
| D0, remainder in D1. D1 must not be 0. Uses D6, D7.
udiv32:
        moveq   #0, %d6                     | partial remainder
        moveq   #31, %d7
1:      add.l   %d0, %d0                    | next dividend bit into X
        addx.l  %d6, %d6
        cmp.l   %d1, %d6
        bcs.s   2f
        sub.l   %d1, %d6
        addq.l  #1, %d0                     | quotient bit
2:      dbra    %d7, 1b
        move.l  %d6, %d1
        rts

| Common exception handler, D7 = vector number.
exception:
        move.w  #0x2700, %sr
        lea     STACK_TOP, %sp
        lea     RESULT, %a1
        lea     VDP_CTRL, %a5
        lea     VDP_DATA, %a4
        move.w  %d7, R_VECTOR(%a1)
        move.w  #4, R_CODE(%a1)
        move.w  #0x8144, (%a5)              | register 1: V interrupt off
        move.w  #MAGENTA, %d0

finish:
        bsr.w   set_colour
8:      bra.s   8b                          | done: stay here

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
        .byte   0x64    | 1: display on, V interrupt on, DMA off, V28, mode 5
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

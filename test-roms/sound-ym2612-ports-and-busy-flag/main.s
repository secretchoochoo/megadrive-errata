| SPDX-License-Identifier: MIT
|
| Test ROM for the note sound-ym2612-ports-and-busy-flag.
| Question: does a read of FM chip address 1, 2 or 3 ($A04001 to $A04003
| from the 68000) return the live status byte, as the manual says a read
| of any of the four addresses does?
|
| Method: timer A is run until its overflow flag (status bit 0) is seen
| at address 0. Phase A reads addresses 1 to 3 with the flag set. The
| flag is then cleared through register 27H and, without another read of
| address 0, phase B reads addresses 1 to 3 again. Bit 0 of each read:
|   live status:              phase A 1, phase B 0
|   always 0:                 phase A 0, phase B 0
|   copy of the last address 0 read: phase A 1, phase B 1
|
| Result: the whole palette is set to one colour, so the screen shows it.
|   blue    = the test did not finish (code 0)
|   green   = addresses 1 to 3 all return the live status, as the manual
|             says (code 1)
|   red     = addresses 1 to 3 all read 0 (code 2)
|   yellow  = addresses 1 to 3 all repeat the last address 0 status
|             (code 3)
|   magenta = a 68000 exception was taken (code 4)
|   white   = the control failed: the flag was never seen at address 0,
|             or address 0 still showed it after the reset (code 5)
|   cyan    = the three addresses do not all behave alike, or bit 0 was
|             0 then 1 (code 6)
| The same result and every byte read are written to work RAM at $FF0000
| (layout in README.md).
|
| Build with build.sh (GNU as and ld for m68k). No BIOS, game code or
| assets are used.

        .set    RESULT,     0x00FF0000      | result block in work RAM
        .set    R_MAGIC,    0               | long 'ERRT'
        .set    R_CODE,     4               | word result code
        .set    R_VECTOR,   6               | word vector number, 0 if none
        .set    R_POLLS,    8               | word address 0 reads until the flag
        .set    R_A0,       10              | byte address 0, flag seen
        .set    R_A1,       11              | bytes addresses 1, 2, 3, phase A
        .set    R_B0,       14              | byte address 0, read after phase B
        .set    R_B1,       15              | bytes addresses 1, 2, 3, phase B
        .set    R_SIZE,     18

        .set    ROM_END,    0x1FFF          | 8 KiB ROM
        .set    STACK_TOP,  0x00FFFE00
        .set    VDP_DATA,   0x00C00000
        .set    VDP_CTRL,   0x00C00004
        .set    Z80_RAM,    0x00A00000
        .set    Z80_BUSREQ, 0x00A11100
        .set    Z80_RESET,  0x00A11200
        .set    FM,         0x00A04000      | FM chip address 0

        .set    BLUE,       0x0E00          | CRAM format: ----BBB-GGG-RRR-
        .set    GREEN,      0x00E0
        .set    RED,        0x000E
        .set    YELLOW,     0x00EE
        .set    MAGENTA,    0x0E0E
        .set    WHITE,      0x0EEE
        .set    CYAN,       0x0EE0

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
        .ascii  "ERRATA TEST FM STATUS READ ADDRESSES            " | (48)
        .ascii  "ERRATA TEST FM STATUS READ ADDRESSES            " | (48)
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

        | Park the Z80 and reset the FM chip (Genesis Software Manual,
        | printed p.76; Technical Overview p.91: the Z80 reset also clears
        | the FM chip). Request the bus, wait for the grant, write a
        | Z80 loop "jr $" ($18 $FE) at Z80 address 0, pulse the reset,
        | then wait for the grant again. The bus stays held, as the
        | 68000 needs it to reach the FM chip.
        move.w  #0x0100, Z80_BUSREQ
        move.w  #0x0100, Z80_RESET
10:     btst    #0, Z80_BUSREQ
        bne.s   10b
        move.b  #0x18, Z80_RAM
        move.b  #0xFE, Z80_RAM + 1
        move.w  #0x0000, Z80_RESET
        move.w  #255, %d1                   | hold reset for a while
11:     dbra    %d1, 11b
        move.w  #0x0100, Z80_RESET
12:     btst    #0, Z80_BUSREQ
        bne.s   12b

        lea     FM, %a3
        | Timer A (Technical Overview p.103 to p.105): flags reset and
        | timers stopped, period value $3F0 (registers 24H = $FC, 25H = 0,
        | 16 steps of about 18 us), then 27H = $05: load and enable
        | timer A, channel 3 in normal mode.
        move.w  #0x2730, %d0
        bsr.w   fm_write
        move.w  #0x24FC, %d0
        bsr.w   fm_write
        move.w  #0x2500, %d0
        bsr.w   fm_write
        move.w  #0x2705, %d0
        bsr.w   fm_write

        | Read address 0 until bit 0 (timer A overflow) is set, at most
        | 65535 reads (well over 100 timer A periods).
        moveq   #0, %d2
13:     addq.w  #1, %d2
        beq.w   control_failed              | 65536th read: give up
        move.b  (%a3), %d0
        btst    #0, %d0
        beq.s   13b
        move.w  %d2, R_POLLS(%a1)
        move.b  %d0, R_A0(%a1)

        | Phase A: the flag is set. Read addresses 1, 2, 3.
        move.b  1(%a3), R_A1(%a1)
        move.b  2(%a3), R_A1 + 1(%a1)
        move.b  3(%a3), R_A1 + 2(%a1)

        | Clear the timer A flag and stop the timer: 27H = $10. The busy
        | check inside fm_write reads address 0 while the flag is still
        | set. After the write, address 0 is not read until phase B ends.
        move.w  #0x2710, %d0
        bsr.w   fm_write
        move.w  #1023, %d1                  | about 1.3 ms for the write to act
14:     dbra    %d1, 14b

        | Phase B: the flag is clear. Read addresses 1, 2, 3, then 0.
        move.b  1(%a3), R_B1(%a1)
        move.b  2(%a3), R_B1 + 1(%a1)
        move.b  3(%a3), R_B1 + 2(%a1)
        move.b  (%a3), %d0
        move.b  %d0, R_B0(%a1)
        btst    #0, %d0
        bne.s   control_failed

        | Classify each address by bit 0 in phase A and phase B:
        | class = A * 2 + B: 2 live, 0 always 0, 3 last address 0
        | status, 1 other. D3 = class of address 1; D4 counts mismatches.
        moveq   #0, %d4
        moveq   #2, %d5                     | 3 addresses
        moveq   #0, %d6                     | index 0, 1, 2
15:     moveq   #0, %d0
        move.b  R_A1(%a1, %d6.w), %d0
        andi.b  #1, %d0
        add.b   %d0, %d0
        move.b  R_B1(%a1, %d6.w), %d1
        andi.b  #1, %d1
        or.b    %d1, %d0
        tst.w   %d6
        bne.s   16f
        move.b  %d0, %d3
16:     cmp.b   %d3, %d0
        beq.s   17f
        addq.w  #1, %d4
17:     addq.w  #1, %d6
        dbra    %d5, 15b
        tst.w   %d4
        bne.s   mixed
        cmpi.b  #2, %d3
        bne.s   18f
        move.w  #1, R_CODE(%a1)
        move.w  #GREEN, %d0
        bra.s   finish
18:     tst.b   %d3
        bne.s   19f
        move.w  #2, R_CODE(%a1)
        move.w  #RED, %d0
        bra.s   finish
19:     cmpi.b  #3, %d3
        bne.s   mixed
        move.w  #3, R_CODE(%a1)
        move.w  #YELLOW, %d0
        bra.s   finish
mixed:
        move.w  #6, R_CODE(%a1)
        move.w  #CYAN, %d0
        bra.s   finish
control_failed:
        move.w  #5, R_CODE(%a1)
        move.w  #WHITE, %d0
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

| Write FM part I register D0 high byte with value D0 low byte. Waits
| for status bit 7 (busy) at address 0 to read 0, at most 1024 reads,
| then writes the register number to address 0 and the value to
| address 1. Uses D1.
fm_write:
        move.w  #1023, %d1
20:     btst    #7, (%a3)
        dbeq    %d1, 20b
        move.w  %d0, %d1
        lsr.w   #8, %d1
        move.b  %d1, (%a3)
        move.b  %d0, 1(%a3)
        rts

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

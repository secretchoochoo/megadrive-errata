| SPDX-License-Identifier: MIT
|
| Test ROM for the note vdp-dma-bytes-per-blanked-h40-line.
| Question: with the display disabled in 40-cell mode, how many bytes per
| line does a 68000-memory-to-VRAM DMA move: 205, as the manuals' table
| lists, or 204?
|
| Method: the 68000 is held off the bus while such a DMA runs, so the
| time from the DMA start to the moment the 68000 runs again grows with
| the DMA length. Three DMAs of 1,020, 11,220 and 21,420 words (about
| 10, 110 and 210 lines) each start at the beginning of line 4. When the
| 68000 resumes it reads the V counter and counts loop iterations until
| the V counter changes. A calibration run of the same loop over 64
| lines turns the count into a fraction of a line. The rate is the
| difference in bytes between two DMAs divided by the difference in
| their times, so the fixed start and end delays cancel.
|
| Result: the whole palette is set to one colour, so the screen shows it.
|   blue    = the test did not finish (code 0)
|   green   = 204.5 to 205.5 bytes per line: the manuals' 205 (code 1)
|   red     = 203.5 to 204.5 bytes per line: 204, as the emulators give
|             (code 2)
|   yellow  = any other rate, including a DMA that ends outside the
|             window of lines 4 to 224 (code 3)
|   cyan    = the DMA does not hold the 68000: the long DMA keeps it off
|             the bus less than one line longer than the short one
|             (code 6)
|   magenta = an unexpected 68000 exception was taken (code 4)
|   white   = the control failed: the calibration count is out of range,
|             or the rates from the long and the middle DMA disagree by
|             more than 0.75 bytes per line (code 5)
| The same result and the raw values are written to work RAM at $FF0000
| (layout in README.md).
|
| Build with build.sh (GNU as and ld for m68k). No BIOS, game code or
| assets are used.

        .set    RESULT,     0x00FF0000      | result block in work RAM
        .set    R_MAGIC,    0               | long 'ERRT'
        .set    R_CODE,     4               | word result code
        .set    R_VECTOR,   6               | word vector number, 0 if none
        .set    R_N64,      8               | word loop iterations in 64 lines
        .set    R_VERSION,  10              | word version register byte
        .set    R_VEND,     12              | 3 x (word V counter at the end,
                                            |      word loop iterations until it changed)
        .set    R_E,        24              | 3 longs: times in lines x N64
        .set    R_RATE,     36              | word rate, long and short DMA, bytes per line x100
        .set    R_RATE01,   38              | word rate, middle and short DMA, x100
        .set    R_SIZE,     40

        .set    W0,         1020            | DMA lengths in words
        .set    W1,         11220
        .set    W2,         21420
        .set    DL02,       (W2 - W0) * 2   | 40800 bytes
        .set    DL01,       (W1 - W0) * 2   | 20400 bytes
        .set    START_V,    4               | each DMA starts as line 4 begins
        .set    LAST_V,     0xE0            | a later end is outside the window:
                                            | up to $E0 the V counter has not yet
                                            | jumped back in NTSC or PAL
        .set    DMA_SRC,    0x00FF0000      | source: work RAM
        .set    CMDRAM,     0x00FFFF00      | word: second DMA command word
        .set    N64_MIN,    256             | calibration bounds
        .set    N64_MAX,    8192
        .set    AGREE,      75              | rate agreement, bytes per line x100

        .set    ROM_END,    0x1FFF          | 8 KiB ROM
        .set    STACK_TOP,  0x00FFFE00
        .set    VDP_DATA,   0x00C00000
        .set    VDP_CTRL,   0x00C00004
        .set    VDP_HV,     0x00C00008      | byte: V counter
        .set    Z80_BUSREQ, 0x00A11100
        .set    Z80_RESET,  0x00A11200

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
        .ascii  "ERRATA TEST DMA BYTES PER BLANKED H40 LINE      " | (48)
        .ascii  "ERRATA TEST DMA BYTES PER BLANKED H40 LINE      " | (48)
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
        moveq   #0, %d0
        move.b  0x00A10001, %d0
        move.w  %d0, R_VERSION(%a1)

        | Hold the Z80 in reset and leave its bus to it, so it makes no
        | access to the 68000 bus during the test (Genesis Software
        | Manual, printed p.76).
        move.w  #0x0000, Z80_RESET
        move.w  #0x0000, Z80_BUSREQ

        lea     VDP_CTRL, %a5
        lea     VDP_DATA, %a4
        lea     VDP_HV, %a0
        | The reset button does not reset the VDP, so a DMA started before
        | a reset may still be running (Genesis Technical Bulletins,
        | bulletin #12). Wait until the DMA busy bit, status bit 1, is
        | clear (Genesis Software Manual, printed p.11). Reading the
        | status also clears a pending command. Control and data port
        | writes made while a DMA runs are lost; status reads stay
        | available. There is no time limit; a DMA that never ends leaves
        | code 0 (not finished) in the result block.
        bsr.w   dma_wait
        | Write registers 0 to 23 in order from vdp_regs.
        lea     vdp_regs(%pc), %a2
        move.w  #0x8000, %d0                | register 0 write command
        moveq   #23, %d1
9:      move.b  (%a2)+, %d0
        move.w  %d0, (%a5)
        addi.w  #0x0100, %d0                | next register
        dbra    %d1, 9b
        move.w  #BLUE, %d0
        bsr.w   set_colour

        | The second DMA command word is written from work RAM.
        lea     CMDRAM, %a3
        move.w  #0x0080, (%a3)              | VRAM write with DMA, address 0

        | Calibration: loop iterations from the start of line 4 to the
        | start of line 68. The loop is the same as the one after each DMA.
        bsr.w   wait_line
        moveq   #0, %d2
        moveq   #START_V + 64, %d1
3:      addq.w  #1, %d2
        cmp.b   (%a0), %d1
        bne.s   3b
        move.w  %d2, R_N64(%a1)

        | The three DMAs.
        lea     R_VEND(%a1), %a2
        move.w  #W0, %d0
        bsr.w   dma_run
        move.w  #W1, %d0
        bsr.w   dma_run
        move.w  #W2, %d0
        bsr.w   dma_run
        bsr.w   dma_wait
        move.w  #0x8144, (%a5)              | register 1: display on, DMA off

        | Calibration bounds.
        move.w  R_N64(%a1), %d5
        cmpi.w  #N64_MIN, %d5
        bcs.w   control_failed
        cmpi.w  #N64_MAX, %d5
        bhi.w   control_failed

        | Each DMA must end inside the window, lines 4 to LAST_V.
        lea     R_VEND(%a1), %a2
        moveq   #2, %d3
4:      move.w  (%a2), %d0
        cmpi.w  #START_V, %d0
        bcs.w   other_rate
        cmpi.w  #LAST_V, %d0
        bhi.w   other_rate
        addq.l  #4, %a2
        dbra    %d3, 4b

        | Times: E = (V end + 1 - START_V) * N64 - 64 * iterations, the
        | time from the start of line 4 to the 68000's return in lines
        | x N64.
        lea     R_VEND(%a1), %a2
        lea     R_E(%a1), %a3
        moveq   #2, %d3
5:      move.w  (%a2)+, %d0
        subq.w  #START_V - 1, %d0
        mulu.w  %d5, %d0
        moveq   #0, %d1
        move.w  (%a2)+, %d1
        lsl.l   #6, %d1
        sub.l   %d1, %d0
        move.l  %d0, (%a3)+
        dbra    %d3, 5b

        | The long DMA must hold the 68000 at least one line longer than
        | the short one; otherwise the DMA does not hold it (cyan).
        move.l  R_E + 8(%a1), %d4
        sub.l   R_E(%a1), %d4               | D4 = E2 - E0
        moveq   #0, %d0
        move.w  %d5, %d0
        cmp.l   %d0, %d4
        bge.s   10f
        move.w  #6, R_CODE(%a1)
        move.w  #CYAN, %d0
        bra.w   finish
10:

        | Rates, bytes per line x100.
        move.w  #DL02, %d0
        mulu.w  %d5, %d0
        move.l  %d4, %d1
        bsr.w   rate_x100
        move.w  %d0, R_RATE(%a1)
        move.l  R_E + 4(%a1), %d4
        sub.l   R_E(%a1), %d4               | D4 = E1 - E0
        ble.w   control_failed
        move.w  #DL01, %d0
        mulu.w  %d5, %d0
        move.l  %d4, %d1
        bsr.w   rate_x100
        move.w  %d0, R_RATE01(%a1)

        | The two rates must agree.
        sub.w   R_RATE(%a1), %d0
        bpl.s   6f
        neg.w   %d0
6:      cmpi.w  #AGREE, %d0
        bhi.w   control_failed

        | Classify the rate from the long and short DMA.
        move.w  R_RATE(%a1), %d0
        cmpi.w  #20350, %d0
        bcs.s   other_rate
        cmpi.w  #20450, %d0
        bcs.s   7f                          | 203.5 to 204.5
        cmpi.w  #20550, %d0
        bcs.s   8f                          | 204.5 to 205.5
other_rate:
        lea     RESULT, %a1
        move.w  #3, R_CODE(%a1)
        move.w  #YELLOW, %d0
        bra.w   finish
7:      move.w  #2, R_CODE(%a1)
        move.w  #RED, %d0
        bra.w   finish
8:      move.w  #1, R_CODE(%a1)
        move.w  #GREEN, %d0
        bra.w   finish

control_failed:
        lea     RESULT, %a1
        move.w  #5, R_CODE(%a1)
        move.w  #WHITE, %d0
        bra.w   finish

| ------------------------------------------------------------ the DMA run
| D0 = length in words. Sets up a 68000-memory-to-VRAM DMA from work RAM
| to VRAM address 0, starts it as line 4 begins, and after it stores the
| V counter and the loop iterations until the V counter changed at (A2)+.
dma_run:
        move.w  %d0, %d1
        bsr.w   dma_wait
        move.w  %d1, %d6
        andi.w  #0x00FF, %d6
        ori.w   #0x9300, %d6                | register 19: length low
        move.w  %d6, (%a5)
        move.w  %d1, %d6
        lsr.w   #8, %d6
        ori.w   #0x9400, %d6                | register 20: length high
        move.w  %d6, (%a5)
        move.w  #0x9500 + ((DMA_SRC >> 1) & 0xFF), (%a5)  | register 21
        move.w  #0x9600 + ((DMA_SRC >> 9) & 0xFF), (%a5)  | register 22
        move.w  #0x9700 + ((DMA_SRC >> 17) & 0x7F), (%a5) | register 23
        move.w  #0x4000, %d6                | first command word
        bsr.s   wait_line
        move.w  %d6, (%a5)
        move.w  (%a3), (%a5)                | second word: the DMA starts
        | The 68000 runs again here.
        move.b  (%a0), %d1
        moveq   #0, %d2
1:      addq.w  #1, %d2
        cmp.b   (%a0), %d1
        beq.s   1b
        andi.w  #0x00FF, %d1
        move.w  %d1, (%a2)+
        move.w  %d2, (%a2)+
        rts

| Return as line START_V begins. The V counter reads 3 only once per
| frame in both NTSC and PAL 28-cell modes, so the wait is for the
| change from 3 to 4.
wait_line:
        moveq   #START_V - 1, %d7
1:      cmp.b   (%a0), %d7
        bne.s   1b
2:      cmp.b   (%a0), %d7
        beq.s   2b
        rts

| Wait until no DMA is running (status bit 1 clear).
dma_wait:
        move.w  (%a5), %d7
        btst    #1, %d7
        bne.s   dma_wait
        rts

| ----------------------------------------------------------- arithmetic
| D0 = bytes x N64 (unsigned), D1 = time difference (positive).
| Returns D0.w = D0 * 100 / D1, at most $FFFF. Uses D1, D2, D6, D7.
rate_x100:
        move.l  %d1, %d2
        bsr.s   udiv32                      | D0 = whole part, D1 = remainder
        cmpi.l  #655, %d0
        bhi.s   2f
        mulu.w  #100, %d0
        move.l  %d0, -(%sp)
        move.l  %d1, %d0                    | remainder x 100, by shifts
        lsl.l   #2, %d0
        move.l  %d0, %d1
        lsl.l   #3, %d0
        add.l   %d0, %d1
        add.l   %d0, %d0
        add.l   %d1, %d0                    | 4r + 32r + 64r
        move.l  %d2, %d1
        bsr.s   udiv32
        add.l   (%sp)+, %d0
        cmpi.l  #0xFFFF, %d0
        bls.s   1f
2:      move.l  #0xFFFF, %d0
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
        move.w  #MAGENTA, %d0

finish:
        bsr.w   dma_wait
        move.w  #0x8144, (%a5)              | register 1: display on, DMA off
        bsr.w   set_colour
9:      bra.s   9b                          | done: stay here

| Write D0 to all 64 CRAM entries, so whatever is on screen shows it.
set_colour:
        move.l  #0xC0000000, (%a5)          | CRAM write, address 0
        moveq   #63, %d1
6:      move.w  %d0, (%a4)
        dbra    %d1, 6b
        rts

| Values for VDP registers 0 to 23 (Genesis Software Manual, register
| descriptions, printed p.12 to p.23). Register 1 disables the display,
| which per the Technical Overview (p.45) gives the blanked-line DMA rate
| on every line, and enables DMA. With the display off every line shows
| the backdrop, palette 0 colour 0, which holds the result colour; at
| the end the display is turned on with the whole palette set to it.
vdp_regs:
        .byte   0x04    | 0: H interrupt off, HV counter read not latched (M3 = 0)
        .byte   0x14    | 1: display off, V interrupt off, DMA on, V28, mode 5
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

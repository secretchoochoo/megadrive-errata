| SPDX-License-Identifier: MIT
|
| Test ROM for the note vdp-vsram-entry-width.
| Question: how many bits of each of the 40 VSRAM entries are stored and
| read back through the data port?
|
| Each of three patterns ($FFFF, $AAAA, $5555) is written to every entry.
| The write FIFO is then filled with the pattern's complement, so read bits
| that are not stored (filled from the FIFO, or from anywhere else that does
| not follow the pattern) cannot match it. Each entry is read back, and the
| bits that matched the pattern in all three passes form the entry's
| "stored-bits mask".
|
| Result: the whole palette is set to one colour, so the screen shows it.
|   blue    = the test did not finish (code 0)
|   green   = every entry's mask is $07FF: 11 bits (code 1)
|   red     = every entry's mask is $03FF: 10 bits (code 2)
|   yellow  = every entry's mask is $FFFF: 16 bits (code 3)
|   cyan    = any other mask, or the entries disagree (code 4)
|   magenta = an exception was taken (code 5)
| The same result is written to work RAM at $FF0000 (layout in README.md).
|
| Build with build.sh (GNU as and ld for m68k). No BIOS, game code or
| assets are used.

        .set    RESULT,     0x00FF0000      | result block in work RAM
        .set    R_MAGIC,    0               | long 'ERRT'
        .set    R_CODE,     4               | word result code
        .set    R_VECTOR,   6               | word vector number, 0 if none
        .set    R_STORED,   8               | word entry 0's stored-bits mask
        .set    R_DIFFER,   10              | word first entry whose mask differs, $FFFF if none
        .set    R_COUNT,    12              | word number of entries the ROM tests (the planned total, written before the passes)
        .set    R_PAD,      14              | word 0
        .set    R_RAW,      16              | 6 words: entry 0 and entry 39, per pattern
        .set    R_MASKS,    28              | 40 words: stored-bits mask per entry
        .set    R_SIZE,     108

        .set    ENTRIES,    40              | VSRAM entries (Technical Overview p.12)
        .set    FILL_WORDS, 8               | words written to refill the FIFO (it has 4)

        .set    ROM_END,    0x1FFF          | 8 KiB ROM
        .set    STACK_TOP,  0x00FFFE00
        .set    VDP_DATA,   0x00C00000
        .set    VDP_CTRL,   0x00C00004

        .set    VSRAM_W0,   0x40000010      | VSRAM write, address 0
        .set    VSRAM_R0,   0x00000010      | VSRAM read, address 0
        .set    VRAM_W0,    0x40000000      | VRAM write, address 0
        .set    CRAM_W0,    0xC0000000      | CRAM write, address 0

        .set    MASK11,     0x07FF
        .set    MASK10,     0x03FF
        .set    MASK16,     0xFFFF

        .set    BLUE,       0x0E00          | CRAM format: ----BBB-GGG-RRR-
        .set    GREEN,      0x00E0
        .set    RED,        0x000E
        .set    YELLOW,     0x00EE
        .set    CYAN,       0x0EE0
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
        .ascii  "ERRATA TEST VSRAM ENTRY WIDTH                   " | (48)
        .ascii  "ERRATA TEST VSRAM ENTRY WIDTH                   " | (48)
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
        | Result block: magic, then zeros (code 0 = not finished), the
        | "no entry differs" marker and every entry's mask at $FFFF, so
        | each pass can only clear bits.
        lea     RESULT, %a1
        moveq   #R_SIZE / 2 - 1, %d1
2:      clr.w   (%a1)+
        dbra    %d1, 2b
        lea     RESULT, %a1
        move.l  #0x45525254, R_MAGIC(%a1)   | 'ERRT'
        move.w  #0xFFFF, R_DIFFER(%a1)
        move.w  #ENTRIES, R_COUNT(%a1)
        lea     R_MASKS(%a1), %a3
        moveq   #ENTRIES - 1, %d1
3:      move.w  #0xFFFF, (%a3)+
        dbra    %d1, 3b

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
        | would ignore. Register 15 sets the auto-increment to 2, one
        | VSRAM entry per data port word.
        lea     vdp_regs(%pc), %a0
        move.w  #0x8000, %d0                | register 0 write command
        moveq   #23, %d1
9:      move.b  (%a0)+, %d0
        move.w  %d0, (%a5)
        addi.w  #0x0100, %d0                | next register
        dbra    %d1, 9b
        move.w  #BLUE, %d0
        bsr.w   set_colour

        | The test: one pass per pattern. A2 points at the pass's two raw
        | words (entry 0, then entry 39) in the result block.
        lea     R_RAW(%a1), %a2
        move.w  #0xFFFF, %d2
        bsr.w   pass
        move.w  #0xAAAA, %d2
        bsr.w   pass
        move.w  #0x5555, %d2
        bsr.w   pass

        | Every entry must have the same mask as entry 0; the first entry
        | that differs is recorded and the result is "other" (code 4).
        lea     R_MASKS(%a1), %a3
        move.w  (%a3)+, %d0
        move.w  %d0, R_STORED(%a1)
        moveq   #1, %d1                     | entry number
10:     cmp.w   (%a3)+, %d0
        bne.s   11f
        addq.w  #1, %d1
        cmpi.w  #ENTRIES, %d1
        bne.s   10b
        bra.s   12f
11:     move.w  %d1, R_DIFFER(%a1)
        bra.s   other

        | Classify the common mask.
12:     cmpi.w  #MASK11, %d0
        bne.s   13f
        move.w  #1, R_CODE(%a1)
        move.w  #GREEN, %d0
        bra.s   finish
13:     cmpi.w  #MASK10, %d0
        bne.s   14f
        move.w  #2, R_CODE(%a1)
        move.w  #RED, %d0
        bra.s   finish
14:     cmpi.w  #MASK16, %d0
        bne.s   other
        move.w  #3, R_CODE(%a1)
        move.w  #YELLOW, %d0
        bra.s   finish
other:
        move.w  #4, R_CODE(%a1)
        move.w  #CYAN, %d0
        bra.s   finish

| Common exception handler, D7 = vector number.
exception:
        lea     STACK_TOP, %sp              | do not return
        lea     RESULT, %a1
        move.w  %d7, R_VECTOR(%a1)
        move.w  #5, R_CODE(%a1)
        lea     VDP_CTRL, %a5
        lea     VDP_DATA, %a4
        move.w  #MAGENTA, %d0

finish:
        bsr.w   set_colour
5:      bra.s   5b                          | done: stay here

| One pass. In: D2 = pattern, A1 = result block, A2 = where the raw reads
| of entries 0 and 39 go. Out: A2 advanced by 2 words; each entry's mask
| keeps only the bits that read back equal to the pattern.
pass:
        | Write the pattern to every entry.
        move.l  #VSRAM_W0, (%a5)
        moveq   #ENTRIES - 1, %d1
20:     move.w  %d2, (%a4)
        dbra    %d1, 20b
        | Fill the write FIFO with the complement, written to VRAM $0000
        | (every palette entry holds the result colour, so VRAM contents
        | do not show). A read bit that is not stored and comes from the
        | FIFO then reads opposite to the pattern.
        move.w  %d2, %d3
        not.w   %d3
        move.l  #VRAM_W0, (%a5)
        moveq   #FILL_WORDS - 1, %d1
21:     move.w  %d3, (%a4)
        dbra    %d1, 21b
        | Read every entry back.
        move.l  #VSRAM_R0, (%a5)
        lea     R_MASKS(%a1), %a3
        moveq   #0, %d1                     | entry number
22:     move.w  (%a4), %d0                  | raw read
        tst.w   %d1
        bne.s   23f
        move.w  %d0, (%a2)                  | entry 0 raw
23:     cmpi.w  #ENTRIES - 1, %d1
        bne.s   24f
        move.w  %d0, 2(%a2)                 | entry 39 raw
24:     eor.w   %d2, %d0                    | 1 = bit differs from the pattern
        not.w   %d0                         | 1 = bit equals the pattern
        and.w   %d0, (%a3)+
        addq.w  #1, %d1
        cmpi.w  #ENTRIES, %d1
        bne.s   22b
        addq.l  #4, %a2
        rts

| Write D0 to all 64 CRAM entries, so whatever is on screen shows it.
set_colour:
        move.l  #CRAM_W0, (%a5)
        moveq   #63, %d1
6:      move.w  %d0, (%a4)
        dbra    %d1, 6b
        rts

| Values for VDP registers 0 to 23 (Genesis Software Manual, register
| descriptions, printed p.12 to p.23). The whole palette is later set to
| one colour, and shadow and highlight are off, so whatever the planes,
| the window or sprites draw from VRAM, CRAM or VSRAM, every pixel shows
| that colour. The vertical scroll values the test writes into VSRAM
| therefore do not change what the screen shows.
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

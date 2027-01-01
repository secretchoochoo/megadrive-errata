# All notes, by verdict

This page is generated from the notes by `tools/make_notes_md.py`; do not edit it by hand.

## The manual is wrong (10)

Evidence contradicts the manual. These are the errata; README.md says what each one gets wrong.

| Area | Note | Evidence |
| --- | --- | --- |
| `cpu/68000` | [DIVU and DIVS timing](cpu/68000/divu-divs-maximum-cycles.md) | emulator |
| `cpu/68000` | [Illegal instruction exception processing takes 34 clock periods](cpu/68000/illegal-instruction-exception-cycles.md) | emulator |
| `sound` | [YM2612 DAC registers](sound/ym2612-dac-registers.md) | emulator |
| `sound` | [YM2612 ports and status read](sound/ym2612-ports-and-busy-flag.md) | emulator |
| `sound` | [YM2612 register 27H timer control](sound/ym2612-timer-control-register-27h.md) | emulator |
| `vdp` | [Memory-to-VRAM DMA bytes on a blanked 40-cell line](vdp/dma-bytes-per-blanked-h40-line.md) | emulator |
| `vdp` | [VRAM, CRAM and VSRAM accesses are word or long only](vdp/vram-cram-vsram-access-word-or-long.md) | emulator |
| `vdp` | [VSRAM entries are 11 bits wide](vdp/vsram-entry-width.md) | emulator |
| `z80-bus` | [Z80 bus request register $A11100](z80-bus/bus-request-register-a11100.md) | test-rom |
| `z80-bus` | [Z80 bank register selects a 32 KB window of 68000 memory](z80-bus/z80-bank-register-serial-write.md) | emulator |

## Disputed (17)

Sources disagree and the evidence does not settle it.

| Area | Note | Evidence |
| --- | --- | --- |
| `32x` | [A DREQ FIFO write while the FIFO is full has no stated result](32x/dreq-fifo-write-when-full-undefined.md) | emulator |
| `32x` | [The 32X palette takes word accesses only](32x/palette-word-access-only.md) | emulator |
| `32x` | [Software waits for FEN to clear after a 32X VDP auto fill](32x/vdp-fill-wait-for-fen.md) | emulator |
| `32x` | [32X VDP write by the CPU without access is ignored](32x/vdp-wrong-owner-write-ignored.md) | emulator |
| `32x` | [V interrupt pending while masked](32x/vint-pending-while-masked.md) | emulator |
| `cpu/68000` | [Address error on an odd instruction fetch: vector 3 and a 14-byte frame](cpu/68000/address-error-odd-instruction-fetch.md) | manual |
| `cpu/68000` | [DIVU and DIVS flags on overflow and divide by zero](cpu/68000/div-overflow-and-zero-flags.md) | emulator |
| `cpu/sh2` | [SH7604 DMAC CHCR DS and DL select how DREQ is detected](cpu/sh2/dmac-dreq-detection-ds-dl.md) | manual |
| `cpu/sh2` | [SH7604 DMAC round-robin mode starts with channel 1](cpu/sh2/dmac-round-robin-starts-channel-1.md) | manual |
| `cpu/sh2` | [SH7604 on-chip interrupt requests stay asserted until the flag is cleared](cpu/sh2/intc-onchip-requests-held-until-cleared.md) | emulator |
| `cpu/sh2` | [SH7604 on-chip interrupts at one level follow a fixed default order](cpu/sh2/intc-same-level-default-order.md) | emulator |
| `cpu/sh2` | [SH7604 WDT registers are written by word access only](cpu/sh2/wdt-registers-written-by-word-only.md) | emulator |
| `cpu/sh2` | [SH7604 RSTCSR write keys](cpu/sh2/wdt-rstcsr-write-keys.md) | emulator |
| `vdp` | [When the 68000 resumes after a memory-to-VRAM DMA](vdp/dma-68000-resume-instant.md) | emulator |
| `vdp` | [DMA throughput per line](vdp/dma-bytes-per-line.md) | manuals-agree |
| `vdp` | [VRAM data port read latency in access slots](vdp/vram-read-slot-latency.md) | emulator |
| `z80-bus` | [Cost to the 68000 of a Z80 access through the bank window](z80-bus/z80-bank-access-bus-cost.md) | emulator |

## Open (4)

Nothing found beyond the manual yet, or too little to call.

| Area | Note | Evidence |
| --- | --- | --- |
| `32x` | [SH-2 access to cartridge ROM takes 6 to 15 waits](32x/sh2-cartridge-rom-waits.md) | manual |
| `32x` | [The SH-2 Standby Change register is for the boot ROM only](32x/standby-change-register-boot-rom-only.md) | manual |
| `cpu/sh2` | [A DMA address error ends SH7604 sleep mode](cpu/sh2/sleep-mode-dma-address-error-wake.md) | manual |
| `cpu/sh2` | [SH7604 WDT registers are read by byte access](cpu/sh2/wdt-registers-read-by-byte.md) | emulator |

## Checked: the manual is right (78)

Not errata. Kept so nobody has to check them again.

| Area | Note | Evidence |
| --- | --- | --- |
| `32x` | [CMD interrupt is negated while masked](32x/cmd-interrupt-negated-while-masked.md) | emulator |
| `32x` | [DREQ 68S bit clears itself when the transfer ends](32x/dreq-68s-clears-at-transfer-end.md) | emulator |
| `32x` | [A DREQ FIFO write while 68S is 0 is not queued](32x/dreq-fifo-write-ignored-without-68s.md) | emulator |
| `32x` | [DREQ FIFO full flag on the 68000 side](32x/dreq-full-flag-68000-side.md) | emulator |
| `32x` | [DREQ length is a word count in multiples of four](32x/dreq-length-four-word-units.md) | emulator |
| `32x` | [A DREQ length of 0 means 65536 transfers](32x/dreq-length-zero-is-65536.md) | emulator |
| `32x` | [FEN reads 1 during frame buffer DRAM refresh](32x/fen-busy-during-dram-refresh.md) | emulator |
| `32x` | [FS reads back the displayed frame buffer](32x/frame-buffer-fs-reads-displayed-bank.md) | emulator |
| `32x` | [A frame buffer swap written during display waits for VBlank](32x/frame-buffer-swap-at-vblank.md) | emulator |
| `32x` | [A zero byte written to the 32X frame buffer is ignored](32x/frame-buffer-zero-byte-write-ignored.md) | emulator |
| `32x` | [VRES, H and PWM interrupts stay pending while masked](32x/interrupts-stay-pending-while-masked.md) | emulator |
| `32x` | [The PWM cycle counter stops while both channels are off](32x/pwm-cycle-counter-stops-when-both-channels-off.md) | emulator |
| `32x` | [A PWM FIFO write when full drops the oldest entry](32x/pwm-fifo-full-write-drops-oldest.md) | emulator |
| `32x` | [PWM FIFO full and empty bits](32x/pwm-fifo-status-bits.md) | emulator |
| `32x` | [PWM channel output setting 3 is not allowed](32x/pwm-output-mode-3-not-allowed.md) | emulator |
| `32x` | [PWM control bit 7 (RTP) enables DREQ1](32x/pwm-rtp-dreq1-enable.md) | emulator |
| `32x` | [The SH-2 sees each 32X block at a cached and a cache-through address](32x/sh2-cache-through-addresses.md) | emulator |
| `32x` | [32X VDP fill increments only address bits A8 to A1](32x/vdp-fill-address-increment.md) | emulator |
| `32x` | [32X VDP auto fill time counts words, not the length register value](32x/vdp-fill-time-word-count.md) | emulator |
| `32x` | [32X VDP read by the CPU without access returns undefined data](32x/vdp-wrong-owner-read-undefined.md) | emulator |
| `cpu/68000` | [ABCD, SBCD and NBCD with invalid BCD digits](cpu/68000/bcd-invalid-operand-results.md) | test-rom |
| `cpu/68000` | [CLR to memory reads the destination before clearing it](cpu/68000/clr-reads-destination-first.md) | emulator |
| `cpu/68000` | [Exception entry sets supervisor state and clears trace](cpu/68000/exception-entry-privilege-and-trace.md) | emulator |
| `cpu/68000` | [MC68000 group 1 and 2 exception frame is 6 bytes: SR, then PC](cpu/68000/exception-frame-layout-sr-then-pc.md) | emulator |
| `cpu/68000` | [Value of the stacked PC for an illegal instruction exception](cpu/68000/illegal-instruction-stacked-pc.md) | emulator |
| `cpu/68000` | [Interrupt exception processing takes 44 clock periods](cpu/68000/interrupt-entry-cycles-44.md) | emulator |
| `cpu/68000` | [When a pending interrupt is taken after the mask is lowered](cpu/68000/interrupt-sampling-after-sr-write.md) | test-rom |
| `cpu/68000` | [JSR and JMP timing by addressing mode](cpu/68000/jsr-jmp-cycles-by-mode.md) | emulator |
| `cpu/68000` | [No byte-size MOVE to an address register; destination excludes An](cpu/68000/move-byte-to-an-illegal.md) | emulator |
| `cpu/68000` | [MOVE from SR timing: register 6, memory 8 plus effective address](cpu/68000/move-from-sr-cycles.md) | emulator |
| `cpu/68000` | [MOVEM from memory reads one word past the last register](cpu/68000/movem-extra-read.md) | emulator |
| `cpu/68000` | [NEGX condition codes](cpu/68000/negx-flags.md) | emulator |
| `cpu/68000` | [68000 code from ROM runs about 1.5% slower than its cycle counts](cpu/68000/rom-loop-slower-than-cycle-count.md) | emulator |
| `cpu/68000` | [RTR takes 20 clock periods](cpu/68000/rtr-cycle-count.md) | emulator |
| `cpu/68000` | [RTR pops the condition codes, then the program counter](cpu/68000/rtr-restores-ccr-then-pc.md) | emulator |
| `cpu/68000` | [Scc to memory reads the destination byte before writing it](cpu/68000/scc-reads-destination-first.md) | emulator |
| `cpu/68000` | [TRAP stacks the address of the following instruction](cpu/68000/trap-stacked-pc.md) | emulator |
| `cpu/68000` | [Vector numbers for divide by zero, CHK and TRAPV](cpu/68000/vectors-divide-chk-trapv.md) | manual |
| `cpu/68000` | [Vector numbers for illegal instruction, line 1010 and line 1111](cpu/68000/vectors-illegal-and-line-emulators.md) | emulator |
| `cpu/68000` | [Work RAM repeats through $E00000 to $FFFFFF](cpu/68000/work-ram-mirror.md) | emulator |
| `cpu/sh2` | [SH7604 DMAC transfer size TS=11 is a 16-byte unit](cpu/sh2/dmac-16-byte-transfer-size.md) | emulator |
| `cpu/sh2` | [SH7604 DMAC channels share one interrupt level, channel 0 first](cpu/sh2/dmac-channels-share-priority-level.md) | emulator |
| `cpu/sh2` | [SH7604 DMAC sets TE only when the transfer count reaches 0](cpu/sh2/dmac-te-only-on-count-zero.md) | emulator |
| `cpu/sh2` | [SH7604 FRT output compares A and B share one vector](cpu/sh2/frt-output-compare-shared-vector.md) | emulator |
| `cpu/sh2` | [SH7604 IPRA and IPRB bit assignment](cpu/sh2/intc-ipra-iprb-bit-assignment.md) | emulator |
| `cpu/sh2` | [Accepting an SH7604 on-chip interrupt sets the SR mask to that module's level](cpu/sh2/intc-onchip-accept-sets-mask-level.md) | emulator |
| `cpu/sh2` | [An active SH7604 DMA transfer keeps using the bus in sleep mode](cpu/sh2/sleep-mode-dmac-keeps-bus.md) | emulator |
| `cpu/sh2` | [SH7604 sleep mode ends on an accepted interrupt](cpu/sh2/sleep-mode-wake.md) | emulator |
| `cpu/sh2` | [The SH7604 WDT interval interrupt has no enable bit](cpu/sh2/wdt-interval-interrupt-no-enable-bit.md) | emulator |
| `cpu/sh2` | [SH7604 WTCSR and WTCNT share one write address, selected by the upper byte](cpu/sh2/wdt-write-key-selects-register.md) | emulator |
| `sound` | [SN76489 noise generator controls](sound/sn76489-noise-mode-and-rate.md) | community |
| `sound` | [SN76489 noise shift register width, taps and reset value](sound/sn76489-noise-shift-register-taps.md) | emulator |
| `sound` | [How long the YM2612 busy flag stays set after a write](sound/ym2612-busy-flag-duration.md) | emulator |
| `sound` | [YM2612 timer B period](sound/ym2612-timer-b-period.md) | test-rom |
| `vdp` | [Color RAM entry format](vdp/cram-entry-format.md) | community |
| `vdp` | [The 68000 does not see DMA busy after its own memory-to-VRAM DMA](vdp/dma-68000-transfer-not-seen-busy.md) | test-rom |
| `vdp` | [DMA registers 19 to 23 and the three DMA modes](vdp/dma-register-map-and-modes.md) | test-rom |
| `vdp` | [The command that starts a 68000-to-VDP DMA should be written from RAM](vdp/dma-start-command-from-ram.md) | community |
| `vdp` | [H counter jump during horizontal blanking](vdp/h-counter-jump-in-horizontal-blank.md) | emulator |
| `vdp` | [HV counter word and the counter-stop bit](vdp/hv-counter-read-and-stop-bit.md) | emulator |
| `vdp` | [Interrupt acknowledge clears the interrupt the VDP asserts at that moment](vdp/interrupt-ack-clears-asserted-interrupt.md) | emulator |
| `vdp` | [Register 0 and 1 enable bits](vdp/interrupt-display-dma-enable-bits.md) | test-rom |
| `vdp` | [Registers 11 to 23 ignore writes unless register 1 bit 2 is set](vdp/mode4-locks-registers-11-to-23.md) | emulator |
| `vdp` | [The reset button resets the 68000 but not the VDP](vdp/reset-button-does-not-reset-vdp.md) | emulator |
| `vdp` | [Register 16 selects scroll plane dimensions](vdp/scroll-plane-size-register-16.md) | community |
| `vdp` | [Register 12 bit 3 enables shadow and highlight](vdp/shadow-highlight-enable-bit.md) | community |
| `vdp` | [Sprite limits per frame and per line by display width](vdp/sprite-capacity-by-width.md) | emulator |
| `vdp` | [VDP status register bit layout](vdp/status-register-bit-layout.md) | test-rom |
| `vdp` | [VDP status bits 15 to 10 are not driven](vdp/status-register-high-bits.md) | community |
| `vdp` | [V counter jump during vertical blanking](vdp/v-counter-jump-in-vertical-blank.md) | test-rom |
| `vdp` | [Register 12 selects 32-cell or 40-cell width](vdp/width-select-register-12.md) | community |
| `vdp` | [VDP write FIFO depth](vdp/write-fifo-depth.md) | emulator |
| `z80-bus` | [The 68000 can write the Z80 bank register at $A06000](z80-bus/bank-register-68000-write.md) | emulator |
| `z80-bus` | [A 68000 access to $A100xx can corrupt a Z80 access to 68000 memory](z80-bus/io-access-corrupts-z80-bank-cycle.md) | community |
| `z80-bus` | [Z80 reset register $A11200](z80-bus/reset-register-a11200.md) | community |
| `z80-bus` | [Hold the Z80 bus while a DMA from 68000 memory starts](z80-bus/z80-bus-request-during-dma.md) | community |
| `z80-bus` | [Z80 area as seen from the 68000](z80-bus/z80-memory-map-from-68000.md) | test-rom |
| `z80-bus` | [The Z80 receives only the vertical interrupt](z80-bus/z80-vertical-interrupt-only.md) | emulator |

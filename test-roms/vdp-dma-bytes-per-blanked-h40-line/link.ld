/* SPDX-License-Identifier: MIT */
/* One section at address 0: the 68000 reads its vectors from the start of ROM. */
OUTPUT_ARCH(m68k)
ENTRY(start)
SECTIONS
{
    . = 0;
    .text : { *(.text) }
    /DISCARD/ : { *(.data) *(.bss) *(.comment) *(.note*) }
}

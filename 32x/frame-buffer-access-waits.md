---
id: "32x-frame-buffer-access-waits"
title: "Frame buffer access waits per CPU"
area: "32x"
evidence: "manual"
agreement: "open"
---

# Frame buffer access waits per CPU

Frame buffer reads by the SH-2 take 5 to 12 wait states and SH-2 writes take 1 to 3. The 68000 takes 2 to 4 waits to read and no waits to write.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.77 (PDF 76, section 4.4). Inventory: `32XUSHardwareManual.pdf`.

## Notes

The SH-2 write figure assumes back-to-back writes; an idle cycle between writes shortens the next one, but not below three clocks. The write FIFO behind these figures is in [The 32X frame buffer has a four-word write FIFO](frame-buffer-write-fifo.md). Agreement is `open`: no test ROM or measurement was found.

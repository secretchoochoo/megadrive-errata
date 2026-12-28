---
id: "32x-frame-buffer-write-fifo"
title: "The 32X frame buffer has a four-word write FIFO"
area: "32x"
evidence: "manual"
agreement: "open"
---

# The 32X frame buffer has a four-word write FIFO

SH-2 writes to the frame buffer and overwrite image go through a four-word write FIFO. A write takes three clocks while the FIFO has room, and five clocks once four or more words are written back to back and the FIFO is full.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.16 (PDF 18); printed p.77 (PDF 76, section 4.4). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Both pages give the same figures. Nothing beyond the manual was found, so agreement is `open`.

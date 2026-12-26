---
id: "z80-bus-reset-register-a11200"
title: "Z80 reset register $A11200"
area: "z80-bus"
evidence: "community"
agreement: "consistent"
---

# Z80 reset register $A11200

Writing 0 to bit 8 of the word at $A11200 asserts the Z80 reset and writing 1 cancels it. The Z80 is also reset by the console's power-on reset. The overview adds that the FM sound chip is cleared at the same time.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.76 (PDF 88). Inventory: `GenesisSoftwareManual.pdf`.
- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.91. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Community: [Plutiedev, using the Z80, loading a program](https://www.plutiedev.com/using-the-z80#loading-z80). Writing $000 to $A11200 asserts the Z80 reset and writing $100 releases it.

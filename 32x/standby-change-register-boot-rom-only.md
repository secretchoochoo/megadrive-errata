---
id: "32x-standby-change-register-boot-rom-only"
title: "The SH-2 Standby Change register is for the boot ROM only"
area: "32x"
evidence: "manual"
agreement: "open"
---

# The SH-2 Standby Change register is for the boot ROM only

The 32X register at $20004002 on the SH-2 side, named the Standby Change register, is write-only and word access. The manual says it is used by the system boot ROM and that an application must not access it. It gives no bit layout and no result for an application write.

## Sources

- *32X Hardware Manual* (Doc. MAR-32-R4-072294), printed p.30 (PDF 32). Inventory: `32XUSHardwareManual.pdf`.

## Notes

Nothing beyond the manual was found, so agreement is `open`.

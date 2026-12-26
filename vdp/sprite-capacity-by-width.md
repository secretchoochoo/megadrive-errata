---
id: "vdp-sprite-capacity-by-width"
title: "Sprite limits per frame and per line by display width"
area: "vdp"
evidence: "emulator"
agreement: "consistent"
---

# Sprite limits per frame and per line by display width

In 32-cell (256 pixel) mode the VDP can show at most 64 sprites per frame and 16 per line, within 256 sprite pixels per line. In 40-cell (320 pixel) mode the limits are 80 per frame, 20 per line and 320 sprite pixels per line. Sprites are taken in priority order, and wide sprites can use up the per-line pixel budget before the per-line count is reached.

## Sources

- *Genesis Software Manual (copy #229 scan)* (page footers Rev. 02/19/92 to 02/24/92), printed p.57 (PDF 69). Inventory: `GenesisSoftwareManual.pdf`.
- *GENESIS Technical Overview* (Sega Technical Overview 1.00), p.3. Inventory: `GenesisTechnicalOverview.pdf`.

## Evidence

- Community: [Plutiedev, sprite limits](https://www.plutiedev.com/sprites#sprite-limits). 320-pixel mode allows 80 sprites per frame, 20 per line and 320 sprite pixels per line; 256-pixel mode allows 64, 16 and 256.
- Emulator: [Genesis Plus GX, mode 5 sprite parsing](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_render.c#L4455-L4540). Stops at 16 or 20 sprites on a line (the display width divided by 16), sets the overflow flag when one more is found, and parses at most 64 or 80 table entries, ending the link chain at entry 64 or 80.
- Emulator: [Genesis Plus GX, sprite pixels per line](https://github.com/ekeeke/Genesis-Plus-GX/blob/6f6d34f43e4bb691588361f99f0733b78424c698/core/vdp_ctrl.c#L2096-L2097). 320 sprite pixels a line in 40-cell mode, and 256 in 32-cell mode (L2123-L2124).
- Emulator: [BlastEm, sprite limits](https://github.com/libretro/blastem/blob/efdf9c9018ad8cba7700cd19b9b706da12aa9f0a/vdp.h#L31-L34). 20 sprites a line and 80 a frame in 40-cell mode, 16 and 64 in 32-cell mode, selected by the width bit in vdp.c (L118-L124).

- Community: [Kabuto, Mega Drive hardware notes, section 'Phase 1'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.tw8g7jpvfq2). For each line the VDP walks the sprite link list over at most 80 entries (64 in 32-cell mode) and keeps the first 20 visible sprites; the per-line count for 32-cell mode is not given.
- Community: [Kabuto, Mega Drive hardware notes, section 'Phase 3'](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit#heading=h.xlnbhhi5nshp). Sprite pixel data is fetched as tiles of 8 pixels, up to 40 sprite tiles per line in 40-cell mode, which is the 320-pixel budget.
## Notes

Genesis Plus GX and BlastEm agree with the manual and Plutiedev on the per-line and per-frame counts for both widths, and Genesis Plus GX on the per-line pixel budget. Genesis Plus GX also lowers the pixel budget on a line where the display was switched back on late in horizontal blanking, and its comment says the hardware reduces both the pixel and the parsed-sprite limits by the time spent with the display off; the manual does not describe this, and it is not checked here.

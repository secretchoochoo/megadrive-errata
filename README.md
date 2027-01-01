# megadrive-errata

**Where the official Mega Drive / Genesis manuals are wrong.** This is a list of errors in the developer documentation from Sega, Motorola and Hitachi, including the 32X. Each entry says what the manual claims, on which page, what the hardware is understood to do instead, and what that rests on.

Emulators, recompilers and homebrew are written against these manuals, so an error in a manual becomes a bug in the code. Writing the correction down once, with a source, saves the next person from finding it again.

## The errata

| Topic | The manual says | The evidence shows | Evidence | Note |
| --- | --- | --- | --- | --- |
| YM2612 channel 6 stereo | Register B4H | B6H in the second register bank; B4H there is channel 4 | emulator | [details](sound/ym2612-dac-registers.md) |
| YM2612 status read | Any of the four addresses returns it | Only 4000H is reliable on the discrete YM2612; a later Sega bulletin says so too | emulator | [details](sound/ym2612-ports-and-busy-flag.md) |
| YM2612 register 27H, channel 3 mode | Modes 10 and 11 are invalid | 10 is CSM mode; 11 acts like 01 | emulator | [details](sound/ym2612-timer-control-register-27h.md) |
| Byte writes to the VDP data port | A single byte can be written | The byte is written twice, as both halves of a word; later Sega corrections withdraw byte access | emulator | [details](vdp/vram-cram-vsram-access-word-or-long.md) |
| VSRAM entry width | 10 bits, on one page (other pages say 11) | 11 bits | emulator | [details](vdp/vsram-entry-width.md) |
| DMA to VRAM, blanked 40-cell line | 205 bytes per line | 204 in two emulators; one community source supports 205 | emulator | [details](vdp/dma-bytes-per-blanked-h40-line.md) |
| Z80 bank register bit order | The first of nine writes is A23 (diagrams) | The first write is A15 and the ninth is A23 | emulator | [details](z80-bus/z80-bank-register-serial-write.md) |
| Z80 bus request, reading $A11100 | 1 means the 68000 has the bus (Technical Overview; the Software Manual says 0) | 0 means the 68000 has the bus | test-rom | [details](z80-bus/bus-request-register-a11100.md) |
| 68000 DIVU and DIVS timing | Best and worst cases differ by less than 10 percent | Without overflow, DIVU takes 76 to 136 clocks and DIVS 122 to 156 (register source) | emulator | [details](cpu/68000/divu-divs-maximum-cycles.md) |
| 68000 TRAP instruction timing | 38 clocks | 34 clocks | emulator | [details](cpu/68000/illegal-instruction-exception-cycles.md) |

Only one of these, the bus request bit, has been confirmed on a real console so far. The rest rely on emulators that agree with each other, which is good evidence but not proof. Hardware results are the most useful thing anyone can add.

## The other notes

[NOTES.md](NOTES.md) lists every note by verdict. Besides the errata above it has:

- **Disputed:** sources disagree and nothing settles it yet.
- **Open:** too little evidence to call.
- **Checked, the manual is right:** not errata. Checking the manuals turned up many statements that hold, and they stay listed so nobody has to check them again. New ones are no longer added.

There are no Mega-CD / Sega CD notes yet; its manuals are only catalogued in [INVENTORY.md](INVENTORY.md).

## What it is not

Not a hardware reference. For that, use [Plutiedev](https://www.plutiedev.com/) and the other resources credited below.

## Where to go next

- Found a manual error, or a mistake in a note? See [CONTRIBUTING.md](CONTRIBUTING.md).
- Have a console? [TEST-ROMS.md](TEST-ROMS.md) lists test ROMs and which still need a hardware result, and [Submitting a test ROM](test-roms/README.md) explains how to write one.
- Want the sources? [INVENTORY.md](INVENTORY.md) lists the cited documents and [COMMUNITY-SOURCES.md](COMMUNITY-SOURCES.md) the community material that was checked.

## How to read a note

A note is a markdown file with five frontmatter fields, then:

1. the fact, in one paragraph;
2. `## Sources`: one bullet per official document, with its pages (the manual citation is always kept, and every file named there is listed in `inventory.tsv`);
3. `## Evidence`, present when there is evidence beyond the manuals: one bullet per item, each with a pinned link (an emulator file and lines at a commit, a Plutiedev page and anchor, or a test ROM). Each bullet reads `- <Label>: [<text>](<link>)`, where the label is `Emulator`, `Community`, `Test ROM`, `Test ROM result` or `Hardware` (a qualifier in parentheses may follow, as in `Emulator (dissenting)`) and matches the `source_kind` of the bullet's `evidence.tsv` row. The bullet names that row's `project` (any case; a trailing part in parentheses, as in `testpico (notaz)`, may be left out): in the link text, or anywhere in a `Test ROM result` bullet, and a `Test ROM` bullet's text starts with `<project>, `;
4. `## Notes`: caveats, differences between documents, open questions.

```
---
id: "sound-ym2612-dac-registers"
title: "YM2612 DAC registers"
area: "sound"
evidence: "emulator"
agreement: "manual-wrong"
---
```

The `id` equals the note's path without `.md`, with `/` replaced by `-`. The `area` is free text that the checker does not validate. Notes use `68000` (in `cpu/68000/`), `sh2` (in `cpu/sh2/`), `vdp`, `sound`, `z80-bus` and `32x`, the same as the folder name. The Scope table below uses the inventory `area` values, which are not the same list.

### Evidence levels

`evidence` is the highest level reached. Each level includes the ones below it.

| Level | Meaning |
| --- | --- |
| `manual` | One official document, or several that repeat the same text (a reprint or another edition of the same text counts as one). |
| `manuals-agree` | Two independent official documents state the same fact. |
| `community` | A documented secondary source (for example Plutiedev) that was actually read, and states the same thing. |
| `emulator` | Two accurate emulators, or one emulator derived from die photographs (Nuked-MD, Nuked-OPN2), each with the relevant source line pinned to a commit. A fork or mirror counts once when the checker can tell (see below); reviewers catch renamed forks it cannot. |
| `test-rom` | A test ROM whose source is pinned to a commit, plus a published result of running it on hardware (a `test-rom-result` row: a GitHub issue comment or a pinned README line in the test ROM's repository). At least one result row's note names the console model it ran on, for example Model 2 VA2. |
| `hardware` | A measurement on real hardware. |

### Agreement

| Value | Meaning |
| --- | --- |
| `consistent` | The evidence found agrees with the manual. |
| `manual-wrong` | The manual's wording is contradicted by evidence. Needs `evidence` of `emulator` or higher. The manual's wording is kept in the note and cited. |
| `conflict` | Sources disagree and the evidence does not settle it. |
| `open` | Nothing found beyond the manual yet, or the available evidence is too thin to call. |

When emulators split, a note is `consistent` if the manual and at least two independent emulators agree and the dissenting emulators are fewer, each cited as an `Emulator (dissenting)` bullet; it is `conflict` on a tie, or when a dissent rests on a test ROM or a hardware measurement. A fork or a derived core counts once. This classification is checked in review, not by `tools/check_notes.py`.

`evidence.tsv` lists every evidence item (columns `id`, `evidence_type`, `source_kind`, `project`, `target`, `note`). `source_kind` is `emulator`, `die-derived` (only Nuked-MD and Nuked-OPN2), `test-rom` (the test ROM's pinned source), `test-rom-result` (a published hardware result for that ROM: a GitHub issue comment `.../issues/N#issuecomment-N` or a pinned line of a README in the ROM's repository), `community` or `hardware`; `project` names the emulator or reference. Independence is counted from the link, not from `project`. A fork or mirror counts once when it keeps the emulator's repository name, when its name starts with the name of a known emulator (for example `Genesis-Plus-GX-Wide`), or when it is on the checker's alias list; a renamed fork outside these is caught in review, not by the checker. SingleStepTests vectors are counted as the MAME core they were generated from. Every GitHub link in a note, in any section and in the frontmatter, including protocol-relative `//github.com/...` links, must be `https://github.com/OWNER/REPO/blob/<40-hex commit>/PATH#Ln` (the line anchor is omitted only for binary data files) or an issue comment; the host is matched case-insensitively, and `raw.githubusercontent.com` and gist links are refused. `python3 tools/check_notes.py` (needs PyYAML) checks every note against these rules; `--self-test` shows that it rejects bad notes.

## Scope

| Inventory `area` | Hardware covered | Inventory rows | Fact notes |
| --- | --- | --- | --- |
| `genesis`, `68000`, `z80`, `sound` | Main system, 68000, Z80 and bus, VDP, YM2612 and PSG | 28 | 64 notes in `cpu/68000/`, `vdp/`, `sound/` and `z80-bus/`. |
| `mega-cd` | Sub-CPU, CD-ROM drive, CDC, CD-DA/DSP, RF5C164 PCM, word RAM, BIOS | 16 | Catalogued for citation. Notes are planned; none yet. |
| `32x` | Two SH-2s, frame buffer and VDP, PWM sound, 68000 interface | 19 | Notes in `32x/`, and notes on the SH-2's on-chip peripherals (from the SH7604 manual) in `cpu/sh2/`. For 32X errata see also the 32XDK wiki page [Bugs and quirks](https://github.com/viciious/32XDK/wiki/Bugs-and-quirks). |
| `tooling` | CTrac and development-kit guides | 11 | Reference only. |

## Inventory

Browse the documents in [INVENTORY.md](INVENTORY.md), a generated readable view (do not edit it by hand; `python3 tools/make_inventory_md.py` regenerates it and the checker fails when it is stale). `inventory.tsv` is the data: it lists the source documents (Sega Mega Drive / Genesis, 32X and Mega-CD hardware and development documentation, and the CPU manuals) that notes cite. It holds metadata only. No manual, scan, page image or excerpt is stored in this repository, and `.gitignore` refuses document and image formats. The documents are obtained from Sega Retro (https://segaretro.org/), which is where readers are pointed; nothing is rehosted.

One row per file, tab-separated, with a header row.

| Column | Meaning |
| --- | --- |
| `title` | Document title as shown on its cover or title page. A title taken from the filename is marked as such. |
| `publisher` | Publisher or author organisation as shown in the document. |
| `revision` | Revision, version or issue number shown in the document. |
| `date` | Date shown in the document. A date taken from the filename is marked as such. ISO format where possible. |
| `pages` | Page count from `pdfinfo`. |
| `sha256` | SHA-256 of the file. |
| `original_filename` | File name as received. |
| `duplicate_of` | `exact duplicate of <file>` (same SHA-256), `revision of <file>`, or a short note on a related file. `none` when there is none. For `manuals-agree`, files marked `exact duplicate of`, `same title and footer revision as`, `revision of`, `later revision of` or `earlier revision of` each other count as one document. |
| `source` | Where the file came from. A direct Sega Retro or retrocdn.net file URL where one was supplied (65 rows); otherwise `segaretro.org` (https://segaretro.org/). No URL is guessed. |
| `area` | Topic area, one of `genesis` (system, VDP, service and general Genesis documents), `68000`, `sound`, `z80`, `mega-cd`, `32x`, `tooling` (assemblers, debuggers, CD mastering tools). A document spanning areas gets its main one. |

A value that could not be established from the file is `unknown`.

`available.tsv` lists known documents that are not downloaded (it is currently empty), with columns `title`, `revision_or_date`, `area`, `segaretro_page`, `fills_gap`.

## How notes are produced

Notes are drafted with AI assistance. Every claim is tied to a cited source and an evidence level, and the evidence level is only raised when a pinned source was read. Corrections are welcome: if a note is wrong, or a better source exists, see [CONTRIBUTING.md](CONTRIBUTING.md) for how to report it.

## Contributing

Contributions are welcome, from a single corrected page number to a hardware measurement. Reports and questions go in GitHub issues and changes go in pull requests, using the templates; read [CONTRIBUTING.md](CONTRIBUTING.md) first. Private matters go through Security → Report a vulnerability (see [SECURITY.md](SECURITY.md)). Everyone taking part follows the [Code of Conduct](CODE_OF_CONDUCT.md).

## Credit

- [Plutiedev](https://www.plutiedev.com/), the community Mega Drive programming reference.
- Kabuto's [Mega Drive hardware notes](https://docs.google.com/document/d/1ST9GbFfPnIjLT5loytFCm3pB0kWQ1Oe34DCBBV8saY8/edit), [SGDK](https://github.com/Stephane-D/SGDK) and the other community documents listed in [COMMUNITY-SOURCES.md](COMMUNITY-SOURCES.md).
- [SingleStepTests/m68000](https://github.com/SingleStepTests/m68000), per-instruction 68000 test vectors.
- [Nuked-MD](https://github.com/nukeykt/Nuked-MD) and [Nuked-OPN2](https://github.com/nukeykt/Nuked-OPN2), emulators derived from die photographs.
- [Genesis Plus GX](https://github.com/ekeeke/Genesis-Plus-GX), [BlastEm](https://github.com/libretro/blastem) and [Moira](https://github.com/dirkwhoffmann/Moira), emulators whose source is cited.
- The test ROMs listed in [TEST-ROMS.md](TEST-ROMS.md), among them notaz's testpico, jsgroth's vdp-basic-tests and flamewing's 68k-bcd-verifier, and the people who ran them on hardware.
- [Sega Retro](https://segaretro.org/), the archive the cited documents come from.

## Licence

| Path | Licence | File |
| --- | --- | --- |
| Note prose: the body of each note `.md` below its frontmatter, and the other `.md` docs (README, CONTRIBUTING and so on) | CC BY 4.0 | `LICENSE` |
| Data: `*.tsv`, the YAML frontmatter of each note (between the first two `---` lines), `INVENTORY.md` (generated from `inventory.tsv`), `templates/note.md` | CC0 1.0 | `LICENSE-data` |
| Code: `tools/`, any other script, and test ROMs, including those in `test-roms/` (their source, build scripts and the built binary; their README files are prose) | MIT | `LICENSE-code` |

Files under code carry `SPDX-License-Identifier` headers. When a path matches no row, CC BY 4.0 applies.

**Attribution for CC BY reuse:** "megadrive-errata contributors, https://github.com/secretchoochoo/megadrive-errata, CC BY 4.0", and a link to the note when you reuse one note. A tool or an AI answer that quotes a note can give the note's URL instead.

The cited documents belong to their rights holders and are not part of this repository. No licence here covers them.

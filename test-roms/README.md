# Submitting a test ROM

Many notes stop at `manual`, `community` or `emulator` evidence because no small test ROM checks the exact behaviour. This guide says how to write one, how to add it here, and how to report a run of it. [TEST-ROMS.md](../TEST-ROMS.md) lists third-party test ROMs that are linked from notes; this folder holds test ROMs contributed to this repository.

The example ROM in [`cpu-68000-move-byte-to-an-illegal/`](cpu-68000-move-byte-to-an-illegal/) follows every rule below and doubles as the template: copy the folder and change it.

There are two worked examples: that ROM, for a 68000 question, and [`vdp-vsram-entry-width/`](vdp-vsram-entry-width/), for a VDP question, which the [walkthrough](#worked-example-a-vdp-register-question) below takes step by step.

## What makes a good test ROM

- **One behaviour per ROM.** It answers one question from one note. If it needs "and also", it is two ROMs.
- **A visible result for every possible answer.** Decide the answers before writing the code: the manual's answer, each other answer that a source or emulator gives, and "did not finish". Give each its own result. The suggested display is the backdrop colour, with the whole palette set to it so nothing on screen hides it:

  | Colour | CRAM value | Meaning |
  | --- | --- | --- |
  | Green | $00E0 | Matches the manual. |
  | Red | $000E | Differs from the manual (the main other answer). |
  | Yellow | $00EE | A third answer, for example a different exception. |
  | Blue | $0E00 | Set first, so it stays if the test does not finish. |

  More answers can use more colours, or a font. A ROM that draws text needs its own font, written by the contributor.
- **A machine-readable result.** Write the result to work RAM (or to SRAM, which a flash cart can save) as well, so a script, an emulator debugger or a cart menu can read it. The example writes a block at $FF0000 that starts with 'ERRT', then a result code and the raw values it measured.
- **An automatic pass or fail where possible.** The ROM compares the result with the manual itself, rather than leaving a number for the reader to judge. Record the raw value too, so a reader who doubts the comparison can check it.
- **Deterministic.** No dependence on uninitialised RAM or VRAM, on reset timing, or on controller input unless the question is about those. A timing test repeats the measured code enough times to beat the counter's granularity, and subtracts a control loop.
- **Small and self-contained.** Handle TMSS (write 'SEGA' to $A14000 when the low four bits of the version register at $A10001 are not zero), set only the VDP registers the test needs, and give every exception vector a handler, so a stray exception shows a result instead of a crash.

## Rules

- **Your own code, under MIT.** Every source file starts with `SPDX-License-Identifier: MIT` (see the licence table in the [README](../README.md#licence)). Sign off every commit, as in [CONTRIBUTING.md](../CONTRIBUTING.md#licensing-of-contributions).
- **Nothing copied.** No BIOS, no code or data from a commercial ROM (game code, graphics, music, fonts), no official SDK code, and no emulator source. Write the ROM from the official manuals and public documentation, and cite the manual pages it tests in its README.
- **Source only.** Do not commit the built ROM. Add a `.gitignore` for build outputs; anyone can rebuild it with the build script.

## Toolchains

Any free toolchain that builds reproducibly is accepted. Two common choices:

- **GNU binutils for m68k** (`m68k-elf-as`, `m68k-elf-ld`, `m68k-elf-objcopy`): plain 68000 assembly with no runtime library. The example uses this.
- **[SGDK](https://github.com/Stephane-D/SGDK)** (MIT): C with a library for the VDP, controllers and sound. Name the SGDK release or commit in the ROM's README.

Whatever the toolchain, the build must be reproducible:

- a build script (`build.sh`) that runs every step, with fixed flags, and no timestamps, dates or build paths in the output;
- the toolchain name and version in the README;
- the SHA-256 of the output in the README, checked by building twice and getting the same hash.

A result report names the hash of the ROM that was run, so it can be matched to the source.

### Installing the GNU binutils toolchain

`build.sh` runs `m68k-elf-as`, `m68k-elf-ld` and `m68k-elf-objcopy`, or the tools named in the `AS`, `LD` and `OBJCOPY` environment variables. Any package that provides an m68k assembler, linker and objcopy works.

- **macOS.** Install [Homebrew](https://brew.sh/), then `brew install m68k-elf-binutils` (the [formula](https://formulae.brew.sh/formula/m68k-elf-binutils)). It installs the tools under the `m68k-elf-` prefix, so `./build.sh` needs no options once Homebrew's `bin` directory is on `PATH` (check with `command -v m68k-elf-as`).
- **Debian and Ubuntu.** `sudo apt install binutils-m68k-linux-gnu` (packages: [Debian](https://packages.debian.org/sid/binutils-m68k-linux-gnu), [Ubuntu](https://packages.ubuntu.com/search?keywords=binutils-m68k-linux-gnu&searchon=names&suite=all&section=all), in `universe`). The package uses the prefix `m68k-linux-gnu-`, which differs from the default, so name the tools:

  ```
  AS=m68k-linux-gnu-as LD=m68k-linux-gnu-ld OBJCOPY=m68k-linux-gnu-objcopy ./build.sh
  ```

  The build also needs `od`, `awk`, `dd` and `sha256sum` or `shasum`, which a standard install has.
- **Windows.** Use [WSL](https://learn.microsoft.com/windows/wsl/install) with Debian or Ubuntu and follow the Linux steps inside it. No native Windows package has been checked.

### Toolchain version and the expected hash

Print the version with `m68k-elf-as --version` (or the tool named in `AS`). The example's README records the SHA-256 for GNU Binutils 2.47; distribution packages may ship a different version, and a different version may encode the same source differently.

If the hash differs from the README:

1. Build twice and confirm both builds give the same hash.
2. In the pull request that adds the result, also add a known-good line to the ROM's README under its build hash: the binutils version and the full SHA-256 from those two builds.
3. The results row's first eight hex digits must match one known-good line, so every result can be traced to a full hash and the toolchain version that produces it. A result whose hash matches no known-good line is not accepted.

## Layout

One folder per ROM, named after the id of the note it tests:

```
test-roms/<note-id>/
  README.md     question, manual cite, what the ROM does, expected result for each answer,
                build steps, expected SHA-256, results table
  main.s        source (any number of files)
  build.sh      reproducible build
  .gitignore    build outputs
```

- The note must exist. If the behaviour has no note yet, propose the note first (see [CONTRIBUTING.md](../CONTRIBUTING.md#step-by-step)), in the same pull request or an earlier one.
- Keep `README.md` as the only markdown file in the folder. `tools/check_notes.py` reads every other `.md` file two folders deep as a note.
- A second ROM for the same note goes in `test-roms/<note-id>-<short-name>/`.
- When copying the example, replace the SHA-256 and the size in the new README with the values from the new ROM's own build, and clear the results table.

## Worked example: a VDP register question

The ROM in [`vdp-vsram-entry-width/`](vdp-vsram-entry-width/) tests the note [VSRAM entries are 11 bits wide](../vdp/vsram-entry-width.md). This section shows how its design follows from the note, as a model for questions that are not about the 68000.

**The disputed point.** The Technical Overview contradicts itself: its terminology list gives each of the 40 VSRAM entries 10 bits, while its VSRAM access and vertical scroll pages show 11. Both emulators the note cites read back 11. The question the ROM asks is therefore narrow: how many bits of an entry come back unchanged from a data port read.

**The list of answers.** Every source gets its own result, decided before any code was written: 11 bits (the Overview's later pages and both emulators), 10 bits (the terminology list), and 16 bits, which no source cited by the note gives but which a stored-everything VDP would show and which must not be mistaken for either. (When the ROM was run, MAME gave exactly this answer, which is why it has its own colour.) Anything else, including entries that disagree with each other, is a fourth answer, and the usual two remain: an exception, and "did not finish". The manual has no single answer here, so green goes to the answer of the pages the note relies on, and the README names the source behind every colour.

**Why more than one pattern.** Writing $FFFF to every entry, as the note suggests, shows which bits can hold a 1 but not which can hold a 0, and a bit stuck at 1 would pass. The ROM also writes $AAAA and $5555, which give every bit both values. It counts a bit as stored only when it reads back what was written in all three passes, so a stuck bit removes itself rather than inflating the answer.

**Bits that are not stored.** A data port read always returns 16 bits, and the note says both emulators fill the bits above the stored ones from the VDP's write FIFO. Comparing raw words with $07FF would then depend on whatever was last written to the FIFO. Before each read pass the ROM writes the pattern's complement to VRAM enough times to fill the FIFO, so a FIFO-filled bit always reads opposite to the pattern and falls out of the count. A bit filled from anywhere else that does not follow the pattern falls out too, because the $AAAA and $5555 passes disagree with any fixed value. The answer is a mask of stored bits, $07FF, $03FF or $FFFF, rather than a raw value whose top bits are noise.

**Keeping the screen readable.** VSRAM holds the vertical scroll values, so writing it moves the planes. With every palette entry set to the result colour, a moved plane looks the same as a still one, and the screen stays one colour throughout.

**Colours and codes.** Code 1 green is 11 bits, code 2 red is 10, code 3 yellow is 16, code 4 cyan is anything else, code 5 magenta is an exception, and code 0 blue is set first and stays if the test stops. Every answer a source gives has a colour of its own, so the screen alone tells a reader which source the console agrees with.

**The RAM block.** After 'ERRT' and the code, the block holds the common mask, the first entry whose mask differs (or $FFFF), the number of entries tested, the raw reads of the first and last entries in each pass, and all 40 masks. The raw reads let a reader check the classification by hand: with the FIFO fill that Genesis Plus GX and BlastEm model, the three passes read $07FF, $52AA and $AD55; BlastEm's run gives exactly those values. The per-entry masks show where a cyan result came from.

## Reading the result

The colour is the result: green, red, yellow or blue, as the ROM's README lists. For a quick check the colour is enough.

**In an emulator.** The colour shows on the emulator's screen. To read the result block in work RAM, use an emulator with a debugger that can show memory. [MAME](https://www.mamedev.org/) is one: its [debugger](https://docs.mamedev.org/debugger/index.html) has memory viewer windows and [memory commands](https://docs.mamedev.org/debugger/memory.html) such as `dump`, and it emulates the Genesis (its `genesis` system, with the ROM loaded in the cartridge slot). Open the 68000's memory at $FF0000 and compare with the block layout in the ROM's README; some emulators show work RAM with the bytes of each word swapped. An emulator run is evidence about that emulator only (see [Reporting results](#reporting-results)).

**On a real console.** Copy the ROM to a flash cart, power on the console with the cart inserted and read the screen colour. The colour is the console result for this ROM. The example does not save the RAM block to SRAM or show it in any menu, so the block cannot be read on a console unless the ROM is extended to do so.

## Reporting results

Add a row to the results table in the ROM's README, by pull request. Columns:

| Column | Contents |
| --- | --- |
| Console model and revision | For example Model 1 VA6, Model 2 VA4, Nomad, a clone by name. Blank for an emulator run. |
| Region | NTSC-J, NTSC-U or PAL, and the console's region setting if it was changed. |
| Cart | The flash cart or development cart used, and its firmware version. |
| Emulator and version | The emulator and its version or commit, for an emulator run. Blank for a console run. |
| ROM SHA-256 (first 8) | The first eight hex digits of the hash of the ROM that was run. |
| Result | The colour and the result code. |
| Recorded values | One column per raw value the ROM records; the example has a Stacked PC column. |
| Date | The date of the run, ISO format. |
| Reported by | A GitHub user name, or a link to the issue or comment with the report. |

What each kind of run is evidence for:

- **An emulator run is evidence about that emulator only.** It shows whether the emulator matches the ROM's expectation; it does not raise a note's grade, because the emulator may be wrong in the same way as the manual. A disagreement between an emulator and a console result is worth a note of its own.
- **A run on a real console** is the published result that the `test-rom` level needs (see the evidence levels in the [README](../README.md#evidence-levels)). Give the details listed in [CONTRIBUTING.md](../CONTRIBUTING.md#reporting-a-hardware-measurement): console model and revision, region, chip revisions if known, and whether the run was repeated or other consoles agree. Passing `tools/check_notes.py` alone does not establish the `test-rom` grade: the checker cannot tell whether a linked result records a console run, so a reviewer confirms the run details (console model, region, cart) in the linked report.
- **The `hardware` level** is for a direct measurement on a real console, such as a logic analyser or oscilloscope capture, described as in [CONTRIBUTING.md](../CONTRIBUTING.md#reporting-a-hardware-measurement).

After a console result is merged, the note can be raised to `test-rom` with two rows in `evidence.tsv` (and the matching bullets in the note's `## Evidence` section), both pinned to a commit of this repository that contains the result:

| Row | `evidence_type` | `source_kind` | `target` |
| --- | --- | --- | --- |
| The ROM | `test-rom` | `test-rom` | the test's source lines: `.../blob/<commit>/test-roms/<note-id>/main.s#Ln-Lm` |
| The result | `test-rom` | `test-rom-result` | the results row: `.../blob/<commit>/test-roms/<note-id>/README.md#Ln`, or a GitHub issue comment |

`tools/check_notes.py` requires both rows for a `test-rom` grade and the same `project` value on both. The note's bullet for the ROM is `- Test ROM: [<project>, <test name>](<target>)`, and the result row's `note` column ends with `Covers: <test name>`. For the example ROM that could be project `megadrive-errata test ROM`, bullet text `megadrive-errata test ROM, MOVE.B D0,A0` and `Covers: MOVE.B D0,A0`. If the console result differs from the manual, the note's `agreement` can become `manual-wrong`, with the manual's wording kept and cited. The reviewer checks that the ROM at that commit builds to the hash in the results row.

## AI-assisted contributions

Notes and test ROMs may be drafted with AI tools, as the notes in this repository are. The rules do not change: every claim needs a cited source, every ROM needs a reproducible build, and every result needs a run that someone actually did and reported. A result is never written from what a model predicts a console would do. Tools that read this repository should use its machine-readable files rather than the prose: the note frontmatter (`id`, `evidence`, `agreement`), `evidence.tsv` (one row per evidence item, with its `source_kind` and pinned `target`) and `inventory.tsv` (the cited documents). `tools/check_notes.py` documents and checks the rules those files follow.

## Submitting

1. Fork the repository and create a branch for the new ROM.
2. Copy the example folder to `test-roms/<note-id>/`, change the source, README and results table, and replace the SHA-256 and size (see [Layout](#layout)).
3. Commit with `git commit -s`, which adds the sign-off required by the [Developer Certificate of Origin](../CONTRIBUTING.md#licensing-of-contributions).
4. Install the checker's one dependency (`pip install pyyaml`, or the distribution's PyYAML package), then run `python3 tools/check_notes.py` from the repository root.
5. Open a pull request using the template in `.github/PULL_REQUEST_TEMPLATE.md`.

[CONTRIBUTING.md](../CONTRIBUTING.md) has the detail on licensing, notes and evidence.

## Checklist for a new ROM

- [ ] The folder is `test-roms/<note-id>/` and the note exists.
- [ ] Every source file has an MIT SPDX header; nothing is copied from a BIOS, a commercial ROM, an official SDK or an emulator.
- [ ] Each possible answer, and "did not finish", has its own colour or message, and the result is also in work RAM or SRAM.
- [ ] TMSS is handled and every exception vector has a handler.
- [ ] `build.sh` builds it; two builds give the SHA-256 written in the README, with the toolchain version.
- [ ] The README cites the manual pages, says what each result means, and has an empty results table.
- [ ] The built ROM is not committed, and `python3 tools/check_notes.py` passes.

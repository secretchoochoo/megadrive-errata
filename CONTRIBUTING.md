# Contributing

Thank you for helping. Reports and questions go in GitHub issues; changes go in pull requests; both use the templates in this repository. Matters that must stay private (security or conduct) go through Security → Report a vulnerability, see [SECURITY.md](SECURITY.md). This project lists what the official Mega Drive / Genesis, 32X and Mega-CD documents get wrong, and how we know. Please read the [README](README.md) first, and follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## What we accept

- **A new erratum** with evidence: the manual says one thing and a source you can point to says another. A statement that is unclear, or that two official documents contradict, counts too when it would mislead a programmer.
- **An evidence upgrade:** a pinned emulator source line, a test ROM result or a hardware measurement for an existing note.
- **A correction** to a note: a wrong page number, a wrong claim, a broken link.
- **A disagreement** with a grade, with the source that supports your view.

A test ROM is accepted only with its full source under MIT. Its build may not embed code or data from a commercial ROM or an official SDK. [Submitting a test ROM](test-roms/README.md) covers what makes a good one, the toolchains, the `test-roms/<note-id>/` layout and how to report a result.

A new note starts from a statement in an official document. We no longer add notes for statements that turn out to be right, or for facts the manuals do not mention, however useful; [NOTES.md](NOTES.md) keeps the earlier confirmed ones.

We do not accept uploaded manuals, scans, page images or long quotations, and we do not accept claims without a source.

## The rules

1. **Evidence ladder.** A note's `evidence` is the highest level reached: `manual`, `manuals-agree`, `community`, `emulator`, `test-rom`, `hardware`. The README table says what each level needs. `manual-wrong` needs `emulator` or higher. Two forks of one emulator are one emulator: the checker catches forks that keep the name, start with it or are on its alias list, and reviewers check for renamed forks it misses.
2. **Pinned links.** Every GitHub link in a note, frontmatter and protocol-relative `//github.com/...` links included, must be `https://github.com/OWNER/REPO/blob/<full 40-character commit SHA>/PATH#Ln` or `#Ln-Lm`, or an issue comment (a line anchor is left out only for binary data files). Branch names, `tree/` links, short hashes, `raw.githubusercontent.com` and gist links are refused, because they can change under the claim. Other sites (for example Plutiedev) count as `community` evidence only.
3. **Cite the manual by file and page.** Name the document as listed in `inventory.tsv` (in a `Sources` bullet, with the file name in backticks) and the printed or PDF page. `Sources` holds only bullets, and every file named in backticks there must be in `inventory.tsv`. If a document is not in `inventory.tsv` yet, add a row for it, with metadata only.
4. **Short phrases only.** Put facts in your own words. Quote at most a few words, and never copy a table or a paragraph. Never upload a PDF or a page image; `.gitignore` refuses them.
5. **Impersonal voice.** Write "the manual says", not "I think". No first person.
6. **One fact per note.** If a note needs "and also", it is two notes.

## What the checker enforces

`python3 tools/check_notes.py` rejects a note that breaks any of these, besides the rules above.

- Each `## Evidence` bullet is paired with the `evidence.tsv` row for the same note in the same position, so the bullets are in the same order as the rows.
- Each Evidence bullet holds one link.
- No link in `## Evidence` sits outside a bullet.
- The `id` equals the note's path without `.md`, with `/` replaced by `-`.
- A `manual-wrong` note cites a manual page (`p.N`, `page N`, a table or a bulletin number) in its fact paragraph or in `## Notes`.
- The prose has no first-person words (I, we, my, our, me, us), outside code spans and links.

## Step by step

1. Search the notes for the register or behaviour first; one may exist already.
2. Open an issue with one of the forms (new erratum, correction or evidence upgrade), or go straight to a pull request.
3. For a new note, copy `templates/note.md` into the right folder (`cpu/68000/`, `vdp/`, `sound/`, `z80-bus/` or a new area), fill it in, and add one row to `evidence.tsv` for each item in its `## Evidence` section. Every link in that section counts as evidence, so keep code and HTML out of it and put them in `## Notes`. The checker skips a URL shown as code only in a few simple layouts, and counts it everywhere else.
4. Keep double quotes out of the `.tsv` files (use single quotes), because they break GitHub's table view; the checker rejects them. Run `python3 tools/check_notes.py` (it needs PyYAML). If you changed `inventory.tsv`, run `python3 tools/make_inventory_md.py` as well. Run `python3 tools/make_notes_md.py` after adding a note or changing its title or grade; a new `manual-wrong` note also needs a row in the README errata table.
5. Open a pull request using the template.

**What review checks:** that the checker passes, that every link opens at the cited lines, that the grade matches what the sources show, that no manual text is copied, and that the wording is impersonal. A grade is never raised without a pinned source the reviewer can open.

## Reporting a hardware measurement

A measurement is the strongest evidence, and the easiest to doubt, so say how it was made. Include:

- console model and revision (for example Model 1 VA6, Model 2 VA4, Nomad, a clone), and the region;
- the chip revisions if known (discrete YM2612, integrated YM3438 and so on);
- how it was measured (a test ROM run on the console, a logic analyser, an oscilloscope);
- the test ROM or code, as a link pinned to a commit or as a source listing, and the exact result you saw (for a ROM in `test-roms/`, a row in its results table; see [Reporting results](test-roms/README.md#reporting-results));
- whether you ran it more than once, and whether other consoles agree.

## Licensing of contributions

Inbound is the same as outbound: you license your contribution under the licence the README table gives for each file you change. Note prose is CC BY 4.0, data (the `.tsv` files and frontmatter) is CC0 1.0, and code and test ROMs are MIT. Sign off every commit (`git commit -s`), which adds `Signed-off-by: Your Name <email>`. Signing off certifies the [Developer Certificate of Origin 1.1](https://developercertificate.org/): you wrote the change, or otherwise have the right to submit it under these licences. It also confirms that the change contains no copied manual text.

## When sources disagree

A note whose `agreement` is `conflict` has sources that disagree and no evidence that settles it. To settle one:

1. Open an issue naming the note and the evidence you propose. Put each side's source and pinned link in the issue.
2. Reviewers check each link. Two accurate emulators, or one built from die photographs, that agree with one side settle it as `manual-wrong` (if the manual is on the losing side) or `consistent`. A test ROM or a hardware measurement settles it more strongly.
3. If the evidence is still split, the note stays `conflict` and records both readings. A note is never changed to hide a disagreement.
4. Reviewers decide by the rules above and explain the grade in the pull request. Anyone can reopen the question with new evidence.

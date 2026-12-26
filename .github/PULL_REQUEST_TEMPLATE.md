## What this changes

<!-- New note, evidence upgrade, correction or grade change. Name the note ids. -->

## Checklist

- [ ] `python3 tools/check_notes.py` passes (and `python3 tools/make_inventory_md.py` was run if `inventory.tsv` changed).
- [ ] Every GitHub evidence link is `blob/<full 40-character SHA>/path#L...` and I opened it and confirmed it shows what the note says.
- [ ] Every evidence item has a row in `evidence.tsv`, with the right `source_kind` and `project`.
- [ ] No manual text is copied (only short phrases), and no PDF or page image is added.
- [ ] Manual citations name an `inventory.tsv` file and a page.
- [ ] The evidence level and agreement are honest: nothing is raised without a pinned source, and `manual-wrong` has `emulator` evidence or higher.
- [ ] Prose is impersonal and covers one fact per note.
- [ ] I agree that my prose is licensed CC BY 4.0, my data CC0 1.0 and my code and test ROMs MIT, and I have the right to submit it.
- [ ] Every commit is signed off (DCO), and nothing is copied from a manual.
- [ ] No tool footers or AI trailers, and no internal process detail (scan output, local branch or machine names, file paths, private issue numbers). The description says what changed, why, and the evidence grade in public terms.

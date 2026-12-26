# Before the repository goes public or takes outside contributions

Checklist for the maintainer. None of this is done yet.

- [ ] **Scrub the history.** Merge commits and branch names show account and branch names. At release time, squash the work into a fresh repository (or rewrite history), then check `git log --all` for names, emails and branch names that should not be public. Do not do this before release.
- [ ] **Search for project-identifying terms.** Grep the tree and the full history for names of other projects, employers, internal hostnames and tracker keys, and for anything that points at the project the notes were first written for. Fix or remove each hit.
- [ ] **Confirm the licences.** `LICENSE` (CC BY 4.0, note prose), `LICENSE-data` (CC0 1.0, `.tsv`, frontmatter, `INVENTORY.md`, `templates/note.md`) and `LICENSE-code` (MIT, `tools/`, scripts and test ROMs) are the intended choice, and the README Licence table states which covers what.
- [ ] **Licence before contributions.** Confirm a licence is chosen and a contribution statement is in the README before accepting any outside issue or pull request.
- [ ] **No documents.** Confirm no PDF, scan, image or document excerpt is in the tree or the history (`.gitignore` refuses the formats; check history too). `inventory.tsv` holds metadata only.
- [ ] **Run the checker.** `python3 tools/check_notes.py` and `python3 tools/check_notes.py --self-test` both exit 0.
- [ ] **Re-check pinned links.** Open each URL in `evidence.tsv` and confirm it still resolves to the cited lines.
- [ ] **Enable private reporting.** After making the repository public, enable private vulnerability reporting (Settings → Security → Private vulnerability reporting), then confirm the "Report a vulnerability" button appears under the Security tab. `SECURITY.md` and `CODE_OF_CONDUCT.md` point readers to it. It cannot be enabled on a private repository.
- [ ] DCO enforced: a CI step fails a PR when any commit lacks Signed-off-by (use a few lines of shell in an Actions workflow, not a third-party app).
- [ ] Optional: REUSE 3.x compliance (LICENSES/ + REUSE.toml, reuse lint) before the first outside PR.

# Release checklist

Checklist for the maintainer before a release or a change of visibility.

- [ ] **Run the checks.** `python3 tools/check_notes.py`, `python3 tools/check_notes.py --self-test` and `python3 tools/make_inventory_md.py --check` all exit 0.
- [ ] **Re-check pinned links.** Open each URL in `evidence.tsv` and confirm it still resolves to the cited lines.
- [ ] **Confirm the licences.** `LICENSE` (CC BY 4.0), `LICENSE-data` (CC0 1.0) and `LICENSE-code` (MIT) cover the paths the README Licence table states, and the table is current.
- [ ] **No documents.** Confirm no PDF, scan, image or document excerpt is in the tree or the history (`.gitignore` refuses the formats; check history too). `inventory.tsv` holds metadata only.
- [ ] **Enable private reporting.** Once the repository is public, enable private vulnerability reporting (Settings, then Security, then Private vulnerability reporting), then confirm the "Report a vulnerability" button appears under the Security tab. `SECURITY.md` and `CODE_OF_CONDUCT.md` point readers to it.
- [ ] **Sign-off check is required.** The `checks` workflow fails a pull request with a commit that has no `Signed-off-by` line for its author; confirm it is still a required status check on `main`.

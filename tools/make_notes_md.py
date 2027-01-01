#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Generate NOTES.md, every note grouped by its `agreement` value.

Usage: python3 tools/make_notes_md.py [--check]

Without arguments it rewrites NOTES.md. With --check it exits 1 when NOTES.md
differs from a fresh generation, or when the errata table in README.md does not
link exactly the `manual-wrong` notes. Do not edit NOTES.md by hand.
"""
import os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check_notes import ROOT, note_files, parse

GROUPS = [
    ("manual-wrong", "The manual is wrong", "Evidence contradicts the manual. These are the errata; README.md says what each one gets wrong."),
    ("conflict", "Disputed", "Sources disagree and the evidence does not settle it."),
    ("open", "Open", "Nothing found beyond the manual yet, or too little to call."),
    ("consistent", "Checked: the manual is right", "Not errata. Kept so nobody has to check them again."),
]


def load():
    notes = []
    for path in note_files(ROOT):
        fm, _ = parse(open(path, encoding="utf-8").read())
        if not fm or any(k not in fm for k in ("title", "evidence", "agreement")):
            sys.exit("%s: frontmatter lacks title, evidence or agreement" % path)
        if fm["agreement"] not in {g[0] for g in GROUPS}:
            sys.exit("%s: unknown agreement %r" % (path, fm["agreement"]))
        notes.append((os.path.relpath(path, ROOT).replace(os.sep, "/"), fm))
    return notes


def render(notes):
    out = ["# All notes, by verdict", "",
           "This page is generated from the notes by `tools/make_notes_md.py`; do not edit it by hand.", ""]
    for key, heading, intro in GROUPS:
        rows = [(p, fm) for p, fm in notes if fm["agreement"] == key]
        out += ["## %s (%d)" % (heading, len(rows)), "", intro, "", "| Area | Note | Evidence |", "| --- | --- | --- |"]
        out += ["| `%s` | [%s](%s) | %s |" % (os.path.dirname(p), fm["title"].replace("|", "\\|"), p, fm["evidence"])
                for p, fm in rows]
        out.append("")
    return "\n".join(out).rstrip("\n") + "\n"


def table_problems(readme, notes):
    """Differences between the README errata table's links and the manual-wrong notes."""
    part = re.search(r"^## The errata\n(.*?)(?=^## )", readme, re.M | re.S)
    if not part:
        return ["README.md has no '## The errata' section"]
    linked = re.findall(r"^\|.*\]\(([^)#]+\.md)\) \|$", part[1], re.M)
    wrong = {p for p, fm in notes if fm["agreement"] == "manual-wrong"}
    return (["README.md errata table links %s twice" % p for p in sorted({p for p in linked if linked.count(p) > 1})]
            + ["README.md errata table lacks %s" % p for p in sorted(wrong - set(linked))]
            + ["README.md errata table links %s, which is not manual-wrong" % p for p in sorted(set(linked) - wrong)])


def main():
    notes = load()
    text = render(notes)
    path = os.path.join(ROOT, "NOTES.md")
    if "--check" not in sys.argv:
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
        return 0
    cur = open(path, encoding="utf-8").read() if os.path.exists(path) else None
    bad = [] if cur == text else ["NOTES.md is out of date; run python3 tools/make_notes_md.py"]
    bad += table_problems(open(os.path.join(ROOT, "README.md"), encoding="utf-8").read(), notes)
    print("\n".join(bad) if bad else "NOTES.md and the README errata table match the notes")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())

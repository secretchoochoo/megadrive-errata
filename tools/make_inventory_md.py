#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Generate INVENTORY.md, a readable view of inventory.tsv.

Usage: python3 tools/make_inventory_md.py [--check]

Without arguments it rewrites INVENTORY.md. With --check it exits 1 when
INVENTORY.md differs from a fresh generation. Do not edit INVENTORY.md by hand.
"""
import csv, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AREAS = ["genesis", "68000", "sound", "z80", "mega-cd", "32x", "tooling"]
HEADINGS = {
    "genesis": "Genesis system, VDP, service and general documents",
    "68000": "68000",
    "sound": "Sound",
    "z80": "Z80",
    "mega-cd": "Mega-CD",
    "32x": "32X",
    "tooling": "Tooling",
}


def cell(s):
    return s.replace("|", "\\|").replace("\n", " ")


def render(rows):
    by = {a: [] for a in AREAS}
    for r in rows:
        by.setdefault(r["area"], []).append(r)
    titles = sorted(((r["original_filename"], "%s, %s" % (r["title"], r["revision"]) if r["revision"] != "unknown" else r["title"]) for r in rows), key=lambda x: -len(x[0]))
    out = [
        "# Source document inventory",
        "",
        "This page is generated from `inventory.tsv` by `tools/make_inventory_md.py`; do not edit it by hand. "
        "The SHA-256 hashes, original file names and source details live in `inventory.tsv`. "
        "No document is stored in this repository; titles link to where the file was obtained when a link is known.",
        "",
    ]
    for a in AREAS + sorted(k for k in by if k not in AREAS):
        rs = by.get(a)
        if not rs:
            continue
        out += ["## %s (%d)" % (HEADINGS.get(a, a), len(rs)), "", "| Title | Revision | Date | Pages |", "| --- | --- | --- | --- |"]
        notes = []
        for r in rs:
            t = cell(r["title"])
            if r["source"].startswith("http"):
                t = "[%s](%s)" % (t, r["source"])
            out.append("| %s | %s | %s | %s |" % (t, cell(r["revision"]), cell(r["date"]), cell(r["pages"])))
            d = r["duplicate_of"]
            if d and d != "none":
                for fn, title in titles:
                    d = d.replace(fn, "\u201c%s\u201d" % title)
                d = re.sub(r"\.\.\._(\S+?)\.pdf", lambda m: m.group(1).replace("_", " "), d)
                if d.startswith("none; "):
                    d = d[len("none; "):]
                notes.append("*%s, %s*: %s" % (r["title"], r["revision"], d))
        if notes:
            out += ["", "Duplicates and revisions:"] + ["- " + n for n in notes]
        out.append("")
    return "\n".join(out).rstrip("\n") + "\n"


def load():
    with open(os.path.join(ROOT, "inventory.tsv"), newline="") as f:
        return list(csv.DictReader(f, delimiter="\t"))


def main():
    text = render(load())
    path = os.path.join(ROOT, "INVENTORY.md")
    if "--check" in sys.argv:
        cur = open(path).read() if os.path.exists(path) else None
        if cur != text:
            print("INVENTORY.md is out of date; run python3 tools/make_inventory_md.py")
            return 1
        return 0
    open(path, "w").write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())

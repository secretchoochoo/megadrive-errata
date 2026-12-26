---
id: "{{ID}}"
title: "{{TITLE}}"
area: "{{AREA}}"
evidence: "{{EVIDENCE}}"
agreement: "{{AGREEMENT}}"
---

<!-- Copy this file into the area folder, rename it after the id, replace every double-curly placeholder and delete these comments. Quote all five frontmatter values. -->

# {{TITLE}}

{{FACT}}

## Sources

- *{{DOCUMENT_TITLE}}* (revision as listed in inventory.tsv), p.{{PAGE}}. Inventory: `{{DOCUMENT_FILE}}`.

<!-- One bullet per official document. Name the file exactly as in the original_filename column of inventory.tsv. manuals-agree needs two different documents (not two scans or editions of the same text). -->

## Evidence

- Emulator: [{{LABEL}}]({{PINNED_URL}}). {{WHAT_THE_SOURCE_SHOWS}}

<!-- Keep this section only when there is evidence beyond the manuals; otherwise delete it and use evidence "manual" or "manuals-agree". One bullet per item, in the same order as the evidence.tsv rows for this id. GitHub links: full 40-character SHA plus line range. -->

## Notes

{{NOTES}}

<!-- Optional. Caveats, differences between documents, open questions. -->

#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Check the fact notes against the note format.

Usage: python3 tools/check_notes.py [--self-test]

Rules checked per note:
  * frontmatter parses as YAML (PyYAML) and has exactly id, title, area, evidence, agreement, with allowed values,
    and no key appears twice (PyYAML alone would keep only the last value);
  * agreement manual-wrong needs evidence at emulator or higher;
  * evidence above manuals-agree needs an Evidence section, at least one row in
    evidence.tsv for the note, and a row of a type that supports the level;
  * the Evidence section's URLs and the evidence.tsv rows for the note are the same set;
  * emulator evidence needs two distinct emulators, or one die-derived repository
    (nukeykt/Nuked-MD, nukeykt/Nuked-OPN2). Emulators are counted from the target
    URLs, not from the project label: a fork or mirror that keeps the repository
    name, or whose name starts with a known emulator's (EMULATOR_PREFIXES) or is
    listed in NAME_ALIASES, counts once, and SingleStepTests/m68000 counts as MAME
    (FAMILY_ALIASES). Other renamed forks are left to review;
  * GitHub evidence URLs have the form
    https://github.com/OWNER/REPO/blob/<40-hex commit>/PATH#Ln or #Ln-Lm
    (the line anchor is omitted only for binary data files, .bin); other
    GitHub forms (tree, branches, short hashes, repo links, raw.githubusercontent.com,
    gist) are rejected, hosts are compared case-insensitively, and a non-GitHub URL
    is allowed only for community evidence;
  * every GitHub link anywhere in a note, frontmatter included (markdown, autolink,
    bare or protocol-relative //github.com URL), is pinned in that form or is an
    issue comment, and no '## ' section heading appears twice; every URL (note links
    and evidence.tsv targets) is normalised once before any match or comparison:
    '//host' becomes 'https://host' and scheme and host are lower-cased;
  * Sources holds bullets only (HTML comments aside), every bullet names a file listed
    in inventory.tsv, every backticked name in Sources is listed there, and
    manuals-agree cites at least two distinct documents;
  * manuals-agree counts duplicates, scans and editions of the same text
    (inventory.tsv duplicate_of: exact duplicate of, same title and footer revision
    as, revision of, later or earlier revision of) once, and inventory.tsv has no
    circular 'revision of' chains;
  * every *.md below a top-level folder, at any depth, is a note, except under
    .github/, templates/, tools/ and test-roms/; a README.md in a note folder is checked as a
    note too. The self-test fills templates/note.md and checks the result passes;
  * INVENTORY.md equals a fresh generation from inventory.tsv (tools/make_inventory_md.py);
  * the Evidence section's links and the evidence.tsv rows match one to one, in order;
  * every Evidence bullet holding a link has the form '- <Label>: [<text>](<link>)', with
    Label one of Emulator, Community, Test ROM, Test ROM result, Hardware (a
    parenthesised qualifier may follow), the label allows its paired row's
    source_kind (LABEL_KINDS), and the bullet names the row's project: a Test ROM
    bullet's text starts with '<project>, ', a Test ROM result bullet names it
    anywhere after the label, any other bullet names it in the link text (whole
    word, any case, a trailing parenthesised part of the project left out);
  * the note has no first-person wording (I, we, my, our, me, us outside code spans and links);
  * a note graded community needs a community row (a documented secondary source);
  * a manual-wrong note cites the manual's page (p.N, page N, Table X-N, bulletin #N) in
    its fact paragraph or Notes;
  * a note graded test-rom needs a test-rom row and a test-rom-result row (a published
    result: a GitHub issue comment, or a pinned line of a README* file in the
    repository of a test-rom row of the same project), and every test-rom-result
    row's note must end 'Covers: name; name' with each name the label of a 'Test ROM'
    bullet backed by a test-rom row of the same project; at least one of the note's
    test-rom-result rows names the console model it ran on (CONSOLE), so a result
    with no console named cannot carry the grade alone;
  * every evidence.tsv row has a non-blank project;
  * the self-test asserts the specific error each bad case must produce, and that it
    produces no other;
  * evidence_type and source_kind pair up (hardware-hardware, test-rom-test-rom or test-rom-result,
    emulator-emulator or die-derived, community-community);
  * the id equals the path without .md with / replaced by -, no two notes share an id,
    and every evidence.tsv row's id is a note's id (id_problems);
  * inventory.tsv and evidence.tsv have exactly the documented header and field counts,
    and no *.tsv anywhere in the repository contains a double quote, which breaks
    GitHub's table view;
  * filenames in duplicate_of match as whole tokens (A.pdf never matches A.pdf-old).
"""
import csv, io, os, re, sys
from urllib.parse import urlsplit, urlunsplit

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_inventory_md

try:
    import yaml
except ImportError:
    sys.exit("check_notes.py needs PyYAML to parse frontmatter (pip install pyyaml); refusing to guess")

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEVELS = ["manual", "manuals-agree", "community", "emulator", "test-rom", "hardware"]
AGREEMENTS = {"consistent", "manual-wrong", "conflict", "open"}
KEYS = ["id", "title", "area", "evidence", "agreement"]
# evidence_type values that can support each level
SUPPORT = {
    "community": {"community", "emulator", "test-rom", "hardware"},
    "emulator": {"emulator", "test-rom", "hardware"},
    "test-rom": {"test-rom", "hardware"},
    "hardware": {"hardware"},
}
TYPES = {"emulator", "test-rom", "community", "hardware"}
PAIRS = {"emulator": {"emulator", "die-derived"}, "test-rom": {"test-rom", "test-rom-result"}, "hardware": {"hardware"}, "community": {"community"}}
KINDS = {"emulator", "die-derived", "test-rom", "test-rom-result", "community", "hardware"}
ISSUE_COMMENT = re.compile(r"^https://github\.com/[\w.-]+/[\w.-]+/issues/\d+#issuecomment-\d+$")
# Hosts that serve GitHub repository content. A link to any of them must use the
# pinned blob form (or be an issue comment); raw and gist links are refused.
GITHUB_HOSTS = {"github.com", "www.github.com", "raw.githubusercontent.com", "gist.github.com", "gist.githubusercontent.com"}
# Repositories that are the same emulator as another one: forks and mirrors keep
# the repository name, so a family is the repository name unless listed here.
# SingleStepTests 68000 vectors were generated from MAME's 68000 core.
FAMILY_ALIASES = {"singlesteptests/m68000": "mame"}
# Emulators the notes cite or may cite. A repository whose name starts with one
# of these (Genesis-Plus-GX-Wide, picodrive-rpi, Nuked-OPN2-java) counts as it.
EMULATOR_PREFIXES = ("genesis-plus-gx", "picodrive", "blastem", "nuked-opn2", "nuked-md", "mame")
# Known renamed forks whose name does not start with the emulator's name.
# Renamed forks on neither list are left to review.
NAME_ALIASES = {"gpgx_debugger": "genesis-plus-gx", "rg350_picodrive": "picodrive", "vectordrive": "picodrive"}
DIE_DERIVED = {"Nuked-MD", "Nuked-OPN2"}
# The label that starts an Evidence bullet, and the source_kind values its paired
# evidence.tsv row may have. A parenthesised qualifier after the label, as in
# 'Emulator (dissenting)', is allowed and ignored.
LABEL_KINDS = {
    "Emulator": {"emulator", "die-derived"},
    "Community": {"community"},
    "Test ROM": {"test-rom"},
    "Test ROM result": {"test-rom-result"},
    "Hardware": {"hardware"},
}
EVIDENCE_BULLET = re.compile(r"^- ([^:\n]+): \[([^\]]*)\]\((\S+?)\)(.*)$")
# A console model named in a test-rom-result note. "Mega Drive" or "Genesis" alone
# does not count: it names the platform, which an emulator run also matches.
CONSOLE = re.compile(r"\bModel [123]\b|\bNomad\b|\bMega Jet\b|\bTeradrive\b|\bCDX\b|\bWondermega\b|\bMulti-Mega\b")
DIE_DERIVED_REPOS = {"nukeykt/nuked-md", "nukeykt/nuked-opn2"}


def repo_identity(url):
    """OWNER/REPO of a github.com URL, lower-cased, or None."""
    m = re.match(r"https://github\.com/([^/]+)/([^/]+)/", normalize_url(url or ""), re.I)
    return "%s/%s" % (m.group(1).lower(), m.group(2).lower()) if m else None


def emulator_family(url):
    """The emulator a github.com URL belongs to, or None. Independence of
    emulators is counted on this, not on the free-text project label or on
    OWNER/REPO: a fork or mirror that keeps the repository name counts as the
    same emulator, a name that starts with one in EMULATOR_PREFIXES counts as that
    emulator, NAME_ALIASES maps other known renamed forks back to their emulator,
    and FAMILY_ALIASES joins repositories derived from one core. A renamed fork
    that is on neither list is not detected here; review catches it."""
    ident = repo_identity(url)
    if ident is None:
        return None
    if ident in FAMILY_ALIASES:
        return FAMILY_ALIASES[ident]
    name = ident.split("/")[1]
    for prefix in EMULATOR_PREFIXES:
        if name.startswith(prefix):
            return prefix
    return NAME_ALIASES.get(name, name)


def normalize_url(url):
    """The URL with a protocol-relative '//host' given https, and the scheme and
    host lower-cased, so the pinning rules see one spelling of each link."""
    if url.startswith("//"):
        url = "https:" + url
    try:
        p = urlsplit(url)
    except ValueError:
        return url
    if not p.scheme or not p.netloc:
        return url
    return urlunsplit((p.scheme.lower(), p.netloc.lower(), p.path, p.query, p.fragment))


def is_github(url):
    """True when the URL's host serves GitHub content (host compared lower-cased)."""
    try:
        host = (urlsplit(url).hostname or "").lower()
    except ValueError:
        return False
    return host in GITHUB_HOSTS
PINNED = re.compile(r"^https://github\.com/[\w.-]+/[\w.-]+/blob/[0-9a-f]{40}/[^#\s]+(#L\d+(-L\d+)?)?$")


def url_problem(url, kind):
    """Return a problem string for an evidence URL, or None."""
    url = normalize_url(url)
    if kind == "test-rom-result":
        if ISSUE_COMMENT.match(url) or (PINNED.match(url) and "#L" in url and is_readme(url)):
            return None
        return "test-rom-result target must be a GitHub issue comment (.../issues/N#issuecomment-N) or a pinned README line (blob/<40-hex>/.../README*#Ln): %s" % url
    if is_github(url):
        if not PINNED.match(url):
            return "GitHub URL is not blob/<40-hex commit>/path#L: %s" % url
        path = url.split("#")[0]
        if "#" not in url and not path.endswith(".bin"):
            return "GitHub URL needs a #L line anchor: %s" % url
        return None
    if kind != "community":
        return "non-GitHub URL allowed only for community evidence: %s" % url
    return None


def is_readme(url):
    """True when a blob URL's file name starts with README (any case)."""
    return os.path.basename(url.split("#")[0]).lower().startswith("readme")


URL_IN_TEXT = re.compile(r"(?:https?:)?//[\w-]+(?:\.[\w-]+)+[^\s)<>\]`'\"]*", re.I)


def strip_spans(line):
    """(line with every inline code span that holds a URL and no link syntax
    emptied, whether a backtick run in the line has no closer). A span opens on
    a run of backticks not escaped by a backslash and closes on the next run of
    exactly the same length (CommonMark). A span whose text holds a bracket,
    parenthesis, angle bracket or quote is kept: if the pairing were ever
    wrong (a backtick inside a link's destination or title), the text between
    the backticks would hold that link's syntax, so it is never blanked."""
    out, i, n, unmatched = [], 0, len(line), False
    while i < n:
        c = line[i]
        if c == "\\" and i + 1 < n:
            out.append(line[i:i + 2])
            i += 2
        elif c == "`":
            j = i
            while j < n and line[j] == "`":
                j += 1
            k, close = j, None
            while k < n:
                if line[k] == "`":
                    m = k
                    while m < n and line[m] == "`":
                        m += 1
                    if m - k == j - i:
                        close = m
                        break
                    k = m
                else:
                    k += 1
            if close is None:
                unmatched = True
                out.append(line[i:j])
                i = j
            else:
                span = line[i:close]
                inner = span[j - i:len(span) - (j - i)]
                plain = URL_IN_TEXT.search(inner) and not LINK_SYNTAX.search(inner)
                out.append("``" if plain else span)
                i = close
        else:
            out.append(c)
            i += 1
    return "".join(out), unmatched


LINK_SYNTAX = re.compile(r"[\[\]()<>\"']")
FENCE_LIKE = re.compile(r"^\s*(`{3,}|~{3,})")
FENCE = re.compile(r"^(`{3,}|~{3,})")
# A line that may hold HTML or an autolink: inside an HTML block neither fences
# nor code spans are read, so no code is stripped from such a text at all.
HTML_LIKE = re.compile(r"<[A-Za-z/!?]")
# A link reference definition holding a backtick: its destination and title
# are not read for code spans.
REFDEF_TICK = re.compile(r"^ {0,3}\[[^\]]+\]:.*`")
def link_tick(line):
    """True when a backtick may sit in an inline link's destination or title,
    where it does not open a code span: for each '](' the destination (<...>
    or a run with balanced parentheses) and an optional quoted or bracketed
    title are read as in CommonMark; a backtick in either counts, and so does
    a link that does not close on its own line (its destination or title may
    continue on the next line, where this per-line reading cannot follow it)."""
    for m in re.finditer(r"\]\(", line):
        i, n = m.end(), len(line)
        while i < n and line[i] in " \t":
            i += 1
        start = i
        if i < n and line[i] == "<":
            j = line.find(">", i)
            if j < 0:
                return "`" in line[start:]
            i = j + 1
        else:
            depth = 0
            while i < n and line[i] not in " \t":
                if line[i] == "\\" and i + 1 < n:
                    i += 2
                    continue
                if line[i] == "(":
                    depth += 1
                elif line[i] == ")":
                    if depth == 0:
                        break
                    depth -= 1
                i += 1
        if "`" in line[start:i]:
            return True
        while i < n and line[i] in " \t":
            i += 1
        if i < n and line[i] in "\"'(":
            close = ")" if line[i] == "(" else line[i]
            j = line.find(close, i + 1)
            if j < 0:
                return "`" in line[i:]
            if "`" in line[i:j]:
                return True
            i = j + 1
            while i < n and line[i] in " \t":
                i += 1
        if i >= n or line[i] != ")":
            return True
    return False


def strip_code(text):
    """text with code blanked where Markdown's reading is certain, keeping the
    line count: a URL shown as code is not a link, so the Evidence pairing must
    not count it. Anything less certain is left as it is, so an unusual layout
    can only make a note fail, never hide a link.

    Fenced code is blanked only when every fence-like line in the text starts
    at the left margin: such a line always opens a fence at top level, which
    closes on a later line of the same character, at least as long, indented
    at most three spaces and followed only by spaces or tabs, or else runs to
    the end of the text. A backtick
    opener whose info string holds a backtick is not a fence.

    Code spans are matched within one line, and only when no remaining line has
    an unmatched backtick run (so no span can cross a line end) and no line
    is a link reference definition holding a backtick or has a backtick after
    an inline link's '](' (a destination or title). If any line may hold
    HTML or an autolink ('<' then a letter, '/', '!' or '?'), nothing is
    stripped: inside an HTML block neither fences nor spans are read."""
    lines = text.split("\n")
    out = list(lines)
    if any(HTML_LIKE.search(line) for line in lines):
        return text
    if all(FENCE.match(line) for line in lines if FENCE_LIKE.match(line)):
        i = 0
        while i < len(lines):
            m = FENCE.match(lines[i])
            if m and not (m.group(1)[0] == "`" and "`" in lines[i][m.end():]):
                mark = m.group(1)
                close = re.compile(r"^ {0,3}%s{%d,}[ \t]*$" % (re.escape(mark[0]), len(mark)))
                j = next((k for k in range(i + 1, len(lines)) if close.match(lines[k])), None)
                stop = len(lines) if j is None else j + 1
                out[i:stop] = [""] * (stop - i)
                i = stop
                continue
            i += 1
    stripped = [strip_spans(line) for line in out]
    if not any(u for _, u in stripped) and not any(REFDEF_TICK.search(line) or link_tick(line) for line in out):
        out = [t for t, _ in stripped]
    return "\n".join(out)


def body_urls(text):
    """Every http(s) or protocol-relative (//host/...) URL in text: markdown
    targets, autolinks and bare URLs, with trailing sentence punctuation removed."""
    return [u.rstrip(".,;:") for u in URL_IN_TEXT.findall(text)]


def unpinned_github(url):
    """Problem string for a GitHub link anywhere in a note that is neither a
    pinned blob link nor an issue comment, else None."""
    url = normalize_url(url)
    if not is_github(url) or ISSUE_COMMENT.match(url):
        return None
    if PINNED.match(url) and ("#" in url or url.endswith(".bin")):
        return None
    return "GitHub link is not pinned (blob/<40-hex commit>/path#Ln or an issue comment): %s" % url


class FrontmatterLoader(yaml.SafeLoader):
    """SafeLoader that records repeated mapping keys instead of keeping only the
    last value, so a note cannot hide a second evidence or agreement value."""

    def construct_mapping(self, node, deep=False):
        seen = set()
        for key_node, _ in node.value:
            if key_node.tag == "tag:yaml.org,2002:merge":
                self.merge_keys = True
                continue
            key = self.construct_object(key_node, deep=deep)
            try:
                if key in seen:
                    self.repeated_keys.append(key)
                seen.add(key)
            except TypeError:
                pass
        return super().construct_mapping(node, deep=deep)


def parse(text):
    m = re.match(r"---\n(.*?)\n---\n(.*)", text, re.S)
    if not m:
        return None, text
    loader = FrontmatterLoader(m.group(1))
    loader.repeated_keys = []
    loader.merge_keys = False
    try:
        data = loader.get_single_data()
    except yaml.YAMLError as e:
        return {"__yaml_error": str(e).replace("\n", " ")}, m.group(2)
    finally:
        loader.dispose()
    if not isinstance(data, dict):
        return {"__yaml_error": "frontmatter is not a mapping"}, m.group(2)
    fm = dict(data)
    order = list(data)
    fm["__order"] = order
    fm["__repeated"] = loader.repeated_keys
    fm["__merge"] = loader.merge_keys
    return fm, m.group(2)


FIRST_PERSON = re.compile(
    r"(?<![\w/-])(?<!part )(?<!Part )(?<!Type )(?<!Table )(?<!Volume )I(?:'(?:m|ve|ll|d))?(?![\w/-])(?! (?:flag|bit|field|mask|register)\b)"
    r"|\b(?:[Mm]y|[Mm]ine|[Mm]yself|[Ww]e|[Ww]e're|[Ww]e've|[Oo]ur|[Oo]urs|[Oo]urselves|[Uu]s|[Mm]e)\b")


PAGE_CITATION = re.compile(r"\bpp?\.\s?\d+|\bpages?\s+\d+|\bTable\s+[A-Z]-\d+|\b[Bb]ulletin\s+#\d+")


def states_manual_claim(body):
    """True when the fact paragraph (before ## Sources) or the Notes section has a
    page citation: p.N, page N, Table X-N or bulletin #N."""
    head = body.split("\n## Sources")[0]
    return bool(PAGE_CITATION.search(head + "\n" + (section(body, "Notes") or "")))


def first_person(body):
    """Return the first first-person word found in prose (code spans, link
    targets and HTML comments are ignored), or None."""
    prose = re.sub(r"<!--.*?-->|`[^`]*`|\]\([^)]*\)", " ", body, flags=re.S)
    m = FIRST_PERSON.search(prose)
    return m.group(0) if m else None


def section(body, name):
    m = re.search(r"^## %s\n(.*?)(?=^## |\Z)" % re.escape(name), body, re.S | re.M)
    return m.group(1) if m else None


def ref_after(phrase, fn, text, lookbehind=""):
    """True when text has `phrase` followed by the filename as a whole token: the
    filename must end at the end of the text or before whitespace, one of ; , : )
    or a trailing dot that is itself followed by such a boundary, so A.pdf never matches inside A.pdf-old."""
    return bool(re.search(lookbehind + re.escape(phrase) + re.escape(fn) + r"(?=$|[\s;,:)]|\.(?=$|[\s;,:)]))", text))


def names_in(fn, text):
    """True when fn occurs in text as a whole token (not inside a longer name)."""
    return bool(re.search(r"(?<![\w.-])" + re.escape(fn) + r"(?=$|[\s;,:)]|\.(?=$|[\s;,:)]))", text))


def same_document_pairs(inv_rows):
    """Pairs of inventory files that inventory.tsv marks as the same document:
    an exact duplicate, a reprint or other scan of the same text, or another
    edition of it ('revision of', 'later revision of', 'earlier revision of';
    every file named in that clause, up to the next ';', is paired)."""
    names = sorted((r["original_filename"] for r in inv_rows), key=len, reverse=True)
    pairs = set()
    for r in inv_rows:
        d = r["duplicate_of"]
        for fn in names:
            if fn != r["original_filename"] and (ref_after("exact duplicate of ", fn, d) or ref_after("same title and footer revision as ", fn, d)):
                pairs.add(frozenset((r["original_filename"], fn)))
        for clause in d.split(";"):
            i = clause.find("revision of ")
            if i < 0:
                continue
            for fn in names:
                if fn != r["original_filename"] and names_in(fn, clause[i + len("revision of "):]):
                    pairs.add(frozenset((r["original_filename"], fn)))
    return pairs


def revision_cycles(inv_rows):
    """Return files that sit on a circular 'revision of' chain in inventory.tsv."""
    names = sorted((r["original_filename"] for r in inv_rows), key=len, reverse=True)
    edges = {}
    for r in inv_rows:
        d = r["duplicate_of"]
        for fn in names:
            if fn != r["original_filename"] and ref_after("revision of ", fn, d, r"(?<!earlier )"):
                edges.setdefault(r["original_filename"], set()).add(fn)
    bad = set()
    for start in edges:
        stack, seen = [start], set()
        while stack:
            for nxt in edges.get(stack.pop(), ()):
                if nxt == start:
                    bad.add(start)
                if nxt not in seen:
                    seen.add(nxt)
                    stack.append(nxt)
    return sorted(bad)


def distinct_documents(files, same_doc):
    """Number of distinct documents among files. Families are built over every
    same-document pair in the inventory, cited or not, so two cited supplements
    of one uncited base document count once."""
    groups = {f: f for f in files}
    for pair in same_doc:
        for x in pair:
            groups.setdefault(x, x)

    def find(x):
        while groups[x] != x:
            x = groups[x]
        return x
    for pair in same_doc:
        a, b = tuple(pair)
        groups[find(a)] = find(b)
    return len({find(f) for f in files})


def names_project(project, text):
    """True when text names the project: its name without a trailing
    parenthesised part ('testpico (notaz)' is named by 'testpico'), as a whole
    word, compared case-insensitively."""
    name = re.sub(r"\s*\([^)]*\)\s*$", "", project).strip() or project.strip()
    return bool(re.search(r"(?<![\w-])" + re.escape(name) + r"(?![\w-])", text, re.I))


def rom_test_name(project, text):
    """The test name in a Test ROM bullet's text '<project>, <test name>', else
    None. The project may be written in any case and without a trailing
    parenthesised part ('testpico, time loop' for 'testpico (notaz)')."""
    full = project.strip()
    short = re.sub(r"\s*\([^)]*\)\s*$", "", full).strip()
    for name in dict.fromkeys(n for n in (full, short) if n):
        if text[:len(name) + 2].lower() == name.lower() + ", ":
            rest = text[len(name) + 2:].strip()
            return rest or None
    return None


def evidence_bullet_problems(esec, mine):
    """Problems with the Evidence bullets against their paired evidence.tsv rows
    (mine, URLs normalised). Every bullet holding a URL has the form
    '- <Label>: [<text>](<link>) ...'. When the bullets' links equal the rows'
    targets in order, each bullet is paired with its row: the label must allow
    the row's source_kind (LABEL_KINDS), and the bullet must name the row's
    project: a Test ROM bullet's text starts with '<project>, ', a Test ROM
    result bullet names it anywhere after the label (its link text names the
    report), any other bullet names it in the link text (names_project)."""
    errs, parsed = [], []
    items, cur = [], None
    for line in esec.split("\n"):
        if line.startswith("- "):
            cur = [line]
            items.append(cur)
        elif not line.strip():
            cur = None
        elif cur is not None:
            cur.append(line.strip())
        elif body_urls(line):
            errs.append("Evidence link outside a bullet; give each evidence item its own bullet: %s" % line.strip()[:60])
    for item in items:
        whole = " ".join(item)
        urls = body_urls(whole)
        if not urls:
            continue
        if len(urls) > 1:
            errs.append("Evidence bullet holds more than one link; give each evidence item its own bullet: %s" % whole[:60])
            continue
        m = EVIDENCE_BULLET.match(whole)
        if not m:
            errs.append("Evidence bullet with a link must have the form '- <Label>: [<text>](<link>)': %s" % whole[:60])
            continue
        parsed.append((m.group(1), m.group(2), normalize_url(m.group(3)), m.group(4)))
    if [p[2] for p in parsed] != [r["target"] for r in mine]:
        if not errs and [normalize_url(u) for u in body_urls(esec)] == [r["target"] for r in mine]:
            errs.append("Evidence bullets do not pair one-to-one with their evidence.tsv rows")
        return errs
    for (label, text, url, rest), r in zip(parsed, mine):
        base = re.sub(r"\s*\([^)]*\)$", "", label).strip()
        allowed = LABEL_KINDS.get(base)
        if allowed is None:
            errs.append("Evidence bullet label %r is not one of %s (an optional parenthesised qualifier may follow)" % (label, sorted(LABEL_KINDS)))
            continue
        kind = r.get("source_kind")
        if kind in KINDS and kind not in allowed:
            errs.append("Evidence bullet labelled %r is paired with an evidence.tsv row of source_kind %s (allowed: %s): %s" % (label, kind, sorted(allowed), url))
        project = (r.get("project") or "").strip()
        if not project:
            continue
        if base == "Test ROM":
            ok = rom_test_name(project, text) is not None
        elif base == "Test ROM result":
            ok = names_project(project, text + rest)
        else:
            ok = names_project(project, text)
        if not ok:
            errs.append("Evidence bullet [%s] does not name its row's project %r: %s" % (text[:40], project, url))
    return errs


def check_note(text, inv_files, rows, same_doc=(), path_id=None):
    """Return a list of problems for one note. rows are evidence.tsv dicts."""
    errs = []
    fm, body = parse(text)
    if fm is None:
        return ["no frontmatter"]
    if "__yaml_error" in fm:
        return ["frontmatter is not valid YAML: " + fm["__yaml_error"][:120]]
    for k in KEYS:
        if k in fm and not isinstance(fm[k], str):
            errs.append("frontmatter value %s is not a string" % k)
    for h in sorted({h for h in re.findall(r"^## (.+?)\s*$", body, re.M) if len(re.findall(r"^## %s\s*$" % re.escape(h), body, re.M)) > 1}):
        errs.append("section '## %s' appears more than once" % h)
    for k in fm["__repeated"]:
        errs.append("key %r appears more than once in the frontmatter" % (k,))
    if fm["__merge"]:
        errs.append("frontmatter uses a YAML merge key (<<), which can hide a repeated key")
    if fm["__order"] != KEYS:
        errs.append("frontmatter keys must be exactly %s, got %s" % (KEYS, fm["__order"]))
    ev, ag = fm.get("evidence"), fm.get("agreement")
    if ag == "manual-wrong" and not states_manual_claim(body):
        errs.append("manual-wrong needs a page citation (p.N, page N, Table X-N or bulletin #N) in the fact paragraph or Notes, stating the manual's claim")
    if ev not in LEVELS:
        errs.append("bad evidence value %r" % ev)
    if ag not in AGREEMENTS:
        errs.append("bad agreement value %r" % ag)
    if ag == "manual-wrong" and ev in LEVELS and LEVELS.index(ev) < LEVELS.index("emulator"):
        errs.append("manual-wrong needs evidence emulator or higher")
    nid = fm.get("id", "")
    if not isinstance(nid, str):
        nid = ""
    if path_id is not None and nid != path_id:
        errs.append("id %r must equal the path without .md with / replaced by -, expected %r" % (nid, path_id))
    # Every URL is normalised once (normalize_url) before any match or comparison,
    # so '//github.com', 'GITHUB.COM' and 'https://github.com' are one spelling.
    mine = [dict(r, target=normalize_url(r["target"] or "")) for r in rows if r["id"] == nid]
    esec = section(body, "Evidence")
    if esec is not None:
        esec = strip_code(esec)
    urls = [normalize_url(u) for u in body_urls(esec)] if esec else []
    kind_of = {r["target"]: r.get("source_kind") for r in mine}
    project_of = {r["target"]: r.get("project") for r in mine}
    bullets_ev = [(a, b, normalize_url(u)) for a, b, u in re.findall(r"^- ([^:\n]+): \[([^\]]*)\]\((\S+?)\)", esec or "", re.M)]
    errs += evidence_bullet_problems(esec or "", mine)
    if ev in LEVELS and LEVELS.index(ev) > LEVELS.index("manuals-agree"):
        if esec is None:
            errs.append("evidence %s needs an Evidence section" % ev)
        if not mine:
            errs.append("evidence %s needs a row in evidence.tsv" % ev)
        elif not any(r["evidence_type"] in SUPPORT.get(ev, set()) for r in mine):
            errs.append("no evidence.tsv row of a type supporting level %s" % ev)
    if esec is not None and not urls:
        errs.append("Evidence section has no linked bullet")
    if urls != [r["target"] for r in mine]:
        errs.append("Evidence section links must match the evidence.tsv rows one to one, in order (links %d, rows %d)" % (len(urls), len(mine)))
    for r in mine:
        if r["evidence_type"] not in TYPES:
            errs.append("bad evidence_type %r" % r["evidence_type"])
        if not (r.get("project") or "").strip():
            errs.append("evidence.tsv row for %s has a blank project" % r["target"])
        if r.get("source_kind") not in KINDS:
            errs.append("bad source_kind %r" % r.get("source_kind"))
        elif r["source_kind"] == "die-derived" and (r.get("project") not in DIE_DERIVED or repo_identity(r["target"]) not in DIE_DERIVED_REPOS):
            errs.append("source_kind die-derived is only for %s (repositories %s)" % (sorted(DIE_DERIVED), sorted(DIE_DERIVED_REPOS)))
        elif r["source_kind"] == "emulator" and r.get("project") in DIE_DERIVED:
            errs.append("%s must be source_kind die-derived" % r["project"])
        if r["evidence_type"] in TYPES and r.get("source_kind") in KINDS and r.get("source_kind") not in PAIRS[r["evidence_type"]]:
            errs.append("evidence_type %s cannot have source_kind %s (allowed: %s)" % (r["evidence_type"], r.get("source_kind"), sorted(PAIRS[r["evidence_type"]])))
        p = url_problem(r["target"], r.get("source_kind"))
        if p:
            errs.append(p)
        if r.get("source_kind") == "test-rom-result" and PINNED.match(r["target"]) and is_readme(r["target"]):
            rom_repos = {repo_identity(x["target"]) for x in mine if x.get("source_kind") == "test-rom" and x.get("project") == r.get("project")}
            if repo_identity(r["target"]) not in rom_repos:
                errs.append("test-rom-result README line must be in the repository of a test-rom row of project %s: %s" % (r.get("project"), r["target"]))
    targets = {r["target"] for r in mine}
    for u in map(normalize_url, body_urls(text)):
        if u not in targets and unpinned_github(u):
            errs.append(unpinned_github(u))
    for r in mine:
        if r.get("source_kind") == "test-rom-result" and (r.get("project") or "").strip():
            m = re.search(r"Covers:\s*(.*?)\.?\s*$", r.get("note") or "")
            names = [n.strip() for n in m.group(1).split(";") if n.strip()] if m else []
            if not names:
                errs.append("test-rom-result row for %s needs a note ending in 'Covers: <test names>'" % r["target"])
            for n in names:
                backed = any(re.sub(r"\s*\([^)]*\)$", "", b_type).strip() == "Test ROM" and rom_test_name(r.get("project") or "", b_label) == n
                             and kind_of.get(b_url) == "test-rom"
                             and project_of.get(b_url) == r.get("project")
                             for b_type, b_label, b_url in bullets_ev)
                if not backed:
                    errs.append("test-rom-result row names %r, which is not the label of a 'Test ROM' bullet backed by a test-rom row of project %s" % (n, r.get("project")))
    if ev == "test-rom":
        kinds = {r.get("source_kind") for r in mine}
        for need in ("test-rom", "test-rom-result"):
            if need not in kinds:
                errs.append("evidence test-rom needs at least one evidence.tsv row with source_kind %s" % need)
        results = [r for r in mine if r.get("source_kind") == "test-rom-result"]
        if results and not any(CONSOLE.search(r.get("note") or "") for r in results):
            errs.append("evidence test-rom needs a test-rom-result row whose note names the console it ran on (Model 1/2/3, Nomad, Mega Jet, Teradrive, CDX, Wondermega, Multi-Mega)")
    if ev == "community" and not any(r.get("source_kind") == "community" for r in mine):
        errs.append("evidence community needs at least one evidence.tsv row with source_kind community (a secondary source that was read)")
    if ev == "emulator":
        emu = [r for r in mine if r.get("source_kind") in ("emulator", "die-derived")]
        families = {emulator_family(r["target"]) for r in emu} - {None}
        die = {repo_identity(r["target"]) for r in emu if r.get("source_kind") == "die-derived"}
        if not (len(families) >= 2 or die & DIE_DERIVED_REPOS):
            errs.append("evidence emulator needs two distinct emulators (forks, mirrors and SingleStepTests/MAME count once) or one die-derived repository, got %s" % sorted(families))
    src = section(body, "Sources")
    if src is None:
        errs.append("no Sources section")
    else:
        src = re.sub(r"<!--.*?-->", "", src, flags=re.S)
        lines = [l for l in src.split("\n") if l.strip()]
        bullets = [l for l in lines if l.startswith("- ")]
        if not bullets:
            errs.append("Sources has no bullets")
        for l in lines:
            if not l.startswith("- "):
                errs.append("Sources holds bullets only, found: %s" % l[:60])
        cited = set()
        for b in bullets:
            names = [n for n in re.findall(r"`([^`]+)`", b) if n in inv_files]
            if not names:
                errs.append("Sources bullet names no inventory.tsv file: %s" % b[:60])
            cited.update(names)
        for n in re.findall(r"`([^`]+)`", src):
            if n not in inv_files:
                errs.append("Sources names a file not listed in inventory.tsv: %s" % n)
        if ev == "manuals-agree" and distinct_documents(cited, same_doc) < 2:
            errs.append("manuals-agree needs Sources citing at least two distinct documents (duplicates and scans of the same text count once)")
    if first_person(body):
        errs.append("first-person wording: %r" % first_person(body))
    return errs


def inventory_problem(current, inv_rows):
    """True when INVENTORY.md text differs from a fresh generation."""
    return current != make_inventory_md.render(inv_rows)


INVENTORY_COLS = ["title", "publisher", "revision", "date", "pages", "sha256", "original_filename", "duplicate_of", "source", "area"]
EVIDENCE_COLS = ["id", "evidence_type", "source_kind", "project", "target", "note"]


def quote_problems(text):
    """Lines of a TSV text that contain a double quote. GitHub's TSV renderer
    treats a quote inside a field as broken quoting, so none is allowed."""
    return ["line %d contains a double quote; use a single quote (') instead" % i
            for i, l in enumerate(text.split("\n"), 1) if '"' in l]


def all_tsvs():
    """Every *.tsv file in the repository (any name, any folder), so a renamed
    or newly added table is still quote-checked."""
    found = []
    for dirpath, dirnames, files in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if d != ".git"]
        found += [os.path.join(dirpath, f) for f in files if f.endswith(".tsv")]
    return sorted(found)


def quote_failures(files):
    """files maps a name to its text; return 'name: problem' strings."""
    return ["%s: %s" % (n, q) for n, t in sorted(files.items()) for q in quote_problems(t)]


def tsv_problems(text, cols):
    """Problems with a TSV text: the header must be exactly `cols` and every row
    must have exactly that many fields. Parsed with csv.reader, so LF and CRLF
    line endings give the same result."""
    quotes = quote_problems(text)
    if quotes:
        return quotes
    reader = csv.reader(io.StringIO(text, newline=""), delimiter="\t")
    problems = []
    header = None
    for row in reader:
        if not row:
            continue
        if header is None:
            header = row
            if header != cols:
                return ["header must be exactly %s" % "\t".join(cols)]
        elif len(row) != len(cols):
            problems.append("line %d has %d fields, expected %d" % (reader.line_num, len(row), len(cols)))
    if header is None:
        return ["header must be exactly %s" % "\t".join(cols)]
    return problems


def load_tsv(path, cols=None):
    if cols is not None:
        probs = tsv_problems(open(path, newline="").read(), cols)
        if probs:
            sys.exit("%s: %s" % (os.path.basename(path), "; ".join(probs[:5])))
    with open(path, newline="") as f:
        return list(csv.DictReader(f, delimiter="\t"))


NOT_NOTE_DIRS = {".git", ".github", "templates", "tools", "test-roms"}


def note_files(root):
    """Every *.md below a top-level folder of root, at any depth, except under
    NOT_NOTE_DIRS. Markdown files at the top level are project docs, not notes."""
    found = []
    for dirpath, dirnames, files in os.walk(root):
        if dirpath == root:
            dirnames[:] = [d for d in dirnames if d not in NOT_NOTE_DIRS]
            continue
        found += [os.path.join(dirpath, f) for f in files if f.endswith(".md")]
    return sorted(found)


def id_problems(note_ids, rows):
    """note_ids lists (path, id) per note. Return (path, problem) pairs: a note
    whose id an earlier note already uses, and ('evidence.tsv', problem) for an
    evidence.tsv row whose id no note has."""
    out, seen = [], set()
    for path, nid in note_ids:
        if nid in seen:
            out.append((path, "duplicate id"))
        seen.add(nid)
    for r in rows:
        if r["id"] not in seen:
            out.append(("evidence.tsv", "row for unknown note id %s" % r["id"]))
    return out


def run():
    for req in ("inventory.tsv", "evidence.tsv"):
        if not os.path.exists(os.path.join(ROOT, req)):
            sys.exit("%s is missing" % req)
    inv_rows = load_tsv(os.path.join(ROOT, "inventory.tsv"), INVENTORY_COLS)
    inv = {r["original_filename"] for r in inv_rows}
    same_doc = same_document_pairs(inv_rows)
    rows = load_tsv(os.path.join(ROOT, "evidence.tsv"), EVIDENCE_COLS)
    bad = 0
    for path in all_tsvs():
        rel = os.path.relpath(path, ROOT)
        for q in quote_problems(open(path, newline="").read()):
            print("%s: %s" % (rel, q))
            bad += 1
    notes = note_files(ROOT)
    per_note, note_ids = {}, []
    for n in notes:
        rel = os.path.relpath(n, ROOT)
        text = open(n).read()
        per_note[rel] = check_note(text, inv, rows, same_doc, rel[:-3].replace(os.sep, "-"))
        fm, _ = parse(text)
        if fm and isinstance(fm.get("id"), str):
            note_ids.append((rel, fm["id"]))
    for rel, e in id_problems(note_ids, []):
        per_note[rel].append(e)
    for rel in sorted(per_note):
        for e in per_note[rel]:
            print("%s: %s" % (rel, e))
        bad += bool(per_note[rel])
    if inventory_problem(open(os.path.join(ROOT, "INVENTORY.md")).read() if os.path.exists(os.path.join(ROOT, "INVENTORY.md")) else None, inv_rows):
        print("INVENTORY.md is out of date; run python3 tools/make_inventory_md.py")
        bad += 1
    for f in revision_cycles(inv_rows):
        print("inventory.tsv: circular 'revision of' chain through %s" % f)
        bad += 1
    for rel, e in id_problems(note_ids, rows):
        if rel == "evidence.tsv":
            print("evidence.tsv: %s" % e)
            bad += 1
    print("%d notes checked, %d with problems" % (len(notes), bad))
    return 1 if bad else 0


def self_test():
    import shutil, tempfile
    inv = {"Doc.pdf", "A.pdf", "B.pdf"}
    sha = "0123456789abcdef0123456789abcdef01234567"
    u1 = "https://github.com/a/emu-one/blob/%s/f.c#L1-L2" % sha
    u2 = "https://github.com/b/emu-two/blob/%s/g.c#L5" % sha
    u3 = "https://github.com/nukeykt/Nuked-MD/blob/%s/h.c#L9" % sha
    u4 = "https://github.com/c/emu-three/blob/%s/k.c#L3" % sha
    sst = "https://github.com/SingleStepTests/m68000/blob/%s/v1/ADD.json.bin" % sha
    mame = "https://github.com/mamedev/mame/blob/%s/src/devices/cpu/m68000/m68000.cpp#L5" % sha
    ic = "https://github.com/o/r/issues/5#issuecomment-9"
    gpgx = "https://github.com/ekeeke/Genesis-Plus-GX/blob/%s/core/vdp_ctrl.c#L5" % sha

    def make(rows, ev="emulator", ag="manual-wrong"):
        typ = {"test-rom": "Test ROM", "test-rom-result": "Test ROM result", "community": "Community"}
        sec = "".join("- %s: [%s](%s). text.\n" % (typ.get(r.get("source_kind"), "Emulator"), r.get("label", r["project"]), r["target"]) for r in rows)
        text = ("---\nid: n1\ntitle: T\narea: cpu\nevidence: %s\nagreement: %s\n---\n\n# T\n\nFact. The manual says so on p.1.\n\n"
                "## Sources\n\n- *Doc*, p.1. Inventory: `Doc.pdf`.\n\n## Evidence\n\n%s" % (ev, ag, sec))
        return text, rows

    def row(u, proj, kind="emulator", typ="emulator"):
        return {"id": "n1", "evidence_type": typ, "source_kind": kind, "project": proj, "target": u, "note": "x"}

    def comm(u, proj="Ref"):
        return row(u, proj, "community", "community")

    two = [row(u1, "Emu One"), row(u2, "Emu Two")]
    three = lambda bad: [bad, row(u2, "Emu Two"), row(u4, "Emu Three")]
    tr_src = dict(row(u1, "Test ROM", "test-rom", "test-rom"), label="Test ROM, t1")
    tr_res = dict(row(ic, "Test ROM", "test-rom-result", "test-rom"), note="Run on a Model 2. Covers: t1.")
    readme = "https://github.com/a/emu-one/blob/%s/README.md#L7" % sha

    def tr(rws):
        return make(rws, ev="test-rom", ag="consistent")

    def agree(sources):
        t = ("---\nid: n1\ntitle: T\narea: cpu\nevidence: manuals-agree\nagreement: consistent\n---\n\n# T\n\nFact.\n\n"
             "## Sources\n\n%s\n" % "\n".join("- *D*, p.1. Inventory: `%s`." % f for f in sources))
        return t, []

    def irow(fn, dup):
        return {"original_filename": fn, "duplicate_of": dup}

    good, _ = make(two)
    community = lambda rws, ag="consistent": make(rws, ev="community", ag=ag)
    plutie = [comm("https://www.plutiedev.com/y"), comm("https://www.plutiedev.com/x")]
    branch = "https://github.com/x/y/blob/master/z.c"
    rev_pairs = same_document_pairs([irow("A.pdf", "none"), irow("B.pdf", "earlier revision of A.pdf")])
    sup_pairs = same_document_pairs([irow("Base.pdf", "none"), irow("A.pdf", "revision of Base.pdf"), irow("B.pdf", "revision of Base.pdf")])

    # Error substrings, one per rule.
    E_LINKS = "must match the evidence.tsv rows"
    E_COUNT = "needs two distinct emulators"
    E_DIE = "die-derived is only for"
    E_NUKED = "must be source_kind die-derived"
    E_PAIR = "cannot have source_kind"
    E_GHURL = "GitHub URL is not blob"
    E_ANCHOR = "needs a #L line anchor"
    E_NONGH = "non-GitHub URL allowed only"
    E_RESULT = "test-rom-result target must be"
    E_README = "README line must be in the repository"
    E_UNPINNED = "GitHub link is not pinned"
    E_COVERS_NONE = "needs a note ending in 'Covers"
    E_COVERS = "which is not the label of a 'Test ROM' bullet"
    E_TRNEED = "evidence test-rom needs at least one"
    E_COMM = "evidence community needs at least one"
    E_PAGE = "manual-wrong needs a page citation"
    E_MWLVL = "manual-wrong needs evidence emulator or higher"
    E_BADEV = "bad evidence value"
    E_BADAG = "bad agreement value"
    E_KEYS = "frontmatter keys must be exactly"
    E_NOTSTR = "is not a string"
    E_YAML = "not valid YAML"
    E_ID = "must equal the path"
    E_NOSEC = "needs an Evidence section"
    E_NOROW = "needs a row in evidence.tsv"
    E_SUPPORT = "no evidence.tsv row of a type supporting"
    E_NOLINK = "Evidence section has no linked bullet"
    E_BADTYPE = "bad evidence_type"
    E_BADKIND = "bad source_kind"
    E_BLANK = "has a blank project"
    E_SRCINV = "Sources bullet names no inventory.tsv file"
    E_SRCFILE = "Sources names a file not listed"
    E_SRCBUL = "Sources holds bullets only"
    E_AGREE = "manuals-agree needs Sources citing"
    E_FP = "first-person wording"
    E_DUPSEC = "appears more than once"
    E_CONSOLE = "names the console it ran on"
    E_DUPKEY = "appears more than once in the frontmatter"
    E_MERGE = "uses a YAML merge key"
    E_TWOLINKS = "holds more than one link"
    E_OUTSIDE = "Evidence link outside a bullet"
    E_LABEL = "is paired with an evidence.tsv row of source_kind"
    E_LABELNAME = "is not one of"
    E_PROJECT = "does not name its row's project"
    E_FORM = "Evidence bullet with a link must have the form"

    # (name, (text, rows), expected): expected None means the note must pass; otherwise a
    # tuple of error substrings: every one must be reported and every error must match one,
    # so a should-fail case fails for its own rule and no other.
    cases = [
        ("good note, two emulators", make(two), None),
        ("good note, one die-derived core", make([row(u3, "Nuked-MD", "die-derived")]), None),
        ("community grade with only an emulator row", community(two[:1]), (E_COMM,)),
        ("community grade with only test-rom rows", community([dict(r, evidence_type="test-rom", source_kind="test-rom", label=r["project"] + ", t1") for r in two]), (E_COMM,)),
        ("community grade with no rows and no Evidence section", (community([])[0].split("## Evidence")[0], []), (E_NOSEC, E_NOROW, E_COMM)),
        ("community grade with a community row", community(plutie), None),
        ("manual-wrong with no page citation", (good.replace(" The manual says so on p.1.", " The manual says so."), two), (E_PAGE,)),
        ("manual-wrong with a page citation (p.N)", (good, two), None),
        ("manual-wrong with a Table citation", (good.replace("on p.1.", "in Table D-14."), two), None),
        ("manual-wrong with a bulletin citation", (good.replace("on p.1.", "in Bulletin #13."), two), None),
        ("manual-wrong with a page N citation", (good.replace("on p.1.", "on page 4."), two), None),
        ("manual-wrong citing a page only in Sources", (good.replace(" The manual says so on p.1.", ""), two), (E_PAGE,)),
        ("manual-wrong citing the page in Notes", (good.replace(" The manual says so on p.1.", "") + "\n## Notes\n\nThe manual (p.7) differs.\n", two), None),
        ("single emulator, manual-wrong", make([row(u1, "Emu One")]), (E_COUNT,)),
        ("single emulator, consistent", make([row(u1, "Emu One")], ag="consistent"), (E_COUNT,)),
        ("same repository under two project labels", make([row(u1, "Emu One"), row(u1.replace("f.c#L1-L2", "g.c#L7"), "Emu One Mirror")]), (E_COUNT,)),
        ("same repository, different case and label", make([row(u1, "Emu One"), row(u1.replace("a/emu-one", "A/Emu-One").replace("f.c#L1-L2", "g.c#L7"), "Emu Uno")]), (E_COUNT,)),
        ("two repositories under one project label", make([row(u1, "Emu"), row(u2, "Emu")]), None),
        ("fork of one emulator under another owner counts once", make([row(u1, "Emu One"), row(u1.replace("a/emu-one", "fork/emu-one").replace("f.c#L1-L2", "g.c#L7"), "Emu One fork")]), (E_COUNT,)),
        ("SingleStepTests and MAME count as one emulator", make([row(sst, "SingleStepTests"), row(mame, "MAME")]), (E_COUNT,)),
        ("SingleStepTests and another emulator count as two", make([row(sst, "SingleStepTests"), row(u2, "Emu Two")]), None),
        ("die-derived label on a non-Nuked repository", make([row(u1, "Nuked-MD", "die-derived"), row(u2, "Emu Two")]), (E_DIE,)),
        ("two rows, same repository and project", make([row(u1, "Emu One"), row(u1.replace("f.c#L1-L2", "g.c#L7"), "Emu One")]), (E_COUNT,)),
        ("die-derived label on another project", make([row(u1, "Emu One", "die-derived"), row(u2, "Emu Two")]), (E_DIE,)),
        ("Nuked-MD labelled as plain emulator", make([row(u3, "Nuked-MD"), row(u1, "Emu One")]), (E_NUKED,)),
        ("status key present", (good.replace("agreement: manual-wrong", "agreement: manual-wrong\nstatus: verified"), two), (E_KEYS,)),
        ("duplicate evidence key in frontmatter", (good.replace("evidence: emulator", "evidence: manual\nevidence: emulator"), two), (E_DUPKEY,)),
        ("duplicate agreement key in frontmatter", (good.replace("agreement: manual-wrong", "agreement: open\nagreement: manual-wrong"), two), (E_DUPKEY,)),
        ("merge key hiding a second evidence value", (good.replace("evidence: emulator", "<<: {evidence: manual}\nevidence: emulator"), two), (E_MERGE, E_KEYS)),
        ("non-string frontmatter value", (good.replace("title: T", "title: 12"), two), (E_NOTSTR,)),
        ("bad evidence value", (good.replace("evidence: emulator", "evidence: banana"), two), (E_BADEV,)),
        ("bad agreement value", (good.replace("manual-wrong", "wrong"), two), (E_BADAG,)),
        ("manual-wrong at community", community(plutie, ag="manual-wrong"), (E_MWLVL,)),
        ("no evidence.tsv row", (good, []), (E_NOROW, E_LINKS, E_COUNT)),
        ("hardware grade with only emulator rows", make(two, ev="hardware"), (E_SUPPORT,)),
        ("no Evidence section", (good.split("## Evidence")[0], two), (E_NOSEC, E_LINKS)),
        ("Evidence section with no linked bullet", (agree(["A.pdf", "B.pdf"])[0] + "\n## Evidence\n\n- Nothing found yet.\n", []), (E_NOLINK,)),
        ("bad evidence_type", make(two + [dict(row(u4, "Emu Three"), evidence_type="emu")]), (E_BADTYPE,)),
        ("bad source_kind", make(two + [row(u4, "Emu Three", kind="emu")]), (E_BADKIND,)),
        ("blob URL with a branch name", make(three(row(u1.replace(sha, "master"), "Emu One"))), (E_GHURL,)),
        ("blob URL with a short hash", make(three(row(u1.replace(sha, "0123abc"), "Emu One"))), (E_GHURL,)),
        ("tree URL on master", make(three(row("https://github.com/a/emu-one/tree/master/core", "Emu One"))), (E_GHURL,)),
        ("bare repository link", make(three(row("https://github.com/a/emu-one", "Emu One"))), (E_GHURL,)),
        ("pinned blob without line anchor", make(three(row(u1.split("#")[0], "Emu One"))), (E_ANCHOR,)),
        ("non-GitHub URL as emulator evidence", make(three(row("https://example.org/x", "Emu One"))), (E_NONGH,)),
        ("issue-comment URL on an emulator row", make(three(row(ic, "Emu One"))), (E_GHURL,)),
        ("community row on an upper-case GITHUB.COM branch link", community([comm("https://GITHUB.COM/a/emu-one/blob/master/f.c")]), (E_GHURL,)),
        ("community row on a raw.githubusercontent branch link", community([comm("https://raw.githubusercontent.com/a/emu-one/master/f.c")]), (E_GHURL,)),
        ("community row on a gist link", community([comm("https://gist.github.com/a/0123abc")]), (E_GHURL,)),
        ("unpinned GitHub link in Notes", (good + "\n## Notes\n\nSee [y](%s).\n" % branch, two), (E_UNPINNED,)),
        ("bare unpinned GitHub link in the fact paragraph", (good.replace("Fact.", "Fact, see %s." % branch), two), (E_UNPINNED,)),
        ("unpinned GitHub autolink in an Evidence bullet", (good + "- Emulator: y <%s>.\n" % branch, two), (E_UNPINNED, E_LINKS, E_FORM)),
        ("second Evidence section with an unpinned link", (good + "\n## Evidence\n\n- Emulator: [y](%s).\n" % branch, two), (E_DUPSEC, E_UNPINNED)),
        ("protocol-relative unpinned GitHub link in Notes", (good + "\n## Notes\n\nSee [y](//github.com/x/y/tree/main/z).\n", two), (E_UNPINNED,)),
        ("bare protocol-relative GitHub link in the fact paragraph", (good.replace("Fact.", "Fact, see //GitHub.com/x/y/tree/main/z."), two), (E_UNPINNED,)),
        ("protocol-relative pinned GitHub link in Notes", (good + "\n## Notes\n\nSee [y](%s).\n" % u4.replace("https:", ""), two), None),
        ("unpinned GitHub link in frontmatter", (good.replace("title: T", "title: 'T https://github.com/x/y/tree/main/z'"), two), (E_UNPINNED,)),
        ("protocol-relative unpinned GitHub link in frontmatter", (good.replace("title: T", "title: 'T //github.com/x/y/tree/main/z'"), two), (E_UNPINNED,)),
        ("pinned emulator row on an upper-case host", make([row(u1.replace("https://github.com", "HTTPS://GITHUB.COM"), "Emu One"), row(u2, "Emu Two")]), None),
        ("renamed fork that starts with the emulator name counts once", make([row(gpgx, "Genesis Plus GX"), row(gpgx.replace("ekeeke/Genesis-Plus-GX", "libretro/Genesis-Plus-GX-Wide"), "GPGX Wide")]), (E_COUNT,)),
        ("renamed fork on the alias list counts once", make([row(gpgx, "Genesis Plus GX"), row(gpgx.replace("ekeeke/Genesis-Plus-GX", "someone/gpgx_debugger"), "GPGX debugger")]), (E_COUNT,)),
        ("repeated Notes section", (good + "\n## Notes\n\nOne.\n\n## Notes\n\nTwo.\n", two), (E_DUPSEC,)),
        ("pinned GitHub link, issue comment and other site in Notes", (good + "\n## Notes\n\nSee [a](%s), [b](%s) and https://www.plutiedev.com/z.\n" % (u4, ic), two), None),
        ("Emulator bullet paired with a community row", (community(plutie)[0].replace("- Community: [Ref](https://www.plutiedev.com/y)", "- Emulator: [Ref](https://www.plutiedev.com/y)"), plutie), (E_LABEL,)),
        ("Community bullet paired with an emulator row", (good.replace("- Emulator: [Emu One]", "- Community: [Emu One]"), two), (E_LABEL,)),
        ("Test ROM bullet paired with an emulator row", (good.replace("- Emulator: [Emu One]", "- Test ROM: [Emu One, f.c]"), two), (E_LABEL,)),
        ("Emulator bullet paired with a test-rom row", (tr([tr_src, dict(tr_src, label="Test ROM, t2", target=u2), tr_res])[0].replace("- Test ROM: [Test ROM, t2]", "- Emulator: [Test ROM, t2]"), [tr_src, dict(tr_src, label="Test ROM, t2", target=u2), tr_res]), (E_LABEL,)),
        ("unknown Evidence bullet label", (good.replace("- Emulator: [Emu One]", "- Emulatr: [Emu One]"), two), (E_LABELNAME,)),
        ("qualified Emulator label on an emulator row", (good.replace("- Emulator: [Emu One]", "- Emulator (dissenting): [Emu One]"), two), None),
        ("Evidence bullet with a link but no label", (good.replace("- Emulator: [Emu One]", "- [Emu One]"), two), (E_FORM,)),
        ("Emulator bullet naming another project", (good.replace("- Emulator: [Emu One]", "- Emulator: [Emu Two]"), two), (E_PROJECT,)),
        ("Emulator bullet naming its project in another case", (good.replace("- Emulator: [Emu One]", "- Emulator: [EMU ONE, f.c]"), two), None),
        ("project with a parenthesised part named by its main name", (make(two)[0].replace("[Emu One]", "[Emu One's vectors, f.c]"), [row(u1, "Emu One (vectors)"), two[1]]), None),
        ("Emulator bullet naming the project only inside a longer word", (good.replace("- Emulator: [Emu One]", "- Emulator: [Emu Onesie]"), two), (E_PROJECT,)),
        ("Test ROM bullet whose text does not start with its project", tr([tr_src, dict(tr_src, label="Other ROM, t2", target=u2), tr_res]), (E_PROJECT,)),
        ("Test ROM bullet naming its project, but not first", tr([tr_src, dict(tr_src, label="t2 of Test ROM", target=u2), tr_res]), (E_PROJECT,)),
        ("Test ROM result bullet naming its project after the link", (tr([tr_src, dict(tr_res, label="issue 5, run report")])[0].replace("](%s). text." % ic, "](%s). Test ROM run on a Model 2." % ic), [tr_src, dict(tr_res, label="issue 5, run report")]), None),
        ("two evidence links in one bullet", (good.replace("). text.\n- Emulator: [Emu Two](%s)" % u2, ") and [Emu Two](%s)" % u2), two), (E_TWOLINKS,)),
        ("second evidence link on a continuation line", (good.replace("). text.\n- Emulator: [Emu Two](%s)" % u2, "). text.\n  and [Emu Two](%s)" % u2), two), (E_TWOLINKS,)),
        ("evidence link in a paragraph, not a bullet", (good.replace("- Emulator: [Emu Two](%s). text." % u2, "See [Emu Two](%s)." % u2).replace(". text.\nSee", ". text.\n\nSee"), two), (E_OUTSIDE,)),
        ("URL in a code span inside an Evidence bullet", (good.replace(". text.\n", ". text, as `https://example.org/x` shows.\n", 1), two), None),
        ("URL in a fenced block after the Evidence bullets", (good + "\n```\nsee https://example.org/y\n```\n", two), None),
        ("four-space-indented backticks do not open a fence", (good + "\n    ```\n- Emulatr: [Emu Three](%s). text.\n" % u4, two), (E_LINKS,)),
        ("indented unclosed fence does not hide a following link", (good + "\n  ```\n- Emulatr: [Emu Three](%s). text.\n" % u4, two), (E_LINKS,)),
        ("URL in an unclosed fence at the left margin", (good + "\n```\nsee https://example.org/y\n", two), None),
        ("tilde fence closed by backticks does not hide a link", (good + "\n~~~\n```\nsee https://example.org/y\n~~~\n- Emulatr: [Emu Three](%s). text.\n" % u4, two), (E_LINKS,)),
        ("backtick opener with a backtick in its info string is not a fence", (good + "\n```a`b\n- Emulatr: [Emu Three](%s). text.\n```\n" % u4, two), (E_LINKS,)),
        ("link between two double-backtick spans holding single backticks", (good.replace(". text.\n", ". text ``foo`bar`` [extra](https://example.org/extra) ``baz`qux``.\n", 1), two), (E_TWOLINKS, E_LINKS)),
        ("escaped backtick does not open a code span", (good.replace(". text.\n", ". text \\`a [extra](https://example.org/extra) `.\n", 1), two), (E_TWOLINKS, E_LINKS)),
        ("URL in a double-backtick code span", (good.replace(". text.\n", ". text, as ``https://example.org/x`` shows.\n", 1), two), None),
        ("unsupported: a code span over two lines is not stripped", (good.replace(". text.\n", ". text `see\n  https://example.org/x` here.\n", 1), two), (E_TWOLINKS, E_LINKS)),
        ("code span cannot run into the next list item", (good.replace(". text.\n", ". text `a.\n- Emulatr: [Emu Three](%s) b`.\n" % u4, 1), two), (E_LINKS,)),
        ("code span cannot run past a rule line", (good + "\nfoo `a\n---\nsee [x](%s) b`\n" % u4, two), (E_OUTSIDE, E_LINKS)),
        ("unsupported: an indented fence is not stripped", (good + "\n ```\nsee https://example.org/y\n", two), (E_OUTSIDE, E_LINKS)),
        ("fence in a list item ends with the item", (good + "  ```\n- Emulatr: [Emu Three](%s). text.\n```\n" % u4, two), (E_LINKS,)),
        ("fence in a list item is not closed from the next item", (good + "  ```\n- Emulatr: [Emu Three](%s). text.\n  ```\n" % u4, two), (E_LINKS,)),
        ("unsupported: a fence inside a list item is not stripped", (good + "  ```\n  https://example.org/y\n  ```\n", two), (E_TWOLINKS, E_LINKS)),
        ("unsupported: a lazily continued code span is not stripped", (good + "- Emulator: [Emu Two](%s). see `a\nhttps://example.org/x b`.\n" % u2, [row(u1, "Emu One"), row(u2, "Emu Two"), row(u2, "Emu Two")]), (E_TWOLINKS, E_LINKS)),
        ("code span cannot join a heading in a list item to the next paragraph", (good + "\n- # head `a\nsee [x](%s) b`\n" % u4, two), (E_FORM, E_LINKS)),
        ("code span cannot join indented code in a list item to the next paragraph", (good + "\n-      code `a\nsee [x](%s) b`\n" % u4, two), (E_FORM, E_LINKS)),
        ("nested and sibling items: a fence ends with its own item", (good + "\n- a\n    - b\n- c\n  ```\n- d [x](%s)\n" % u4, two), (E_FORM, E_LINKS)),
        ("tab in a list marker gap: no fence is stripped", (good + "\n-\tc\n  ```\n  https://example.org/y\n", two), (E_OUTSIDE, E_LINKS)),
        ("tab after a list marker: a code span cannot run into that item", (good.replace(". text.\n", ". text `a.\n-\tEmulatr: [Emu Three](%s) b`.\n" % u4, 1), two), (E_TWOLINKS, E_LINKS)),
        ("code span cannot run into a deeply indented nested item", (good.replace(". text.\n", ". text `a\n    - [Extra](https://example.org/extra) b`\n", 1), two), (E_TWOLINKS, E_LINKS)),
        ("indented fence after a closed list does not make its closer an opener", (good + "\nparagraph\n\n  ```\ncode\n```\n- Community: [Extra](https://example.org/extra).\n", two), (E_LINKS,)),
        ("fence line inside an HTML block does not hide a later link", (good + "\n<div>\n```\n</div>\n\n- Community: [Extra](https://example.org/extra)\n```\n```\n", two), (E_LINKS,)),
        ("backtick in a link destination does not open a code span", (good.replace(". text.\n", ". text [local](foo`bar) [Extra](https://example.org/extra) ` end.\n", 1), two), (E_TWOLINKS, E_LINKS)),
        ("non-breaking space after a fence is not a closer", (good + "\n~~~\ncode\n~~~\u00a0\n~~~\n- Community: [Extra](https://example.org/extra).\n", two), (E_LINKS,)),
        ("link destination starting on the next line keeps a later link", (good.replace(". text.\n", ". text [local](\n  foo`bar) [Extra](https://example.org/extra) ` end.\n", 1), two), (E_TWOLINKS, E_LINKS)),
        ("escaped quote in a link title keeps a later link", (good.replace(". text.\n", ". text [local](foo \"a\\\") `b\") [Extra](https://example.org/extra) ` end.\n", 1), two), (E_TWOLINKS, E_LINKS)),
        ("code span holding link syntax is not stripped", (good.replace(". text.\n", ". text `see (https://example.org/x)`.\n", 1), two), (E_TWOLINKS, E_LINKS)),
        ("backticks in a destination on the next line are not stripped", (good + "- Emulator: [Emu Two](%s). see [x](\nhttps://example.org/a`https://example.org/b`c).\n" % u2, two), (E_TWOLINKS, E_LINKS)),
        ("qualified Test ROM label backing a Covers name", (lambda rws: (tr(rws)[0].replace("- Test ROM: [Test ROM, t1]", "- Test ROM (supporting): [Test ROM, t1]"), rws))([tr_src, tr_res]), None),
        ("Test ROM bullet naming its project in another case", (lambda rws: (tr(rws)[0], rws))([dict(tr_src, label="test rom, t1"), tr_res]), None),
        ("Test ROM bullet naming its project without the parenthesised part", (lambda rws: (tr(rws)[0], rws))([dict(tr_src, project="Test ROM (x)"), dict(tr_res, project="Test ROM (x)")]), None),
        ("Test ROM result bullet that never names its project", tr([tr_src, dict(tr_res, label="issue 5, run report")]), (E_PROJECT,)),
        ("Covers name on a Test ROM bullet backed by a non-test-rom row of the project", (tr([tr_src, tr_res])[0], [dict(tr_src, source_kind="test-rom-result", note="Run on a Model 2. Covers: t1."), tr_res]), (E_LABEL, E_COVERS, E_RESULT, E_TRNEED)),
        ("duplicate evidence bullet", (good + "- Emulator: [x](%s). text.\n" % u1, two), (E_LINKS,)),
        ("duplicate evidence.tsv row", (good, two + [two[0]]), (E_LINKS,)),
        ("bullet differs from its row", (good, [two[0], dict(two[1], target=u2.replace("#L5", "#L6"))]), (E_LINKS,)),
        ("bullets in a different order than rows", (good, [two[1], two[0]]), (E_LINKS,)),
        ("manuals-agree with two distinct documents", agree(["A.pdf", "B.pdf"]), None),
        ("manuals-agree citing one document twice", agree(["A.pdf", "A.pdf"]), (E_AGREE,)),
        ("manuals-agree with an exact duplicate pair", agree(["A.pdf", "B.pdf"]), (E_AGREE,), {frozenset(("A.pdf", "B.pdf"))}),
        ("manuals-agree with two editions of one manual", agree(["A.pdf", "B.pdf"]), (E_AGREE,), rev_pairs),
        ("manuals-agree citing one document", agree(["A.pdf"]), (E_AGREE,)),
        ("manuals-agree with two revisions of an uncited base document", agree(["A.pdf", "B.pdf"]), (E_AGREE,), sup_pairs),
        ("source not in inventory", (good.replace("Doc.pdf", "Other.pdf"), two), (E_SRCINV, E_SRCFILE)),
        ("Sources bullet also naming a file not in inventory", (good.replace("Inventory: `Doc.pdf`.", "Inventory: `Doc.pdf`; also `Missing.pdf`, p.9."), two), (E_SRCFILE,)),
        ("Sources prose line outside a bullet", (good.replace("## Sources\n\n", "## Sources\n\nThe other manual says so.\n\n"), two), (E_SRCBUL,)),
        ("Sources prose line naming a file not in inventory", (good.replace("## Sources\n\n", "## Sources\n\nThe *Other* manual (`Unlisted.pdf`) says so.\n\n"), two), (E_SRCBUL, E_SRCFILE)),
        ("Sources with an HTML comment line", (good.replace("Inventory: `Doc.pdf`.", "Inventory: `Doc.pdf`.\n<!-- a comment, `Not-a-file.pdf` -->"), two), None),
        ("no frontmatter", (good.split("---\n", 2)[2], two), ("no frontmatter",)),
        ("no Sources section", (good.replace("## Sources\n\n- *Doc*, p.1. Inventory: `Doc.pdf`.\n\n", ""), two), ("no Sources section",)),
        ("Sources section with no bullets", (good.replace("- *Doc*, p.1. Inventory: `Doc.pdf`.\n", ""), two), ("Sources has no bullets",)),
        ("unquoted title containing a colon", (good.replace("title: T", "title: Frame: SR, then PC"), two), (E_YAML,)),
        ("first person", (good.replace("Fact.", "I have not read it myself."), two), (E_FP,)),
        ("id differs from its path", (good, two), (E_ID,), (), "cpu-n2"),
        ("id equals its path", (good, two), None, (), "n1"),
        ("hardware row with emulator kind", make([dict(r, evidence_type="hardware") for r in two], ev="hardware"), (E_PAIR,)),
        ("test-rom row with emulator kind", make([dict(two[0], evidence_type="test-rom"), two[1]]), (E_PAIR,)),
        ("emulator row with community kind", make(three(dict(row(u1, "Emu One"), source_kind="community"))), (E_PAIR,)),
        ("community row with emulator kind", make([dict(two[0], evidence_type="community"), two[1]]), (E_PAIR,)),
        ("test-rom grade with a test-rom row and a result row (issue comment)", tr([tr_src, tr_res]), None),
        ("test-rom grade with a test-rom row and a result row (pinned README line)", tr([tr_src, dict(tr_res, target=readme)]), None),
        ("result row on a README line in another repository", tr([tr_src, dict(tr_res, target="https://github.com/o/r/blob/%s/README.md#L7" % sha)]), (E_README,)),
        ("result row on a README line in another repository, upper-case host", tr([tr_src, dict(tr_res, target="https://GITHUB.COM/o/r/blob/%s/README.md#L7" % sha)]), (E_README,)),
        ("result row on a README line in another repository, protocol-relative", tr([tr_src, dict(tr_res, target="//github.com/o/r/blob/%s/README.md#L7" % sha)]), (E_README,)),
        ("Evidence bullet with a protocol-relative link matches its https row", (good.replace("](%s)" % u1, "](%s)" % u1.replace("https:", "")), two), None),
        ("result row on an emulator source line", tr([tr_src, dict(tr_res, target=u2)]), (E_RESULT,)),
        ("blank project on a test-rom row and its result row", tr([dict(tr_src, project="", label=", t1"), dict(tr_res, project="")]), (E_BLANK,)),
        ("whitespace-only project on a test-rom row and its result row", tr([dict(tr_src, project="  ", label="  , t1"), dict(tr_res, project="  ")]), (E_BLANK,)),
        ("blank project on an emulator row", make([dict(two[0], project=""), two[1]]), (E_BLANK,)),
        ("blank project on a community row", community(two[:1] + [comm("https://www.plutiedev.com/x", "")]), (E_BLANK,)),
        ("test-rom result row naming a different project", tr([tr_src, dict(tr_res, project="Other ROM")]), (E_COVERS,)),
        ("test-rom note with two ROMs where the result matches the second ROM", tr([tr_src, dict(tr_res, project="Other ROM"), dict(tr_src, project="Other ROM", target=u2, label="Other ROM, t1")]), None),
        ("test-rom result row with no ROM row for its project", tr([dict(tr_src, project="First ROM", label="First ROM, t1"), dict(tr_res, project="Second ROM")]), (E_COVERS,)),
        ("result row without a Covers list", tr([tr_src, dict(tr_res, note="Run on a Model 2.")]), (E_COVERS_NONE,)),
        ("result row with an empty Covers list", tr([tr_src, dict(tr_res, note="Run on a Model 2. Covers:")]), (E_COVERS_NONE,)),
        ("result row with an empty note", tr([tr_src, dict(tr_res, note="")]), (E_COVERS_NONE, E_CONSOLE)),
        ("result row covering a test that has no bullet", tr([tr_src, dict(tr_res, note="Run on a Model 2. Covers: t9.")]), (E_COVERS,)),
        ("Covers name that only matches an Emulator bullet", tr([dict(tr_src, label="Test ROM, t2", target=u2), dict(row(u3, "Test ROM"), label="Test ROM, t1"), tr_res]), (E_COVERS,)),
        ("Covers name matching a bullet whose type is not Test ROM", (tr([tr_src, tr_res])[0].replace("- Test ROM: [Test ROM, t1]", "- Emulator: [Test ROM, t1]"), [tr_src, tr_res]), (E_COVERS, E_LABEL)),
        ("result row covering a test of another project", tr([tr_src, dict(tr_res, note="Run on a Model 2. Covers: t1; other.")]), (E_COVERS,)),
        ("result row covering two tests, both with bullets", tr([tr_src, dict(tr_src, label="Test ROM, t2", target=u2), dict(tr_res, note="Run on a Model 2. Covers: t1; t2.")]), None),
        ("test-rom grade with no result row", tr([tr_src]), (E_TRNEED,)),
        ("result row that names no console (an emulator run)", tr([tr_src, dict(tr_res, note="Run in an emulator. Covers: t1.")]), (E_CONSOLE,)),
        ("result row naming only the platform, not a console model", tr([tr_src, dict(tr_res, note="All Mega Drive tests passed. Covers: t1.")]), (E_CONSOLE,)),
        ("result row naming a Nomad", tr([tr_src, dict(tr_res, note="Run on a Nomad. Covers: t1.")]), None),
        ("a result row without a console next to one that names it", tr([tr_src, dict(tr_src, label="Test ROM, t2", target=u2), tr_res, dict(tr_res, target=ic.replace("-9", "-10"), note="The README says all tests pass on hardware. Covers: t2.")]), None),
        ("test-rom grade with only a result row", tr([tr_res]), (E_TRNEED, E_COVERS)),
        ("result row with a non-GitHub URL", tr([tr_src, dict(tr_res, target="https://example.org/report")]), (E_RESULT,)),
        ("result row with a plain issue URL (no comment)", tr([tr_src, dict(tr_res, target="https://github.com/o/r/issues/5")]), (E_RESULT,)),
        ("result row with a branch-based blob", tr([tr_src, dict(tr_res, target="https://github.com/a/emu-one/blob/master/README.md#L7")]), (E_RESULT,)),
        ("result row with a pinned blob but no line", tr([tr_src, dict(tr_res, target=readme.split("#")[0])]), (E_RESULT,)),
    ]
    inv_rows = [{"title": "Doc", "revision": "1", "date": "d", "pages": "2", "original_filename": "Doc.pdf",
                 "duplicate_of": "none", "source": "https://example.org/Doc.pdf", "area": "genesis", "sha256": "0"}]
    fresh = make_inventory_md.render(inv_rows)
    inv_cases = [
        ("INVENTORY.md equals a fresh generation", fresh, False),
        ("INVENTORY.md edited by hand", fresh.replace("| 1 |", "| 9 |"), True),
        ("INVENTORY.md missing", None, True),
    ]
    fails = 0
    cyc = [irow("X1.pdf", "revision of X2.pdf"), irow("X2.pdf", "revision of X1.pdf")]
    chain = [irow("X1.pdf", "revision of X2.pdf"), irow("X2.pdf", "none; revised by X1.pdf")]
    later = [irow("X1.pdf", "none"), irow("X2.pdf", "later revision of X1.pdf"), irow("X3.pdf", "earlier revision of X2.pdf and X1.pdf")]
    dup = [irow("A.pdf", "exact duplicate of B.pdf"), irow("B.pdf", "none"), irow("C.pdf", "same title and footer revision as A.pdf (other scan)"), irow("D.pdf", "related to A.pdf")]
    pre = [irow("A.pdf", "none"), irow("A.pdf-old", "none"), irow("B.pdf", "exact duplicate of A.pdf-old"),
           irow("C.pdf", "revision of A.pdf-old (note)"), irow("D.pdf", "revision of A.pdf.")]
    pre_pairs = same_document_pairs(pre)
    ok_tsv = "\t".join(EVIDENCE_COLS) + "\n" + "\t".join("x" * 1 for _ in EVIDENCE_COLS) + "\n"
    fp_pos = ["I believe this result.", "We found that it works.", "Our tests agree.", "That is my reading.", "Tell me why.", "I'm not sure."]
    fp_neg = ["Set the `I` flag first.", "The I flag is the interrupt mask.", "Mask bits I0-I2 select the level.", "The I/O port is mapped.", "Register I2 is unused.", "Channels 1 to 3 are part I of the chip.", "The US region differs.", "<!-- I wrote this -->Plain text.", "See [the details](We-found-our-notes.md) for more.", "See [x](i-believe-me.md) too."]
    tree = tempfile.mkdtemp(prefix="check_notes_selftest_")
    try:
        for rel in ("README.md", "templates/note.md", ".github/x.md", "tools/x.md", "test-roms/README.md", "test-roms/vdp-x/README.md", "test-roms/vdp-x/deep/run.md", "vdp/a.md", "vdp/foo-README.md", "vdp/README.md", "vdp/extra/deep/b.md"):
            os.makedirs(os.path.dirname(os.path.join(tree, rel)), exist_ok=True)
            open(os.path.join(tree, rel), "w").close()
        walked = sorted(os.path.relpath(n, tree) for n in note_files(tree))
    finally:
        shutil.rmtree(tree)
    inv_cases += [
        ("note discovery: every .md below a note folder at any depth, README.md included; nothing under test-roms/", walked != sorted(["vdp/a.md", "vdp/foo-README.md", "vdp/README.md", os.path.join("vdp", "extra", "deep", "b.md")]), False),
        ("prefix filename: A.pdf-old pairs only with its own duplicate and revision", pre_pairs != {frozenset(("B.pdf", "A.pdf-old")), frozenset(("C.pdf", "A.pdf-old")), frozenset(("D.pdf", "A.pdf"))}, False),
        ("prefix filename: revision of A.pdf-old makes no edge on A.pdf", bool(revision_cycles(pre + [irow("A.pdf", "revision of C.pdf")])), False),
        ("editions: revision, later and earlier revision pair as one document", same_document_pairs(later) != {frozenset(("X2.pdf", "X1.pdf")), frozenset(("X3.pdf", "X2.pdf")), frozenset(("X3.pdf", "X1.pdf"))}, False),
        ("editions: 'related to' does not pair", bool(same_document_pairs([irow("A.pdf", "related to B.pdf"), irow("B.pdf", "none")])), False),
        ("token boundary: trailing dot", ref_after("revision of ", "A.pdf", "revision of A.pdf.", ""), True),
        ("token boundary: colon", ref_after("exact duplicate of ", "A.pdf", "exact duplicate of A.pdf: same scan", ""), True),
        ("token boundary: comma", ref_after("exact duplicate of ", "A.pdf", "exact duplicate of A.pdf, other", ""), True),
        ("token boundary: closing parenthesis", ref_after("exact duplicate of ", "A.pdf", "(exact duplicate of A.pdf)", ""), True),
        ("token boundary: dot then parenthesis", ref_after("exact duplicate of ", "A.pdf", "(exact duplicate of A.pdf.)", ""), True),
        ("token boundary: continuation .bak rejected", ref_after("exact duplicate of ", "A.pdf", "exact duplicate of A.pdf.bak", ""), False),
        ("token boundary: continuation -old rejected", ref_after("exact duplicate of ", "A.pdf", "exact duplicate of A.pdf-old", ""), False),
        ("punctuated duplicate pair is recognised", same_document_pairs([irow("A.pdf", "none"), irow("B.pdf", "exact duplicate of A.pdf: same scan")]) != {frozenset(("A.pdf", "B.pdf"))}, False),
        ("whole-token match still finds a reference ending a sentence", ref_after("revision of ", "A.pdf", "revision of A.pdf.", ""), True),
        ("tsv quote: double quote inside an evidence note field", bool(tsv_problems(ok_tsv + "\t".join(["x"] * 5 + ['the "quoted" phrase']) + "\n", EVIDENCE_COLS)), True),
        ("tsv quote: double quote at the start of a field", bool(tsv_problems(ok_tsv + "\t".join(['"x'] + ["x"] * 5) + "\n", EVIDENCE_COLS)), True),
        ("tsv quote: double quote in an inventory row", bool(tsv_problems("\t".join(INVENTORY_COLS) + "\n" + "\t".join(['say "hi"'] + ["x"] * 9) + "\n", INVENTORY_COLS)), True),
        ("tsv quote: single quote is fine", bool(tsv_problems(ok_tsv + "\t".join(["x"] * 5 + ["the 'quoted' phrase"]) + "\n", EVIDENCE_COLS)), False),
        ("tsv quote: available.tsv with a double quote", bool(quote_problems('title\tx\nsay "hi"\ty\n')), True),
        ("tsv quote: a newly named extra TSV with a double quote is caught", bool(quote_failures({"inventory.tsv": "a\tb\n", "renamed-table.tsv": 'a\t"b"\n'})), True),
        ("tsv quote: extra TSV without a quote passes", bool(quote_failures({"renamed-table.tsv": "a\tb\n"})), False),
        ("tsv quote: every real *.tsv is discovered", bool({"inventory.tsv", "evidence.tsv"} - {os.path.basename(x) for x in all_tsvs()}), False),
        ("tsv quote: available.tsv without one", bool(quote_problems("title\tx\nplain\ty\n")), False),
        ("strip code: backticks in a destination on the next line are kept", strip_code("- E: [x](\nhttps://e.org/a`https://e.org/b`c).") != "- E: [x](\nhttps://e.org/a`https://e.org/b`c).", False),
        ("strip code: a plain URL in a one-line code span is stripped", "https://e.org/b" in strip_code("- E: [x](https://e.org/a) see `https://e.org/b`."), False),
        ("inventory tsv: good header and widths", bool(tsv_problems("\t".join(INVENTORY_COLS) + "\n" + "\t".join("x" for _ in INVENTORY_COLS) + "\n", INVENTORY_COLS)), False),
        ("inventory tsv: extra column in header", bool(tsv_problems("\t".join(INVENTORY_COLS + ["extra"]) + "\n", INVENTORY_COLS)), True),
        ("inventory tsv: missing column in header", bool(tsv_problems("\t".join(INVENTORY_COLS[:-1]) + "\n", INVENTORY_COLS)), True),
        ("inventory tsv: reordered header", bool(tsv_problems("\t".join(INVENTORY_COLS[1:] + INVENTORY_COLS[:1]) + "\n", INVENTORY_COLS)), True),
        ("inventory tsv: row with an extra field", bool(tsv_problems("\t".join(INVENTORY_COLS) + "\n" + "\t".join("x" for _ in INVENTORY_COLS) + "\textra\n", INVENTORY_COLS)), True),
        ("inventory tsv: row with a missing field", bool(tsv_problems("\t".join(INVENTORY_COLS) + "\n" + "\t".join("x" for _ in INVENTORY_COLS[:-1]) + "\n", INVENTORY_COLS)), True),
        ("tsv CRLF: good evidence file", bool(tsv_problems(ok_tsv.replace("\n", "\r\n"), EVIDENCE_COLS)), False),
        ("tsv CRLF: good inventory file", bool(tsv_problems(("\t".join(INVENTORY_COLS) + "\n" + "\t".join("x" for _ in INVENTORY_COLS) + "\n").replace("\n", "\r\n"), INVENTORY_COLS)), False),
        ("tsv CRLF: extra column in evidence header", bool(tsv_problems(ok_tsv.replace("note", "note\textra", 1).replace("\n", "\r\n"), EVIDENCE_COLS)), True),
        ("tsv CRLF: extra column in inventory header", bool(tsv_problems(("\t".join(INVENTORY_COLS + ["extra"]) + "\n").replace("\n", "\r\n"), INVENTORY_COLS)), True),
        ("tsv CRLF: row with an extra field", bool(tsv_problems((ok_tsv + ok_tsv.split("\n")[1] + "\textra\n").replace("\n", "\r\n"), EVIDENCE_COLS)), True),
        ("tsv: good header and widths", bool(tsv_problems(ok_tsv, EVIDENCE_COLS)), False),
        ("tsv: extra column in header", bool(tsv_problems(ok_tsv.replace("note", "note\textra", 1), EVIDENCE_COLS)), True),
        ("tsv: missing column in header", bool(tsv_problems(ok_tsv.replace("\tnote", "", 1), EVIDENCE_COLS)), True),
        ("tsv: row with an extra field", bool(tsv_problems(ok_tsv + ok_tsv.split("\n")[1] + "\textra\n", EVIDENCE_COLS)), True),
        ("tsv: row with a missing field", bool(tsv_problems(ok_tsv + "a\tb\n", EVIDENCE_COLS)), True),
    ] + [("first person caught: %s" % t, first_person(t) is None, False) for t in fp_pos] \
      + [("no false positive: %s" % t, first_person(t) is not None, False) for t in fp_neg]
    inv_cases += [
        ("ids: a second note with the same id is reported", id_problems([("a.md", "x"), ("b.md", "x")], []) != [("b.md", "duplicate id")], False),
        ("ids: distinct ids pass", bool(id_problems([("a.md", "x"), ("b.md", "y")], [{"id": "x"}, {"id": "y"}])), False),
        ("ids: an evidence.tsv row for an unknown id is reported", id_problems([("a.md", "x")], [{"id": "x"}, {"id": "z"}]) != [("evidence.tsv", "row for unknown note id z")], False),
        ("host: an upper-case GitHub host is GitHub", not is_github("https://GITHUB.COM/a/b/blob/%s/f.c#L1" % sha), False),
        ("host: an upper-case raw host is GitHub", not is_github("https://Raw.GitHubUserContent.com/a/b/main/f.c"), False),
        ("host: another site is not GitHub", is_github("https://www.plutiedev.com/x"), False),
        ("circular revision-of pair", bool(revision_cycles(cyc)), True),
        ("one-way revision-of chain", bool(revision_cycles(chain)), False),
        ("later and earlier revision wording", bool(revision_cycles(later)), False),
        ("duplicate pairs found in both directions", same_document_pairs(dup) != {frozenset(("A.pdf", "B.pdf")), frozenset(("A.pdf", "C.pdf"))}, False),
    ]
    tpath = os.path.join(ROOT, "templates", "note.md")
    if os.path.exists(tpath):
        fill = {"ID": "n1", "TITLE": "T", "AREA": "cpu", "EVIDENCE": "emulator", "AGREEMENT": "consistent", "FACT": "Fact.",
                "DOCUMENT_TITLE": "Doc", "PAGE": "1", "DOCUMENT_FILE": "Doc.pdf", "LABEL": "Emu One",
                "PINNED_URL": u1, "WHAT_THE_SOURCE_SHOWS": "Text.", "NOTES": "Caveat."}
        raw = open(tpath).read()
        filled = re.sub(r"\{\{(\w+)\}\}", lambda m: fill[m.group(1)], raw)
        one = "- Emulator: [Emu One](%s). Text.\n" % u1
        filled = filled.replace(one, one + "- Emulator: [Emu Two](%s). Text.\n" % u2)
        tmpl_ok = not check_note(filled, inv, two)
        fails += not tmpl_ok
        print("%s: filled templates/note.md passes the checker (%s)" % ("ok  " if tmpl_ok else "FAIL", "accepted" if tmpl_ok else "rejected"))
        unfilled = bool(check_note(raw, inv, two))
        fails += not unfilled
        print("%s: unfilled templates/note.md is rejected (%s)" % ("ok  " if unfilled else "FAIL", "rejected" if unfilled else "accepted"))
        n_template = 2
    else:
        n_template = 0
    for name, cur, should_fail in inv_cases:
        failed = cur if isinstance(cur, bool) else inventory_problem(cur, inv_rows)
        ok = failed == should_fail
        fails += not ok
        print("%s: %s (%s)" % ("ok  " if ok else "FAIL", name, "rejected" if failed else "accepted"))
    for name, (text, rws), expect, *extra in cases:
        errs = check_note(text, inv, rws, *extra)
        if expect is None:
            ok = not errs
        else:
            ok = bool(errs) and all(any(s in e for s in expect) for e in errs) and all(any(s in e for e in errs) for s in expect)
        fails += not ok
        print("%s: %s (%s)" % ("ok  " if ok else "FAIL", name, "rejected" if errs else "accepted"))
        if not ok:
            print("      expected %s, got %s" % (list(expect) if expect else "no error", errs))
    print("%d cases, %d failed" % (len(cases) + len(inv_cases) + n_template, fails))
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(self_test() if "--self-test" in sys.argv else run())

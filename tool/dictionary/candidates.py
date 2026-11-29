#!/usr/bin/env python3
"""Step 3: rank the candidates for the dictionary.

    python3 tool/dictionary/candidates.py

Writes to build/dictionary-work/:

- candidates.tsv — lexicon lemmas that have a Wiktionary entry and a
  subtitle frequency, most frequent first. All parts of speech of a lemma
  share its rank; `count` tells how often the lemma occurs as this part of
  speech.
- phrases.tsv — phrases of the English Wikivoyage Serbian phrasebook (the
  Latin text exactly as the source gives it) and phrase entries of the
  English Wiktionary.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from shared import (  # noqa: E402
    LEXICON,
    SOURCES,
    WORK,
    has_cyrillic,
    log,
    read_jsonl,
    require,
    to_latin,
    write_tsv,
)

CANDIDATES = WORK / "candidates.tsv"
PHRASES = WORK / "phrases.tsv"
PHRASEBOOK = SOURCES / "wikivoyage" / "Serbian_phrasebook.wikitext"
IJEKAVIAN_FORMS = WORK / "ijekavian-forms.txt"

CANDIDATE_COLUMNS = [
    "rank", "key", "lemma", "pos", "grammar", "count", "en", "ru",
    "ru_translations", "forms", "stress", "pair", "labels", "region",
]  # fmt: skip
_REGIONS = ["Serbia", "Croatia", "Bosnia", "Montenegro"]
PHRASE_COLUMNS = ["section", "serbian", "english", "source", "check", "unknown_words"]


def main() -> None:
    require(LEXICON, "extract.py")
    require(PHRASEBOOK, "fetch.py")
    records = list(read_jsonl(LEXICON))
    rows = [candidate_row(record) for record in records if is_candidate(record)]
    write_tsv(CANDIDATES, CANDIDATE_COLUMNS, rows)
    log(f"{CANDIDATES.relative_to(WORK.parents[1])}: {len(rows)} candidates")

    known = {form for record in records for form in record["inflections"]}
    ijekavian = _read_words(IJEKAVIAN_FORMS)
    phrases = list(phrasebook_rows(PHRASEBOOK.read_text(encoding="utf-8"), known, ijekavian))
    phrases += [wiktionary_phrase_row(record, known) for record in records if record["phrase"]]
    write_tsv(PHRASES, PHRASE_COLUMNS, phrases)
    log(f"{PHRASES.relative_to(WORK.parents[1])}: {len(phrases)} phrases")


def is_candidate(record: dict) -> bool:
    return bool(record["freq"]) and not record["phrase"] and bool(record["sources"].get("entry"))


def candidate_row(record: dict) -> list:
    return [
        record["freq"],
        record["key"],
        record["lemma"],
        record["pos"],
        record["gender"] or record["aspect"] or "",
        record["count"],
        (record["en"] or [""])[0],
        "; ".join(record["ru"][:3]),
        ", ".join(record["ruTranslations"][:5]),
        _forms_note(record),
        record["accented"] or "",
        ", ".join(record["pairs"]),
        ", ".join(record["labels"]),
        _region_note(record["labels"]),
    ]


def _region_note(labels: list[str]) -> str:
    """Words Wiktionary marks for other countries but not for Serbia."""
    regions = [region for region in _REGIONS if region in labels]
    if not regions or "Serbia" in regions:
        return ""
    return "not Serbian standard? (" + ", ".join(regions) + ")"


def _forms_note(record: dict) -> str:
    source = record["sources"].get("forms")
    if not source:
        return ""
    check = record["formsCheck"]
    if source == "srLex 1.3":
        return "srLex"
    if check is None:
        return "wiktionary"
    missing = check["notInSrLex"]
    return "wiktionary, srLex agrees" if not missing else (
        "wiktionary, not in srLex: " + " ".join(missing)
    )


def wiktionary_phrase_row(record: dict, known: set[str]) -> list:
    return [
        "Wiktionary",
        record["lemma"],
        (record["en"] or [""])[0],
        record["sources"].get("entry", ""),
        ", ".join(record["labels"]),
        " ".join(_unknown_words(record["lemma"], known)),
    ]


# --- Wikivoyage phrasebook --------------------------------------------------------

_DEFINITION = re.compile(r"^;\s*(?P<english>.+?)\s*:\s*(?P<serbian>.+)$")
_HEADING = re.compile(r"^(=+)\s*(.+?)\s*\1\s*$")
# Pronunciation hints: `(''ZDRAH-voh'')`, `''(DOH-bar DAHN)''`.
_PRONUNCIATION = re.compile(r"''\([^)]*\)''|\([^()]*''[^()]*\)")
# Notes for the reader: `(m = if spoken by a man, ...)`.
_NOTE = re.compile(r"\([^()]*=[^()]*\)")
_GENDER_MARK = re.compile(r"\((?:m|f|n)\)")
_TEMPLATE = re.compile(r"\{\{[^{}]*\}\}")
_LINK = re.compile(r"\[\[(?:[^|\]]*\|)?([^\]]*)\]\]")


def phrasebook_rows(wikitext: str, known: set[str], ijekavian: set[str]):
    """Phrases of the "Phrase list" part of the phrasebook.

    A phrase line is `; English : Cyrillic Latin (''pronunciation'')`, or a
    heading with the English text followed by `:Cyrillic Latin`. The Latin
    text is kept exactly as written; `check` says whether it matches the
    Cyrillic text letter by letter.
    """
    section = subsection = previous = ""
    pending_english = None
    in_list = False
    for line in wikitext.splitlines():
        heading = _HEADING.match(line.strip())
        if heading:
            level, title = len(heading.group(1)), _clean(heading.group(2))
            in_list = in_list or title == "Phrase list"
            if level <= 3:
                section, subsection, pending_english = title, "", None
            else:
                # A subsection, or the English text of the phrase below it.
                previous, subsection, pending_english = subsection, title, title
            continue
        if not in_list:
            continue
        english, serbian = _phrase_parts(line, pending_english)
        if english is None:
            continue
        if english == pending_english:
            subsection = previous
        pending_english = None
        where = f"{section} / {subsection}" if subsection else section
        row = _phrase_row(where, english, serbian, known, ijekavian)
        if row:
            yield row


def _phrase_parts(line: str, pending_english: str | None):
    match = _DEFINITION.match(line.strip())
    if match and has_cyrillic(match.group("serbian")):
        return _clean(match.group("english")), match.group("serbian")
    if pending_english and line.startswith(":") and has_cyrillic(line):
        return pending_english, line[1:]
    return None, None


def _phrase_row(section, english, serbian, known, ijekavian) -> list | None:
    cyrillic, latin, check = split_scripts(_clean(_PRONUNCIATION.sub(" ", serbian)))
    if not latin:
        return None
    words = _words(latin)
    if set(words) & ijekavian:
        check = (check + "; " if check else "") + "Ijekavian form"
    source = "Wikivoyage: Serbian phrasebook"
    return [section, latin, english, source, check, " ".join(_unknown_words(latin, known))]


def split_scripts(text: str) -> tuple[str, str, str]:
    """Splits `Cyrillic Latin` into its two halves.

    Returns (cyrillic, latin, check): check is empty when the Latin half is
    the transliteration of the Cyrillic half (punctuation aside),
    `scripts differ` otherwise; then the Latin words are returned as found.
    """
    tokens = text.split()
    for cut in range(1, len(tokens)):
        left, right = " ".join(tokens[:cut]), " ".join(tokens[cut:])
        if has_cyrillic(left) and not has_cyrillic(right) and _letters(to_latin(left)) == _letters(right):
            return left, right.strip(" ,;"), ""
    latin = " ".join(token for token in tokens if not has_cyrillic(token)).strip(" ,;")
    cyrillic = " ".join(token for token in tokens if has_cyrillic(token))
    return cyrillic, latin, "scripts differ"


def _letters(text: str) -> str:
    return " ".join(re.findall(r"[^\W\d_]+", text.lower()))


def _words(text: str) -> list[str]:
    return re.findall(r"[^\W\d_]+", text.lower())


def _unknown_words(text: str, known: set[str]) -> list[str]:
    return [word for word in _words(_GENDER_MARK.sub(" ", text)) if word not in known]


def _clean(text: str) -> str:
    text = _TEMPLATE.sub(" ", text).replace("{{", " ").replace("}}", " ")
    text = _NOTE.sub(" ", text)
    text = _LINK.sub(r"\1", text)
    text = text.replace("<nowiki/>", "").replace("'''", "").replace("''", "")
    text = re.sub(r"<[^>]+>", " ", text)
    return re.sub(r"\s+", " ", text).strip()


def _read_words(path: Path) -> set[str]:
    if not path.exists():
        return set()
    return {line.strip() for line in path.read_text(encoding="utf-8").splitlines() if line.strip()}


if __name__ == "__main__":
    main()

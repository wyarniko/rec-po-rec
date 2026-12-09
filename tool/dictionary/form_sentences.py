#!/usr/bin/env python3
"""Step 4c: find sentences for the form drills (ADR 0004).

    python3 tool/dictionary/form_sentences.py            # candidates and a draft
    python3 tool/dictionary/form_sentences.py --report   # coverage only

For every word of dictionary/curated/words.tsv with form tables, and every
form of those tables except the dictionary form, finds Tatoeba sentences in
which the form stands once as a whole word. A sentence is kept when the
CLASSLA tags of tag_sentences.py agree: the word there has the lemma of the
dictionary word and grammar that fits a cell of its table holding the form.
The cells that fit are the cells of the sentence (`kuće` in `kod kuće` is
the genitive singular, not the nominative plural).

A sentence needs a Russian translation: a direct one from Tatoeba, or the one
of a curated example with the same Serbian text (examples*.tsv, which also
holds translations Claude made from English). Sentences with an English
translation only are listed as candidates for a later translation pass.

Up to three sentences per form; a sentence serves one form of a word only.
Writes build/dictionary-work/form-sentences.jsonl (every candidate with the
reason it was kept or dropped), build/dictionary-work/form-sentences.tsv (the
draft in the format of dictionary/curated/form-sentences.tsv, for review)
and build/dictionary-work/form-coverage.json.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter, defaultdict
from dataclasses import dataclass
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from examples import IJEKAVIAN_FORMS, _read_words, attach_translations, read_serbian  # noqa: E402
from shared import (  # noqa: E402
    CURATED,
    LEXICON,
    WORK,
    log,
    read_jsonl,
    read_tsv,
    require,
    write_jsonl,
    write_text,
    write_tsv,
)
from tag_sentences import TAGS  # noqa: E402

CANDIDATES = WORK / "form-sentences.jsonl"
DRAFT = WORK / "form-sentences.tsv"
COVERAGE = WORK / "form-coverage.json"
MAX_PER_FORM = 3
HEADER = ["id", "form", "cells", "serbian", "russian", "serbian_source", "russian_source", "note"]
DRAFT_HEADER = HEADER + ["english", "english_source"]
_WORD = re.compile(r"[^\W\d_]+")

# --- Cells and grammar -------------------------------------------------------------

# Grammar every cell of a table has, by table title.
TABLE_FEATURES = {
    "Настоящее время": {"Mood": "Ind", "Tense": "Pres", "VerbForm": "Fin"},
    "Прошедшее время": {"Tense": "Past", "VerbForm": "Part"},
    "Повелительное наклонение": {"Mood": "Imp"},
    "Падежи": {},
    "Единственное число": {"Number": "Sing"},
    "Множественное число": {"Number": "Plur"},
    "Именительный падеж, ед. ч.": {"Case": "Nom", "Number": "Sing"},
}

# Grammar of a row or column label (Universal Dependencies features, as CLASSLA gives them).
LABEL_FEATURES = {
    "1-е лицо": ("Person", "1"),
    "2-е лицо": ("Person", "2"),
    "3-е лицо": ("Person", "3"),
    "ед. ч.": ("Number", "Sing"),
    "мн. ч.": ("Number", "Plur"),
    "м. р.": ("Gender", "Masc"),
    "ж. р.": ("Gender", "Fem"),
    "ср. р.": ("Gender", "Neut"),
    "мужской род": ("Gender", "Masc"),
    "женский род": ("Gender", "Fem"),
    "средний род": ("Gender", "Neut"),
    "именительный": ("Case", "Nom"),
    "родительный": ("Case", "Gen"),
    "дательный": ("Case", "Dat"),
    "винительный": ("Case", "Acc"),
    "звательный": ("Case", "Voc"),
    "творительный": ("Case", "Ins"),
    "местный": ("Case", "Loc"),
    "положительная степень": ("Degree", "Pos"),
    "сравнительная степень": ("Degree", "Cmp"),
}


@dataclass(frozen=True)
class Cell:
    table: str
    row: str
    column: str

    def label(self) -> str:
        """`Настоящее время: 1-е лицо, ед. ч.` — the form of the TSV `cells` column."""
        return f"{self.table}: {self.row}, {self.column}"

    def features(self) -> dict[str, str]:
        features = dict(TABLE_FEATURES[self.table])
        for label in (self.row, self.column):
            key, value = LABEL_FEATURES[label]
            features[key] = value
        return features


def form_cells(tables: list[dict], headword: str) -> dict[str, list[Cell]]:
    """Forms of the [tables] of a word (lower case) and the cells that hold
    each; the dictionary form [headword] and forms of several words are left
    out."""
    headword = headword.lower()
    cells: dict[str, list[Cell]] = defaultdict(list)
    for table in tables or []:
        for row in table["rows"]:
            for column, value in zip(table["columns"], row["values"]):
                for form in value.split(","):
                    form = form.strip().lower()
                    if form and form != headword and " " not in form:
                        cells[form].append(Cell(table["title"], row["label"], column))
    return dict(cells)


def parse_features(feats: str) -> dict[str, set[str]]:
    """`Case=Gen|Gender=Masc,Neut` → {Case: {Gen}, Gender: {Masc, Neut}}."""
    parsed: dict[str, set[str]] = {}
    for item in feats.split("|") if feats else []:
        key, _, values = item.partition("=")
        parsed[key] = set(values.split(","))
    return parsed


def fits(cell: Cell, features: dict[str, set[str]]) -> bool:
    """Whether the grammar the tagger gives a word is that of [cell]: every
    feature of the cell the tagger names has the cell's value, and it names
    at least one. A feature the tagger leaves out does not count against the
    cell: `se` has no number, `ih` no gender."""
    named = {key: value for key, value in cell.features().items() if key in features}
    return bool(named) and all(value in features[key] for key, value in named.items())


# Words that share one table with other words of the dictionary drill only
# their own part of it: `on` the masculine singular, `oni` the plural, `ja`
# the singular (the plural is under `mi`). Values:
# (table title or None for any, column or None for any).
CELL_SLICES = {
    "on": ("Единственное число", "м. р."),
    "ona": ("Единственное число", "ж. р."),
    "ono": ("Единственное число", "ср. р."),
    "oni": ("Множественное число", None),
    "ja-pronoun": (None, "ед. ч."),
    "ti-pronoun": (None, "ед. ч."),
    "vi": (None, "мн. ч."),
}

# Words that share one table drill only these forms: the clitic `si` under
# `se`, the full forms under `sebe`.
FORM_SLICES = {
    "se-pronoun": {"si"},
    "sebe": {"sebi", "sobom"},
}


def drilled_cells(word_id: str, tables: list[dict], headword: str) -> dict[str, list[Cell]]:
    """The forms of a word that get form sentences, with their cells."""
    table, column = CELL_SLICES.get(word_id, (None, None))
    allowed = FORM_SLICES.get(word_id)
    drilled = {}
    for form, cells in form_cells(tables, headword).items():
        own = [c for c in cells if table in (None, c.table) and column in (None, c.column)]
        if own and (allowed is None or form in allowed):
            drilled[form] = own
    return drilled


# Parts of speech the tagger may give a form of a word, by the word's part of speech.
TAGGED_POS = {
    "noun": {"NOUN", "PROPN"},
    "verb": {"VERB", "AUX"},
    "adjective": {"ADJ"},
    "pronoun": {"PRON", "DET"},
    "numeral": {"NUM", "ADJ", "DET"},
}

# Lemmas the tagger gives a form of another headword: a plural pronoun under
# its singular, Croatian lemmas of Serbian pronouns.
LEMMA_GROUPS = [
    {"ja", "mi"},
    {"ti", "vi"},
    {"on", "ona", "ono", "oni"},
    {"se", "sebe"},
    {"ko", "tko"},
    {"šta", "što"},
]


def same_lemma(tagged: str, lemma: str) -> bool:
    """Whether the tagger's lemma names the dictionary word: the same text, a
    lemma of the same group, or the Ijekavian or `-iti` spelling srLex uses
    for an Ekavian verb (`voliti` for `voleti`)."""
    tagged, lemma = tagged.lower(), lemma.lower()
    if tagged == lemma or any({tagged, lemma} <= group for group in LEMMA_GROUPS):
        return True
    return _ekavian(tagged) == _ekavian(lemma)


def _ekavian(lemma: str) -> str:
    lemma = lemma.replace("ije", "e").replace("je", "e")
    return lemma[:-3] + "eti" if lemma.endswith("iti") else lemma


# --- Sentences ---------------------------------------------------------------------


@dataclass
class Candidate:
    word_id: str
    form: str
    text: str
    sentence_id: int
    author: str
    russian: str
    russian_source: str
    english: bool
    """Only an English translation: needs a translation pass."""
    english_text: str
    english_source: str
    words: int
    cells: list[Cell]
    reason: str
    """`ok`, or why the sentence was dropped."""


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--report", action="store_true", help="print coverage, write nothing")
    args = parser.parse_args()
    require(LEXICON, "extract.py")
    require(TAGS, "tag_sentences.py")

    lexicon = {record["key"]: record for record in read_jsonl(LEXICON)}
    words = [row for row in read_tsv(CURATED / "words.tsv") if row.get("lexicon") in lexicon]
    sentences = read_serbian(_read_words(IJEKAVIAN_FORMS))
    attach_translations(sentences)
    tags = {record["text"]: record["tokens"] for record in read_jsonl(TAGS)}
    curated = curated_translations(CURATED)
    index = _index(sentences.values())

    candidates: list[Candidate] = []
    chosen: list[Candidate] = []
    forms_total: dict[str, dict] = {}
    for row in words:
        record = lexicon[row["lexicon"]]
        found = word_candidates(row["id"], record, index, tags, curated)
        candidates += found
        chosen += choose(found)
        forms = drilled_cells(row["id"], record["forms"], record["lemma"])
        forms_total[row["id"]] = {"pos": record["pos"], "forms": list(forms)}

    coverage = report(forms_total, candidates, chosen)
    if args.report:
        return
    write_jsonl(CANDIDATES, (_candidate_json(c) for c in candidates))
    write_tsv(DRAFT, DRAFT_HEADER, (tsv_row(c) for c in chosen))
    write_text(COVERAGE, json.dumps(coverage, ensure_ascii=False, indent=2) + "\n")
    log(f"{DRAFT.relative_to(WORK.parents[1])}: {len(chosen)} sentences")


def curated_translations(curated: Path) -> dict[str, tuple[str, str]]:
    """Russian translations of the curated examples by their Serbian text:
    (russian, russian_source)."""
    found: dict[str, tuple[str, str]] = {}
    for path in sorted(curated.glob("examples*.tsv")):
        for row in read_tsv(path):
            if row.get("serbian_source", "").startswith("Tatoeba #") and row.get("russian"):
                found.setdefault(" ".join(row["serbian"].split()), (row["russian"], row["russian_source"]))
    return found


def _index(sentences) -> dict[str, list]:
    index: dict[str, list] = defaultdict(list)
    for sentence in sentences:
        if sentence.ru or sentence.en:
            for word in set(sentence.words):
                index[word].append(sentence)
    return index


def word_candidates(word_id: str, record: dict, index, tags, curated) -> list[Candidate]:
    found = []
    for form, cells in drilled_cells(word_id, record["forms"], record["lemma"]).items():
        for sentence in index.get(form, []):
            if sentence.words.count(form) != 1:
                continue
            fitting, reason = tagged_cells(form, cells, record, tags.get(sentence.text))
            russian, russian_source = translation(sentence, curated)
            found.append(Candidate(
                word_id, form, sentence.text, sentence.id, sentence.author,
                russian, russian_source, not russian, *_english(sentence),
                len(sentence.words), fitting, reason,
            ))  # fmt: skip
    return found


def tagged_cells(form: str, cells: list[Cell], record: dict, tokens) -> tuple[list[Cell], str]:
    """The cells of [form] the tags of the sentence confirm, and `ok` or the
    reason none is confirmed."""
    if tokens is None:
        return [], "not tagged"
    matches = [token for token in tokens if token[0].lower() == form]
    if len(matches) != 1:
        return [], "form not found by the tagger"
    _, tag_lemma, upos, _, feats = matches[0]
    if not same_lemma(tag_lemma, record["lemma"]):
        return [], f"tagger lemma {tag_lemma}"
    if upos not in TAGGED_POS.get(record["pos"], ()):
        return [], f"tagger part of speech {upos}"
    features = parse_features(feats)
    fitting = [cell for cell in cells if fits(cell, features)]
    if not fitting:
        return [], f"tagger grammar {feats or '-'}"
    return fitting, "ok"


def _english(sentence) -> tuple[str, str]:
    if not sentence.en:
        return "", ""
    first = sentence.en[0]
    return first["text"], f"Tatoeba #{first['id']} ({first['author']})"


def translation(sentence, curated) -> tuple[str, str]:
    if sentence.text in curated:
        return curated[sentence.text]
    if sentence.ru:
        first = sentence.ru[0]
        return first["text"], f"Tatoeba #{first['id']} ({first['author']})"
    return "", ""


def choose(found: list[Candidate]) -> list[Candidate]:
    """Up to MAX_PER_FORM confirmed sentences with a Russian translation per
    form; a form without one gets one sentence with an English translation,
    to be translated. A sentence serves one form of the word, and sentences
    of a form differ in more than one word (Tatoeba often has `pitao` and
    `pitala` versions). Forms with fewer sentences choose first."""
    usable: dict[str, list[Candidate]] = defaultdict(list)
    for candidate in found:
        if candidate.reason == "ok":
            usable[candidate.form].append(candidate)
    taken: set[str] = set()
    chosen: list[Candidate] = []
    for form in sorted(usable, key=lambda f: (len(usable[f]), f)):
        translated = [c for c in usable[form] if not c.english]
        pool, limit = (translated, MAX_PER_FORM) if translated else (usable[form], 1)
        picked: list[Candidate] = []
        for candidate in sorted(pool, key=_preference):
            if len(picked) == limit:
                break
            if candidate.text not in taken and not any(_near(candidate, p) for p in picked):
                picked.append(candidate)
                taken.add(candidate.text)
        chosen += picked
    return sorted(chosen, key=lambda c: (c.word_id, c.form, _preference(c)))


def _near(one: Candidate, other: Candidate) -> bool:
    """Whether two sentences differ in at most one word."""
    a, b = _WORD.findall(one.text.lower()), _WORD.findall(other.text.lower())
    return len(a) == len(b) and sum(x != y for x, y in zip(a, b)) <= 1


def _preference(candidate: Candidate):
    """Direct Russian translation first, then shorter sentences."""
    return (not candidate.russian_source.startswith("Tatoeba"), candidate.words, candidate.sentence_id)


def tsv_row(candidate: Candidate) -> list[str]:
    """A draft row; a sentence to translate has an empty `russian` and its
    English translation in the last column."""
    english = [candidate.english_text, candidate.english_source] if candidate.english else ["", ""]
    return [
        candidate.word_id,
        candidate.form,
        "; ".join(cell.label() for cell in candidate.cells),
        candidate.text,
        candidate.russian,
        f"Tatoeba #{candidate.sentence_id} ({candidate.author})",
        candidate.russian_source,
        "",
        *english,
    ]


def _candidate_json(candidate: Candidate) -> dict:
    return {
        "id": candidate.word_id,
        "form": candidate.form,
        "serbian": candidate.text,
        "tatoeba": candidate.sentence_id,
        "author": candidate.author,
        "russian": candidate.russian,
        "russianSource": candidate.russian_source,
        "englishOnly": candidate.english,
        "cells": [cell.label() for cell in candidate.cells],
        "reason": candidate.reason,
    }


# --- Report ------------------------------------------------------------------------


def report(forms_total: dict[str, dict], candidates: list[Candidate], chosen: list[Candidate]) -> dict:
    """Forms per part of speech: all, with a sentence translated into Russian,
    with a sentence to translate from English, with no confirmed sentence."""
    chosen_forms = {(c.word_id, c.form) for c in chosen if not c.english}
    english_forms = {(c.word_id, c.form) for c in chosen if c.english}
    by_pos: dict[str, Counter] = defaultdict(Counter)
    for word_id, item in forms_total.items():
        for form in item["forms"]:
            counts = by_pos[item["pos"] or "phrase"]
            counts["forms"] += 1
            if (word_id, form) in chosen_forms:
                counts["withSentence"] += 1
            elif (word_id, form) in english_forms:
                counts["toTranslate"] += 1
            else:
                counts["none"] += 1
    total = Counter()
    for counts in by_pos.values():
        total.update(counts)
    reasons = Counter(c.reason.split(" ")[0] if c.reason != "ok" else "ok" for c in candidates)
    coverage = {
        "forms": dict(total),
        "byPartOfSpeech": {pos: dict(counts) for pos, counts in sorted(by_pos.items())},
        "sentences": len(chosen),
        "sentencesToTranslate": sum(1 for c in chosen if c.english),
        "candidates": dict(reasons),
    }
    log(json.dumps(coverage, ensure_ascii=False, indent=2))
    return coverage


if __name__ == "__main__":
    main()

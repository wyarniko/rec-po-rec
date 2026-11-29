#!/usr/bin/env python3
"""Step 2: extract the lexicon from the downloaded sources.

    python3 tool/dictionary/extract.py

Reads build/dictionary-sources/ (see fetch.py) and writes to
build/dictionary-work/:

- lexicon.jsonl — one record per Ekavian lemma and part of speech: grammar,
  stress, form tables, English glosses, Russian meanings, frequency rank;
- wiktionary-examples.jsonl — example sentences of the Wiktionary entries,
  for examples.py;
- ijekavian-forms.txt — word forms that only Ijekavian (or other
  non-Ekavian) entries have, for filtering example sentences;
- coverage.json — the numbers for the coverage report in README.md.

Nothing Serbian is generated: every lemma, form and accent comes from a
source; the script only normalises script and accent marks, selects and
cross-checks.
"""

from __future__ import annotations

import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from forms import (  # noqa: E402
    NON_EKAVIAN,
    Cell,
    build_tables,
    first_person,
    is_yat_variant,
    srlex_cells,
    table_forms,
    wiktionary_cells,
)
from shared import (  # noqa: E402
    LEXICON,
    SOURCES,
    WIKTIONARY_EXAMPLES,
    WORK,
    has_cyrillic,
    is_serbian_latin,
    latin_plain,
    log,
    nfc,
    open_text,
    read_jsonl,
    require,
    stress_index,
    write_jsonl,
    write_text,
)

EN_WIKTIONARY = SOURCES / "kaikki" / "en-wiktionary-sh.jsonl"
RU_WIKTIONARY = SOURCES / "kaikki" / "ru-wiktionary-sr.jsonl"
RU_TRANSLATIONS = SOURCES / "kaikki" / "ru-wiktionary-ru-with-sr.jsonl"
SRLEX = SOURCES / "srlex" / "srLex_v1.3.gz"
FREQUENCY = SOURCES / "frequency" / "sr_50k.txt"
IJEKAVIAN_FORMS = WORK / "ijekavian-forms.txt"
COVERAGE = WORK / "coverage.json"

# kaikki.org part of speech -> PartOfSpeech in lib/domain/model/grammar.dart;
# `phrase` has no part of speech in the app.
EN_POS = {
    "noun": "noun", "verb": "verb", "adj": "adjective", "adv": "adverb",
    "pron": "pronoun", "det": "pronoun", "num": "numeral",
    "prep": "preposition", "postp": "preposition", "conj": "conjunction",
    "particle": "particle", "intj": "interjection", "phrase": "phrase",
}  # fmt: skip
RU_POS = {**EN_POS, "interj": "interjection"}
SRLEX_POS = {
    "N": "noun", "V": "verb", "A": "adjective", "P": "pronoun", "M": "numeral",
    "R": "adverb", "S": "preposition", "C": "conjunction", "Q": "particle",
    "I": "interjection",
}  # fmt: skip

# Usage labels worth showing on the candidate list when every sense has them.
LABELS = {
    "Croatia", "Bosnia", "Montenegro", "Serbia", "regional", "dialectal",
    "archaic", "obsolete", "dated", "historical", "rare", "colloquial",
    "slang", "vulgar", "derogatory", "offensive", "literary", "poetic",
    "informal", "formal", "Internet", "Ekavian",
}  # fmt: skip
_NOT_EKAVIAN_HEAD = re.compile(r"\((Ijekavian|Ikavian|Kajkavian|Chakavian)\)")
_RU_JUNK = {"сербская фамилия", "сербское имя", "мужское имя", "женское имя"}
_MAX_GLOSSES = 5


def main() -> None:
    for path, step in [(EN_WIKTIONARY, "fetch.py"), (RU_WIKTIONARY, "fetch.py"),
                       (RU_TRANSLATIONS, "fetch.py"), (SRLEX, "fetch.py"),
                       (FREQUENCY, "fetch.py")]:  # fmt: skip
        require(path, step)
    WORK.mkdir(parents=True, exist_ok=True)

    frequency = read_frequency()
    english = EnglishWiktionary()
    english.read()
    russian = RussianWiktionary()
    russian.read()
    reverse = read_russian_translations()
    lemmas = {record["lemma"] for record in english.records} | set(russian.titles)
    srlex = SrLex(lemmas, set(frequency))
    srlex.read()

    records = english.records
    seen: set[tuple[str, str]] = set()
    for record in records:
        # An srLex paradigm belongs to the first of several homonyms.
        if (record["lemma"], record["pos"]) not in seen:
            attach_forms(record, srlex)
        seen.add((record["lemma"], record["pos"]))
    records += russian_only_records(records, russian, srlex, english)
    attach_russian(records, russian, reverse)
    link_pairs(records)
    borrow_partner_glosses(records)
    rank(records, frequency, srlex, english.form_links)
    assign_keys(records)
    records.sort(key=lambda record: (record["freq"] or 10**9, -record["count"]))

    write_jsonl(LEXICON, (public(record) for record in records))
    write_jsonl(WIKTIONARY_EXAMPLES, english.examples + russian.examples)
    ekavian = {form for record in records for form in record["inflections"]}
    ijekavian = (english.non_ekavian_forms | srlex.yat_variants) - ekavian
    write_text(IJEKAVIAN_FORMS, "\n".join(sorted(ijekavian)) + "\n")
    write_coverage(records, english, russian)


# --- Frequency -----------------------------------------------------------------


def read_frequency() -> Counter:
    """Subtitle counts per lower-case Latin word form."""
    counts: Counter = Counter()
    for line in open_text(FREQUENCY):
        word, _, count = line.strip().rpartition(" ")
        form = latin_plain(word).lower()
        if count.isdigit() and is_serbian_latin(form):
            counts[form] += int(count)
    log(f"frequency: {len(counts)} forms")
    return counts


# --- English Wiktionary ----------------------------------------------------------


_ASPECT_FORM = re.compile(r"^(?:im)?perfective (?:form )?of ")


def is_aspect_sense(sense: dict) -> bool:
    """`imperfective form of dati`: Wiktionary defines an aspect partner
    through the other verb, but it is a verb of its own, not an inflected
    form."""
    tags = set(sense.get("tags", []))
    glosses = sense.get("glosses") or [""]
    return bool(tags & {"imperfective", "perfective"}) and bool(_ASPECT_FORM.match(glosses[0]))


def _is_form_sense(sense: dict) -> bool:
    if is_aspect_sense(sense):
        return False
    tags = set(sense.get("tags", []))
    return bool(
        sense.get("form_of") or sense.get("alt_of") or tags & {"form-of", "alt-of"}
    )


def aspect_partners(senses: list[dict]) -> list[str]:
    """Verbs an aspect sense points at (`imperfective form of dȁti` → dati)."""
    partners: list[str] = []
    for sense in senses:
        if not is_aspect_sense(sense):
            continue
        for target in sense.get("form_of", []):
            plain = latin_plain(target.get("word", ""))
            if is_serbian_latin(plain) and plain not in partners:
                partners.append(plain)
    return partners


def _content_senses(entry: dict) -> list[dict]:
    return [
        sense
        for sense in entry.get("senses", [])
        if sense.get("glosses")
        and not _is_form_sense(sense)
        and not set(sense.get("tags", [])) & {"no-gloss", "empty-gloss"}
    ]


def is_ekavian(entry: dict, senses: list[dict]) -> bool:
    """Whether an entry is standard Ekavian or neutral (has no yat reflex).

    Not Ekavian: the head says Ijekavian/Ikavian/..., the entry lists a
    standard Ekavian alternative (so it is the other variant), or every sense
    carries a dialect tag.

    A head marked "(Ekavian)" that names the Ijekavian alternative is the
    Ekavian variant even when it also lists another Ekavian spelling
    (`deda` lists `ded`). Dialectal Ekavian alternatives and spellings
    outside the Serbian alphabet (`śever`) do not make an entry the other
    variant.
    """
    heads = " ".join(head.get("expansion", "") for head in entry.get("head_templates", []))
    if _NOT_EKAVIAN_HEAD.search(heads):
        return False
    alternatives = [
        (form.get("form", ""), set(form.get("tags", [])))
        for form in entry.get("forms", [])
        if "source" not in form and "alternative" in form.get("tags", [])
    ]
    names_ijekavian = any("Ijekavian" in tags for _, tags in alternatives)
    if not ("(Ekavian)" in heads and names_ijekavian):
        for form, tags in alternatives:
            if "Ekavian" in tags and _is_standard_alternative(form, tags):
                return False
    tags = [set(sense.get("tags", [])) for sense in senses]
    return not all(t & NON_EKAVIAN and "Ekavian" not in t for t in tags)


def _is_standard_alternative(form: str, tags: set[str]) -> bool:
    return "dialectal" not in tags and is_serbian_latin(latin_plain(form), extra=" -'")


class EnglishWiktionary:
    """Serbo-Croatian entries of the English Wiktionary (kaikki.org)."""

    def __init__(self) -> None:
        self.records: list[dict] = []
        self.examples: list[dict] = []
        self.form_links: dict[str, set[str]] = defaultdict(set)
        """Inflected form -> lemmas, from "inflection of" entries."""
        self.non_ekavian: set[str] = set()
        self.non_ekavian_forms: set[str] = set()
        self.ekavian_alternatives: set[str] = set()
        """Standard Ekavian spellings the entries name as alternatives
        (`dvesto` names `dvesta`)."""
        self.entries = 0

    def read(self) -> None:
        for entry in read_jsonl(EN_WIKTIONARY):
            self.entries += 1
            self._entry(entry)
        log(f"en.wiktionary: {self.entries} entries, {len(self.records)} Ekavian lemmas")

    def _entry(self, entry: dict) -> None:
        word = nfc(entry.get("word", "")).strip()
        if not word or has_cyrillic(word):
            return
        senses = _content_senses(entry)
        if not senses:
            self._link_forms(entry, word)
            return
        pos = EN_POS.get(entry.get("pos"))
        if not pos or not is_serbian_latin(word, extra=" -'"):
            return
        self.ekavian_alternatives.update(ekavian_alternatives(entry))
        if not is_ekavian(entry, senses):
            self.non_ekavian.add(word.lower())
            forms = {word.lower()} | {cell.form.lower() for cell in wiktionary_cells(entry)}
            # Only forms with a yat reflex differ from the Ekavian ones.
            self.non_ekavian_forms.update(f for f in forms if "je" in f and " " not in f)
            return
        record = english_record(entry, word, pos, senses)
        self.records.append(record)
        self.examples += english_examples(entry, word, pos, senses)

    def _link_forms(self, entry: dict, word: str) -> None:
        for sense in entry.get("senses", []):
            for target in sense.get("form_of", []):
                lemma = latin_plain(target.get("word", ""))
                if lemma:
                    self.form_links[word.lower()].add(lemma)


def ekavian_alternatives(entry: dict) -> list[str]:
    return [
        latin_plain(form["form"])
        for form in entry.get("forms", [])
        if "source" not in form
        and {"alternative", "Ekavian"} <= set(form.get("tags", []))
        and _is_standard_alternative(form["form"], set(form["tags"]))
    ]


def english_record(entry: dict, word: str, pos: str, senses: list[dict]) -> dict:
    canonical = [f for f in entry.get("forms", []) if "canonical" in f.get("tags", [])]
    tags = {tag for form in canonical for tag in form.get("tags", [])}
    cells = wiktionary_cells(entry)
    if pos == "adjective":
        cells += _head_comparative(entry, cells)
    tables = build_tables(pos, cells)
    record = new_record(word, pos)
    record.update(
        gender=_first(tags, ["masculine", "feminine", "neuter"]) if pos == "noun" else None,
        aspect=_aspect(tags) if pos == "verb" else None,
        pairs=_pairs(entry, tags, senses) if pos == "verb" else [],
        aspectOf=aspect_partners(senses) if pos == "verb" else [],
        firstPerson=first_person(cells) if pos == "verb" else None,
        tables=tables,
        inflections=_inflections(word, cells),
        en=_english_glosses(senses),
        labels=_labels(senses),
        homonym=_homonym_number(entry),
    )
    record["stress"], record["accented"] = _stress(entry, canonical, word)
    record["sources"]["entry"] = f"en.wiktionary: {word}"
    if tables:
        record["sources"]["forms"] = "en.wiktionary"
    if record["stress"] is not None:
        record["sources"]["stress"] = "en.wiktionary"
    return record


def new_record(lemma: str, pos: str) -> dict:
    return {
        "lemma": lemma, "pos": pos, "gender": None, "aspect": None, "pairs": [],
        "firstPerson": None, "stress": None, "accented": None, "tables": [],
        "inflections": [lemma.lower()], "en": [], "ru": [], "ruTranslations": [],
        "labels": [], "homonym": 1, "formsCheck": None, "count": 0, "lemmaCount": 0,
        "freq": None, "aspectOf": [],
        "sources": {},
    }  # fmt: skip


def _first(tags: set[str], options: list[str]) -> str | None:
    return next((option for option in options if option in tags), None)


def _aspect(tags: set[str]) -> str | None:
    if {"imperfective", "perfective"} <= tags:
        return "both"
    return _first(tags, ["imperfective", "perfective"])


def _pairs(entry: dict, tags: set[str], senses: list[dict]) -> list[str]:
    """Lemmas of the other aspect named by the entry, including the verb an
    aspect sense is defined through."""
    other = "perfective" if "imperfective" in tags else "imperfective"
    if {"imperfective", "perfective"} <= tags:
        return []
    short = "pf" if other == "perfective" else "impf"
    found: list[str] = list(aspect_partners(senses))
    for head in entry.get("head_templates", []):
        for key, value in head.get("args", {}).items():
            if re.fullmatch(rf"{short}\d*", key):
                found.append(value)
    for form in entry.get("forms", []):
        if "source" not in form and set(form.get("tags", [])) == {other}:
            found.append(form["form"])
    for related in entry.get("related", []):
        if other in related.get("tags", []):
            found.append(related["word"])
    pairs: list[str] = []
    for value in found:
        plain = latin_plain(value)
        if is_serbian_latin(plain) and plain not in pairs:
            pairs.append(plain)
    return pairs


def _head_comparative(entry: dict, cells: list[Cell]) -> list[Cell]:
    if any("comparative" in cell.tags for cell in cells):
        return []
    for form in entry.get("forms", []):
        if "source" not in form and form.get("tags") == ["comparative"]:
            plain = latin_plain(form["form"])
            if is_serbian_latin(plain):
                tags = frozenset({"nominative", "singular", "comparative", "masculine"})
                return [Cell(tags, plain)]
    return []


def _inflections(lemma: str, cells: list[Cell]) -> list[str]:
    forms = {lemma.lower()}
    forms.update(cell.form.lower() for cell in cells if " " not in cell.form)
    return sorted(forms)


def _english_glosses(senses: list[dict]) -> list[str]:
    glosses: list[str] = []
    for sense in senses:
        gloss = re.sub(r"\s+", " ", sense["glosses"][-1]).strip()
        partners = aspect_partners([sense])
        if partners:
            # `imperfective form of dȁti` → `imperfective form of dati`
            gloss = _ASPECT_FORM.match(sense["glosses"][0]).group(0) + ", ".join(partners)
        if gloss and gloss not in glosses:
            glosses.append(gloss)
    return glosses[:_MAX_GLOSSES]


def _labels(senses: list[dict]) -> list[str]:
    shared = set.intersection(*(set(sense.get("tags", [])) for sense in senses))
    return sorted(shared & LABELS)


def _homonym_number(entry: dict) -> int:
    return int(entry.get("etymology_number") or 1)


def _stress(entry: dict, canonical: list[dict], word: str) -> tuple[int | None, str | None]:
    """Stress index from the first accented headword that has one tone mark."""
    heads = [form["form"] for form in canonical]
    heads += [head.get("args", {}).get("1", "") for head in entry.get("head_templates", [])]
    for accented in heads:
        index = stress_index(accented, word)
        if index is not None:
            return index, nfc(accented)
    return None, None


def english_examples(entry: dict, word: str, pos: str, senses: list[dict]) -> list[dict]:
    examples = []
    for sense in senses:
        for example in sense.get("examples", []):
            text = example.get("text", "").strip()
            translation = (example.get("english") or example.get("translation") or "").strip()
            if text and translation:
                examples.append({
                    "lemma": word, "pos": pos, "serbian": latin_example(text),
                    "translation": translation, "lang": "en",
                    "source": f"en.wiktionary: {word}",
                })  # fmt: skip
    return examples


def latin_example(text: str) -> str:
    """An example sentence in Latin script; accent marks are dropped."""
    return " ".join(latin_plain(token) for token in text.split())


# --- Russian Wiktionary ----------------------------------------------------------


class RussianWiktionary:
    """Serbian entries of the Russian Wiktionary (kaikki.org)."""

    def __init__(self) -> None:
        self.titles: dict[str, list[dict]] = defaultdict(list)
        """Latin lemma -> [{pos, glosses, title}]."""
        self.examples: list[dict] = []

    def read(self) -> None:
        for entry in read_jsonl(RU_WIKTIONARY):
            self._entry(entry)
        log(f"ru.wiktionary: {len(self.titles)} Serbian lemmas with meanings")

    def _entry(self, entry: dict) -> None:
        title = nfc(entry.get("word", "")).strip()
        lemma = latin_plain(title)
        pos = RU_POS.get(entry.get("pos"))
        if not is_serbian_latin(lemma, extra=" -") or not pos:
            return
        glosses = _russian_glosses(entry)
        if not glosses:
            return
        self.titles[lemma].append({"pos": pos, "glosses": glosses, "title": title})
        for sense in entry.get("senses", []):
            for example in sense.get("examples", []):
                if example.get("text") and example.get("translation"):
                    self.examples.append({
                        "lemma": lemma, "pos": pos,
                        "serbian": latin_example(example["text"]),
                        "translation": example["translation"].strip(), "lang": "ru",
                        "source": f"ru.wiktionary: {title}",
                    })  # fmt: skip


def _russian_glosses(entry: dict) -> list[str]:
    glosses: list[str] = []
    for sense in entry.get("senses", []):
        for gloss in sense.get("glosses", [])[-1:]:
            gloss = re.sub(r"\s+", " ", gloss).strip(" ;.")
            if gloss and gloss not in _RU_JUNK and not gloss.startswith("?") and gloss not in glosses:
                glosses.append(gloss)
    return glosses[:_MAX_GLOSSES]


def read_russian_translations() -> dict[str, list[dict]]:
    """Latin Serbian word -> Russian headwords whose translation table lists it."""
    reverse: dict[str, list[dict]] = defaultdict(list)
    for entry in read_jsonl(RU_TRANSLATIONS):
        items = list(entry.get("translations", []))
        for sense in entry.get("senses", []):
            items += sense.get("translations", [])
        for item in items:
            if item.get("lang_code") != "sr":
                continue
            word = latin_plain(nfc(item.get("word", "")))
            if is_serbian_latin(word, extra=" -"):
                reverse[word].append({
                    "ru": entry["word"], "pos": RU_POS.get(entry.get("pos")),
                    "sense": item.get("sense", ""),
                })  # fmt: skip
    log(f"ru.wiktionary translation tables: {len(reverse)} Serbian words")
    return reverse


# --- srLex -------------------------------------------------------------------


class SrLex:
    """The srLex 1.3 inflectional lexicon, read for the lemmas and frequency
    forms the pipeline needs."""

    def __init__(self, lemmas: set[str], forms: set[str]) -> None:
        self._lemmas = lemmas
        self._forms = forms
        self.paradigms: dict[tuple[str, str], list[tuple[str, str]]] = defaultdict(list)
        """(lemma, pos) -> [(form, features)]."""
        self.by_form: dict[str, Counter] = defaultdict(Counter)
        """Lower-case form -> Counter of (lemma, pos) by corpus frequency."""
        self.known: set[str] = set()
        """Every srLex lemma."""
        self.yat_variants: set[str] = set()

    def read(self) -> None:
        for line in open_text(SRLEX):
            parts = line.rstrip("\n").split("\t")
            if len(parts) < 7 or parts[2][:1] not in SRLEX_POS or parts[2][:2] == "Np":
                continue
            form, lemma, msd, features, _, _, frequency = parts[:7]
            pos = SRLEX_POS[msd[0]]
            self.known.add(lemma)
            if form.lower() in self._forms:
                self.by_form[form.lower()][(lemma, pos)] += int(frequency) + 1
            if lemma in self._lemmas:
                self.paradigms[(lemma, pos)].append((form, features))
        self._collect_yat_variants()
        log(f"srLex: {len(self.known)} lemmas, {len(self.paradigms)} paradigms read")

    def _collect_yat_variants(self) -> None:
        for rows in self.paradigms.values():
            forms = [form for form, _ in rows]
            self.yat_variants.update(f.lower() for f in forms if is_yat_variant(f, forms))

    def cells(self, lemma: str, pos: str) -> list[Cell]:
        return srlex_cells(self.paradigms.get((lemma, pos), []))


def attach_forms(record: dict, srlex: SrLex) -> None:
    """Cross-checks Wiktionary tables with srLex, or takes the tables from
    srLex when Wiktionary has none."""
    cells = srlex.cells(record["lemma"], record["pos"])
    if not cells:
        return
    known = {cell.form.lower() for cell in cells}
    record["inflections"] = sorted(set(record["inflections"]) | known)
    if record["tables"]:
        shown = table_forms(record["tables"])
        record["formsCheck"] = {
            "checked": len(shown),
            "notInSrLex": [form for form in shown if form.lower() not in known][:10],
        }
        return
    record["tables"] = build_tables(record["pos"], cells)
    if record["tables"]:
        record["sources"]["forms"] = "srLex 1.3"
    if record["pos"] == "verb" and not record["firstPerson"]:
        record["firstPerson"] = first_person(cells)


def russian_only_records(records: list[dict], russian: RussianWiktionary,
                         srlex: SrLex, english: EnglishWiktionary) -> list[dict]:  # fmt: skip
    """Lemmas with a Russian but no English Wiktionary entry. Only lemmas
    that srLex (an Ekavian lexicon) also knows, or that an English entry
    names as the Ekavian spelling (`dvesta` of `dvesto`), are taken."""
    have = {record["lemma"].lower() for record in records}
    ekavian = srlex.known | english.ekavian_alternatives
    added = []
    for lemma, entries in russian.titles.items():
        if lemma.lower() in have or lemma.lower() in english.non_ekavian or lemma not in ekavian:
            continue
        record = new_record(lemma, entries[0]["pos"])
        record["sources"]["entry"] = f"ru.wiktionary: {entries[0]['title']}"
        attach_forms(record, srlex)
        added.append(record)
    log(f"ru.wiktionary only: {len(added)} lemmas added")
    return added


def attach_russian(records: list[dict], russian: RussianWiktionary,
                   reverse: dict[str, list[dict]]) -> None:  # fmt: skip
    by_lemma: dict[str, list[dict]] = defaultdict(list)
    for record in records:
        by_lemma[record["lemma"]].append(record)
    for lemma, entries in russian.titles.items():
        for entry in entries:
            for record in _matching(by_lemma.get(lemma, []), entry["pos"]):
                _extend(record["ru"], entry["glosses"])
                record["sources"].setdefault("ru", f"ru.wiktionary: {entry['title']}")
    for word, items in reverse.items():
        for item in items:
            for record in _matching(by_lemma.get(word, []), item["pos"]):
                _extend(record["ruTranslations"], [item["ru"]])
                record["sources"].setdefault(
                    "ruTranslations", "ru.wiktionary translation tables"
                )


def _matching(records: list[dict], pos: str | None) -> list[dict]:
    """Records of the same part of speech; the only record when the
    part of speech differs."""
    same = [record for record in records if record["pos"] == pos]
    if same:
        return same[:1]
    return records if len(records) == 1 else []


def _extend(target: list[str], items: list[str], limit: int = 8) -> None:
    for item in items:
        if item not in target and len(target) < limit:
            target.append(item)


def link_pairs(records: list[dict]) -> None:
    """Keeps aspect partners that are lexicon verbs and links them both ways."""
    verbs = {record["lemma"]: record for record in records if record["pos"] == "verb"}
    for record in verbs.values():
        record["pairs"] = [pair for pair in record["pairs"] if pair in verbs]
    for record in verbs.values():
        for pair in record["pairs"]:
            other = verbs[pair]
            aspects = {record["aspect"], other["aspect"]}
            if record["lemma"] not in other["pairs"] and aspects == {"imperfective", "perfective"}:
                other["pairs"].append(record["lemma"])
                other["sources"]["pair"] = f"en.wiktionary: {record['lemma']} (reverse link)"
        if record["pairs"]:
            record["sources"].setdefault("pair", "en.wiktionary")


def borrow_partner_glosses(records: list[dict]) -> None:
    """A verb Wiktionary defines only as `imperfective form of dati` gets
    the glosses of that partner after its own, so that its meaning is
    readable on the candidate list."""
    verbs = {record["lemma"]: record for record in records if record["pos"] == "verb"}
    for record in verbs.values():
        for lemma in record["aspectOf"]:
            partner = verbs.get(lemma)
            if partner is None:
                continue
            own = [gloss for gloss in partner["en"] if not _ASPECT_FORM.match(gloss)]
            _extend(record["en"], own, limit=_MAX_GLOSSES)
            record["sources"].setdefault("en", f"en.wiktionary: {lemma} (aspect partner)")


# --- Ranking and keys ----------------------------------------------------------


def rank(records: list[dict], frequency: Counter, srlex: SrLex,
         form_links: dict[str, set[str]]) -> None:  # fmt: skip
    """Sums subtitle counts of word forms and ranks the lemmas.

    A form shared by several lemmas is split by the srLex corpus frequency of
    each (form, lemma, part of speech); a form srLex does not know goes to the
    lexicon lemmas that have it in their tables, in equal shares. When srLex
    names the lemma differently from Wiktionary (`voliti` for `voleti`, `cel`
    for `ceo`), its share goes to the lexicon lemmas of the same part of
    speech that have the form.

    - `count`: occurrences of the lemma as this part of speech (the first of
      several homonyms with one part of speech gets them all);
    - `lemmaCount`: occurrences of the lemma as any part of speech;
    - `freq`: rank of the lemma by `lemmaCount`, shared by its records.
    """
    by_lemma: dict[str, list[dict]] = defaultdict(list)
    by_form: dict[str, list[dict]] = defaultdict(list)
    for record in records:
        by_lemma[record["lemma"]].append(record)
        for form in record["inflections"]:
            by_form[form].append(record)
    known = {(record["lemma"], record["pos"]) for record in records}
    pair_counts: Counter = Counter()
    lemma_counts: Counter = Counter()
    for form, count in frequency.items():
        for (lemma, pos), share in _shares(form, srlex, by_form, form_links, known):
            pair_counts[(lemma, pos)] += count * share
            lemma_counts[lemma] += count * share
    seen: set[tuple[str, str]] = set()
    for record in records:
        pair = (record["lemma"], record["pos"])
        record["count"] = 0 if pair in seen else round(pair_counts[pair])
        seen.add(pair)
    ranked = sorted(
        (lemma for lemma in by_lemma if round(lemma_counts[lemma]) > 0),
        key=lambda lemma: -lemma_counts[lemma],
    )
    for position, lemma in enumerate(ranked, start=1):
        for record in by_lemma[lemma]:
            record["freq"] = position
            record["lemmaCount"] = round(lemma_counts[lemma])
            record["sources"]["freq"] = "OpenSubtitles 2018 (FrequencyWords sr_50k)"


def _shares(form, srlex, by_form, form_links, known):
    """(lemma, part of speech) pairs a subtitle form belongs to, with shares."""
    weights = srlex.by_form.get(form)
    if weights:
        total = sum(weights.values())
        for pair, weight in weights.items():
            for lexicon_pair, share in _lexicon_pairs(pair, form, by_form, known):
                yield lexicon_pair, weight / total * share
        return
    pairs = [(record["lemma"], record["pos"]) for record in by_form.get(form, [])]
    pairs = pairs or [(lemma, None) for lemma in form_links.get(form, ())]
    for pair in pairs:
        yield pair, 1 / len(pairs)


def _lexicon_pairs(pair, form, by_form, known):
    """The lexicon lemmas an srLex (lemma, part of speech) stands for: itself,
    or the lexicon lemmas of the same part of speech that have the form."""
    if pair in known:
        return [(pair, 1.0)]
    same = {(r["lemma"], r["pos"]) for r in by_form.get(form, []) if r["pos"] == pair[1]}
    if not same:
        return [(pair, 1.0)]
    return [(other, 1 / len(same)) for other in sorted(same)]


def assign_keys(records: list[dict]) -> None:
    """`key` follows the word id rule of the spec: the lemma in lower case
    (spaces of a phrase become hyphens), plus the part of speech when the
    lexicon has the lemma more than once, plus a number for homonyms."""
    groups: dict[str, list[dict]] = defaultdict(list)
    for record in records:
        groups[record["lemma"].lower().replace(" ", "-")].append(record)
    for base, group in groups.items():
        if len(group) == 1:
            group[0]["key"] = base
            continue
        seen: Counter = Counter()
        for record in group:
            seen[record["pos"]] += 1
            number = seen[record["pos"]]
            record["key"] = f"{base}-{record['pos']}" + (f"-{number}" if number > 1 else "")


def public(record: dict) -> dict:
    """The lexicon record as written to lexicon.jsonl."""
    pairs = record["pairs"]
    return {
        "key": record["key"], "lemma": record["lemma"],
        "pos": None if record["pos"] == "phrase" else record["pos"],
        "phrase": record["pos"] == "phrase",
        "gender": record["gender"], "aspect": record["aspect"],
        "pair": pairs[0] if pairs else None, "pairs": pairs,
        "firstPerson": record["firstPerson"], "stress": record["stress"],
        "accented": record["accented"], "forms": record["tables"],
        "inflections": record["inflections"], "en": record["en"], "ru": record["ru"],
        "ruTranslations": record["ruTranslations"], "labels": record["labels"],
        "homonym": record["homonym"], "formsCheck": record["formsCheck"],
        "freq": record["freq"], "lemmaCount": record["lemmaCount"],
        "count": record["count"], "sources": record["sources"],
    }  # fmt: skip


# --- Coverage -------------------------------------------------------------------


def write_coverage(records: list[dict], english: EnglishWiktionary,
                   russian: RussianWiktionary) -> None:  # fmt: skip
    def count(predicate, subset=records) -> int:
        return sum(1 for record in subset if predicate(record))

    verbs = [record for record in records if record["pos"] == "verb"]
    by_rank: dict[int, list[dict]] = defaultdict(list)
    for record in records:
        if record["freq"]:
            by_rank[record["freq"]].append(record)
    coverage = {
        "lemmas": len(records),
        "withFrequency": count(lambda r: r["freq"]),
        "withForms": count(lambda r: r["tables"]),
        "formsFromWiktionary": count(lambda r: r["sources"].get("forms") == "en.wiktionary"),
        "formsFromSrLex": count(lambda r: r["sources"].get("forms") == "srLex 1.3"),
        "formsCheckedBySrLex": count(lambda r: r["formsCheck"]),
        "formsAllInSrLex": count(lambda r: r["formsCheck"] and not r["formsCheck"]["notInSrLex"]),
        "withStress": count(lambda r: r["stress"] is not None),
        "withEnglish": count(lambda r: r["en"]),
        "withRussian": count(lambda r: r["ru"]),
        "withRussianTranslations": count(lambda r: r["ruTranslations"]),
        "withAnyRussian": count(lambda r: r["ru"] or r["ruTranslations"]),
        "verbs": len(verbs),
        "verbsWithAspect": count(lambda r: r["aspect"], verbs),
        "verbsWithPair": count(lambda r: r["pairs"], verbs),
        "topLemmas": {},
    }
    checks = {
        "forms": lambda r: r["tables"],
        "stress": lambda r: r["stress"] is not None,
        "ru": lambda r: r["ru"],
        "anyRussian": lambda r: r["ru"] or r["ruTranslations"],
        "pair": lambda r: r["pairs"],
    }
    for size in (1000, 2000, 3000):
        top = [group for rank, group in by_rank.items() if rank <= size]
        coverage["topLemmas"][str(size)] = {
            name: sum(1 for group in top if any(check(r) for r in group))
            for name, check in checks.items()
        }
    coverage["wiktionaryExamples"] = {
        "en": len(english.examples), "ru": len(russian.examples),
    }  # fmt: skip
    write_text(COVERAGE, json.dumps(coverage, indent=2) + "\n")
    log(json.dumps(coverage, indent=2))


if __name__ == "__main__":
    main()

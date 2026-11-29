"""Form tables with Russian labels, built from Wiktionary or srLex cells.

A cell is a word form with a set of grammatical tags in Wiktionary's
vocabulary (`nominative`, `singular`, `first-person`, `participle`, ...).
`wiktionary_cells` and `srlex_cells` turn each source into cells; the table
builders do not care where a cell came from. The tables follow
`docs/product/dictionary.md` and the `forms` field of the dictionary asset:
`{"title", "columns", "rows": [{"label", "values"}]}`; several forms of one
cell are joined with ", ", a missing form is an empty string.
"""

from __future__ import annotations

import re
from dataclasses import dataclass

from shared import is_serbian_latin, strip_accents

CASES = [
    ("nominative", "именительный"),
    ("genitive", "родительный"),
    ("dative", "дательный"),
    ("accusative", "винительный"),
    ("vocative", "звательный"),
    ("instrumental", "творительный"),
    ("locative", "местный"),
]
NUMBERS = [("singular", "ед. ч."), ("plural", "мн. ч.")]
GENDERS = [("masculine", "м. р."), ("feminine", "ж. р."), ("neuter", "ср. р.")]
PERSONS = [("first-person", "1-е лицо"), ("second-person", "2-е лицо"),
           ("third-person", "3-е лицо")]  # fmt: skip

# Dialect tags: a cell carrying one of them is not standard Ekavian.
NON_EKAVIAN = {"Ijekavian", "Ikavian", "Kajkavian", "Chakavian", "Torlakian"}
_SKIPPED_TABLES = {"archaic"}
_GENDER_SUFFIX = re.compile(r"^(.+) ([mfn])$")
_GENDER_OF_SUFFIX = {"m": "masculine", "f": "feminine", "n": "neuter"}


@dataclass(frozen=True)
class Cell:
    tags: frozenset[str]
    form: str


def plain_form(raw: str) -> str | None:
    """A table form without accent marks; None for a gap (`-`) or a form
    that is not Serbian Latin."""
    plain, _ = strip_accents(raw.strip())
    if not is_serbian_latin(plain, extra=" "):
        return None
    return plain


# --- Wiktionary --------------------------------------------------------------


def wiktionary_cells(entry: dict) -> list[Cell]:
    """Cells of the declension or conjugation tables of a kaikki.org entry.

    Persons of the present tense and the gender of the past participle are
    not tagged by kaikki.org; they are read from the table order and the
    person endings, which the table itself shows.
    """
    raw = list(_table_forms(entry))
    cells: list[Cell] = []
    cells += _present_cells(raw)
    cells += _imperative_cells(raw)
    cells += _participle_cells(raw)
    cells += [
        Cell(frozenset(tags), form)
        for tags, form, _ in raw
        if not tags & {"present", "imperative", "error-unrecognized-form"}
    ]
    return cells


def _table_forms(entry: dict):
    """(tags, plain form, raw form) of each table cell, skipping archaic
    tables, gaps and dialect forms."""
    table = None
    for item in entry.get("forms", []):
        if item.get("source") not in ("declension", "conjugation", "inflection"):
            continue
        tags = set(item.get("tags", []))
        if "table-tags" in tags:
            table = item["form"]
            continue
        if "inflection-template" in tags or table in _SKIPPED_TABLES:
            continue
        if tags & NON_EKAVIAN:
            continue
        raw = item["form"].strip()
        form = plain_form(_GENDER_SUFFIX.sub(r"\1", raw))
        if form:
            yield tags, form, raw


def _present_cells(raw) -> list[Cell]:
    present = [(tags, form) for tags, form, _ in raw if "present" in tags]
    if any("imperfective" in tags for tags, _ in present):
        present = [(t, f) for t, f in present if "perfective" not in t or "imperfective" in t]
    cells = []
    for number in ("singular", "plural"):
        seen_first = False
        for tags, form in present:
            if number not in tags:
                continue
            person = _person(tags, form, number, seen_first)
            seen_first = seen_first or person == "first-person"
            cells.append(Cell(frozenset({"present", number, person}), form))
    return cells


def _person(tags: set, form: str, number: str, seen_first: bool) -> str:
    """Person of a present-tense form: tagged third person, or read from the
    ending (-m/-u first, -š second; -mo first, -te second plural)."""
    if "third-person" in tags:
        return "third-person"
    word = form.split()[-1]
    if number == "singular":
        if word.endswith("š"):
            return "second-person"
        if word.endswith(("m", "u")) or not seen_first:
            return "first-person"
        return "second-person"
    if word.endswith("mo"):
        return "first-person"
    if word.endswith("te"):
        return "second-person"
    return "second-person" if seen_first else "first-person"


def _imperative_cells(raw) -> list[Cell]:
    cells = []
    for tags, form, _ in raw:
        if "imperative" not in tags or "third-person" in tags:
            continue
        if "singular" in tags:
            person = "second-person"
        elif form.endswith("mo"):
            person = "first-person"
        elif form.endswith("te"):
            person = "second-person"
        else:
            continue
        number = "singular" if "singular" in tags else "plural"
        cells.append(Cell(frozenset({"imperative", number, person}), form))
    return cells


def _participle_cells(raw) -> list[Cell]:
    """The active past participle: the first "X m", "X f", "X n" cells of the
    singular; the passive participle follows them in the same table."""
    cells = []
    seen: set[str] = set()
    for tags, form, raw_form in raw:
        match = _GENDER_SUFFIX.match(raw_form)
        if "error-unrecognized-form" not in tags or "singular" not in tags or not match:
            continue
        gender = _GENDER_OF_SUFFIX[match.group(2)]
        if len(seen) == 3 and gender in seen:
            break
        seen.add(gender)
        cells.append(Cell(frozenset({"participle", "singular", gender}), form))
    return cells


# --- srLex ---------------------------------------------------------------------

_SRLEX_VALUES = {
    ("Case", "nominative"): "nominative", ("Case", "genitive"): "genitive",
    ("Case", "dative"): "dative", ("Case", "accusative"): "accusative",
    ("Case", "vocative"): "vocative", ("Case", "locative"): "locative",
    ("Case", "instrumental"): "instrumental",
    ("Number", "singular"): "singular", ("Number", "plural"): "plural",
    ("Gender", "masculine"): "masculine", ("Gender", "feminine"): "feminine",
    ("Gender", "neuter"): "neuter",
    ("Person", "first"): "first-person", ("Person", "second"): "second-person",
    ("Person", "third"): "third-person",
    ("VForm", "present"): "present", ("VForm", "participle"): "participle",
    ("VForm", "imperative"): "imperative", ("VForm", "infinitive"): "infinitive",
    ("Degree", "positive"): "positive", ("Degree", "comparative"): "comparative",
    ("Degree", "superlative"): "superlative",
    ("Definiteness", "yes"): "definite", ("Definiteness", "no"): "indefinite",
    ("Animate", "yes"): "animate", ("Animate", "no"): "inanimate",
}  # fmt: skip


def srlex_tags(features: str) -> frozenset[str]:
    """Wiktionary-style tags of srLex MSD features (`Case=nominative|...`)."""
    tags = set()
    for pair in features.split("|"):
        key, _, value = pair.partition("=")
        tag = _SRLEX_VALUES.get((key, value))
        if tag:
            tags.add(tag)
    return frozenset(tags)


def srlex_cells(rows: list[tuple[str, str]]) -> list[Cell]:
    """Cells of one srLex paradigm, given as (form, features) rows.

    srLex lists Ijekavian variants under Ekavian lemmas (`mlijeka` under
    `mleko`); a variant that differs from another form of the same cell only
    by `ije`/`je` in place of `e` is dropped.
    """
    by_tags: dict[frozenset[str], list[str]] = {}
    for form, features in rows:
        if is_serbian_latin(form):
            by_tags.setdefault(srlex_tags(features), []).append(form)
    cells = []
    for tags, forms in by_tags.items():
        cells += [Cell(tags, form) for form in forms if not is_yat_variant(form, forms)]
    return cells


def is_yat_variant(form: str, others) -> bool:
    """Whether [form] is the Ijekavian twin of an Ekavian form in [others]."""
    lower = form.lower()
    for reflex in ("ije", "je"):
        start = lower.find(reflex)
        while start != -1:
            ekavian = lower[:start] + "e" + lower[start + len(reflex):]
            if ekavian != lower and ekavian in {other.lower() for other in others}:
                return True
            start = lower.find(reflex, start + 1)
    return False


# --- Tables --------------------------------------------------------------------


def build_tables(pos: str, cells: list[Cell]) -> list[dict]:
    builders = {
        "noun": _noun_tables,
        "verb": _verb_tables,
        "adjective": _adjective_tables,
        "pronoun": _pronoun_tables,
        "numeral": _pronoun_tables,
    }
    builder = builders.get(pos)
    return builder(cells) if builder else []


def first_person(cells: list[Cell]) -> str | None:
    forms = _forms(cells, {"present", "singular", "first-person"})
    return forms[0] if forms else None


def table_forms(tables: list[dict]) -> list[str]:
    """Every form shown in [tables], once."""
    forms: list[str] = []
    for table in tables:
        for row in table["rows"]:
            for value in row["values"]:
                for form in value.split(", "):
                    if form and form not in forms:
                        forms.append(form)
    return forms


def _forms(cells: list[Cell], required: set[str], excluded: set[str] = frozenset()) -> list[str]:
    forms: list[str] = []
    for cell in cells:
        if required <= cell.tags and not cell.tags & excluded and cell.form not in forms:
            forms.append(cell.form)
    return forms


def _value(cells: list[Cell], required: set[str], excluded: set[str] = frozenset()) -> str:
    return ", ".join(_forms(cells, required, excluded))


def _table(title: str, columns: list[str], rows: list[tuple[str, list[str]]]) -> dict | None:
    """A table, dropping empty rows and columns; None when nothing is left."""
    keep = [i for i in range(len(columns)) if any(values[i] for _, values in rows)]
    rows = [(label, [values[i] for i in keep]) for label, values in rows]
    rows = [(label, values) for label, values in rows if any(values)]
    if not rows:
        return None
    return {
        "title": title,
        "columns": [columns[i] for i in keep],
        "rows": [{"label": label, "values": values} for label, values in rows],
    }


def _present(*tables: dict | None) -> list[dict]:
    return [table for table in tables if table]


def _noun_tables(cells: list[Cell]) -> list[dict]:
    rows = [
        (label, [_value(cells, {case, number}) for number, _ in NUMBERS])
        for case, label in CASES
    ]
    return _present(_table("Падежи", [label for _, label in NUMBERS], rows))


def _verb_tables(cells: list[Cell]) -> list[dict]:
    numbers = [label for _, label in NUMBERS]
    present = [
        (label, [_value(cells, {"present", number, person}) for number, _ in NUMBERS])
        for person, label in PERSONS
    ]
    past = [
        (label, [_value(cells, {"participle", "singular", gender})])
        for gender, label in [("masculine", "мужской род"), ("feminine", "женский род"),
                              ("neuter", "средний род")]
    ]  # fmt: skip
    imperative = [
        (label, [_value(cells, {"imperative", number, person}) for number, _ in NUMBERS])
        for person, label in PERSONS[:2]
    ]
    return _present(
        _table("Настоящее время", numbers, present),
        _table("Прошедшее время", ["ед. ч."], past),
        _table("Повелительное наклонение", numbers, imperative),
    )


def _adjective_tables(cells: list[Cell]) -> list[dict]:
    base = {"nominative", "singular", "positive"}
    definiteness = "indefinite" if _forms(cells, base | {"indefinite"}) else "definite"
    rows = [
        ("положительная степень",
         [_value(cells, base | {definiteness, gender}) for gender, _ in GENDERS]),
        ("сравнительная степень",
         [_value(cells, {"nominative", "singular", "comparative", gender})
          for gender, _ in GENDERS]),
    ]  # fmt: skip
    columns = [label for _, label in GENDERS]
    return _present(_table("Именительный падеж, ед. ч.", columns, rows))


def _pronoun_tables(cells: list[Cell]) -> list[dict]:
    """Personal pronouns decline like nouns; pronouns and numerals with
    gender get a table per number with a column per gender."""
    genders = [g for g, _ in GENDERS if any(g in cell.tags for cell in cells)]
    if not genders:
        return _noun_tables(cells)
    columns = [label for gender, label in GENDERS if gender in genders]
    numbers = [n for n, _ in NUMBERS if any(n in cell.tags for cell in cells)]
    titles = {"singular": "Единственное число", "plural": "Множественное число"}
    groups = [({number}, titles[number]) for number in numbers] or [(set(), "Падежи")]
    tables = []
    for required, title in groups:
        rows = [
            (label, [_value(cells, {case, gender} | required) for gender in genders])
            for case, label in CASES
        ]
        tables.append(_table(title, columns, rows))
    return _present(*tables)

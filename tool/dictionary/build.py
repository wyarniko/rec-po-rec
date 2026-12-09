#!/usr/bin/env python3
"""Step 5: build assets/dictionary/dictionary.json from the curated files.

    python3 tool/dictionary/build.py                    # check and write the asset
    python3 tool/dictionary/build.py --check            # check only
    python3 tool/dictionary/build.py --check-selection  # check the word list only
    python3 tool/dictionary/build.py --out FILE         # write somewhere else

Reads dictionary/curated/{categories,words}.tsv, every translations*.tsv and
examples*.tsv (parts written by different people; formats in
dictionary/curated/README.md), the grammar corrections of overrides.tsv
and, for words with a `lexicon` key, build/dictionary-work/lexicon.jsonl. Writes the asset in the format of
lib/data/dictionary/dictionary_json.dart. The version goes up by one when the
content differs from the current asset.

The build refuses to write when a check fails: every word has one
translation, ids are unique and none of the shipped ids disappears, Serbian
text is Latin and comes from the lexicon or a named source, stress points at
a vowel (or syllabic r) of the word, categories exist, aspect pairs link two
verbs of different aspects (a pair named on one of them is completed on the
other), examples are at most three per word and eight words long and come
from one file per word. Form sentences (form-sentences*.tsv, ADR 0004) name a
form of the word's tables and the cells that hold it, contain that form once
as a word, are at most eight words long, at most three per form, and serve
one form of a word only.

`--check-selection` checks the word list without translations and examples:
categories, ids, lexicon keys, Serbian text, stress, pairs and photos.

Where the Serbian text came from goes to the word's `sources`: `text`
(`text_source` of words.tsv, e.g. a Tatoeba sentence with its author) and
`examples` and `formSentences` (Tatoeba ids and authors of the sentences and
of their translations), next to `translation`, `forms`, `stress` and `image`.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from form_sentences import MAX_PER_FORM, form_cells  # noqa: E402
from shared import (  # noqa: E402
    ASSET,
    CURATED,
    LEXICON,
    REPO,
    VOWELS,
    has_cyrillic,
    is_serbian_latin,
    is_syllabic_r,
    read_jsonl,
    read_tsv,
)

MAX_EXAMPLES = 3
MAX_EXAMPLE_WORDS = 8
_ID = re.compile(r"^[a-zčćđšž0-9]+(-[a-zčćđšž0-9]+)*$")
_SERBIAN_TEXT = " -'.,!?"
_EXAMPLE_SOURCE = re.compile(r"^(Tatoeba #\d+ \(.+\)|(en|ru)\.wiktionary: .+)$")
_WORD = re.compile(r"[^\W\d_]+")


class BuildError(Exception):
    def __init__(self, problems: list[str]) -> None:
        super().__init__("\n".join(problems))
        self.problems = problems


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--check", action="store_true", help="check, do not write")
    parser.add_argument(
        "--check-selection", action="store_true",
        help="check the word list only: no translations or examples needed",
    )  # fmt: skip
    parser.add_argument("--out", type=Path, default=ASSET, help="output file")
    parser.add_argument("--curated", type=Path, default=CURATED, help="curated directory")
    parser.add_argument("--lexicon", type=Path, default=LEXICON, help="lexicon.jsonl")
    parser.add_argument(
        "--allow-removed", action="store_true",
        help="allow ids of the current asset to disappear (progress is bound to ids)",
    )  # fmt: skip
    args = parser.parse_args()

    current = _read_json(ASSET)
    try:
        dictionary = build(
            args.curated, args.lexicon, current, args.allow_removed,
            selection_only=args.check_selection,
        )  # fmt: skip
    except BuildError as error:
        print(f"{len(error.problems)} problem(s):", file=sys.stderr)
        for problem in error.problems:
            print(f"  - {problem}", file=sys.stderr)
        sys.exit(1)
    summary = f"{len(dictionary['words'])} words, version {dictionary['version']}"
    if args.check_selection:
        print(f"ok: selection of {len(dictionary['words'])} words")
        return
    if args.check:
        print(f"ok: {summary}")
        return
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(encode(dictionary), encoding="utf-8")
    print(f"wrote {_display(args.out)}: {summary}")


def build(curated: Path, lexicon_path: Path, current: dict | None,
          allow_removed: bool = False, selection_only: bool = False) -> dict:  # fmt: skip
    """The dictionary built from [curated]; raises BuildError.

    With [selection_only] translations and examples are neither read nor
    required: only the word list is checked.
    """
    categories = read_tsv(curated / "categories.tsv")
    words = read_tsv(curated / "words.tsv")
    if not words:
        raise BuildError([
            f"{_display(curated / 'words.tsv')} has no words: nothing is selected yet, "
            "the current asset stays as it is"
        ])  # fmt: skip
    lexicon = _read_lexicon(lexicon_path, words)

    problems: list[str] = []
    built_categories = _categories(categories, problems)
    known_categories = {category["id"] for category in built_categories}
    built_words = [
        _word(position, row, lexicon, known_categories, problems)
        for position, row in enumerate(words, start=1)
    ]
    if not selection_only:
        _add_translations(built_words, read_parts(curated, "translations"), problems)
        _add_examples(built_words, read_parts(curated, "examples"), lexicon, words, problems)
        _add_form_sentences(built_words, read_parts(curated, "form-sentences"), problems)
    _apply_overrides(built_words, read_tsv_if_exists(curated / "overrides.tsv"), problems)
    _check_ids(built_words, current, allow_removed, problems)
    _complete_pairs(built_words)
    _check_pairs(built_words, problems)
    for word in built_words:
        word["sources"] = _ordered_sources(word["sources"])
        _check_word(word, problems)
    if problems:
        raise BuildError(problems)

    dictionary = {"version": 1, "categories": built_categories, "words": built_words}
    dictionary["version"] = _version(dictionary, current)
    return dictionary


def read_tsv_if_exists(path: Path) -> list[dict]:
    return read_tsv(path) if path.exists() else []


def read_parts(curated: Path, stem: str) -> list[dict]:
    """Rows of `<stem>.tsv` and of every `<stem>-*.tsv` (parts written by
    different people), in file name order; each row keeps its file name
    under `_file`."""
    rows = []
    for path in sorted(curated.glob(f"{stem}*.tsv")):
        if path.stem == stem or path.stem.startswith(f"{stem}-"):
            rows += [{**row, "_file": path.name} for row in read_tsv(path)]
    return rows


# --- Categories ---------------------------------------------------------------------


def _categories(rows: list[dict], problems: list[str]) -> list[dict]:
    seen: set[str] = set()
    categories = []
    for row in rows:
        category_id = row.get("id", "")
        if not _ID.match(category_id) or category_id in seen:
            problems.append(f"category {category_id!r}: bad or repeated id")
        seen.add(category_id)
        if not row.get("title"):
            problems.append(f"category {category_id}: no title")
        if not re.fullmatch(r"-?\d+", row.get("sort_order", "")):
            problems.append(f"category {category_id}: sort_order must be a number")
            continue
        categories.append({
            "id": category_id, "title": row.get("title", ""),
            "sortOrder": int(row["sort_order"]), "group": row.get("group") or None,
        })  # fmt: skip
    return categories


# --- Words ---------------------------------------------------------------------


def _read_lexicon(path: Path, words: list[dict]) -> dict[str, dict]:
    keys = {row["lexicon"] for row in words if row.get("lexicon")}
    if not keys:
        return {}
    if not path.exists():
        raise BuildError([f"{_display(path)} is missing: run extract.py first"])
    return {record["key"]: record for record in read_jsonl(path) if record["key"] in keys}


def _word(position: int, row: dict, lexicon: dict, categories: set[str],
          problems: list[str]) -> dict:  # fmt: skip
    word_id = row.get("id", "")
    serbian = row.get("serbian", "")
    record = _lexicon_record(row, lexicon, problems)
    word_categories = [c.strip() for c in row.get("categories", "").split(",") if c.strip()]
    for category in word_categories:
        if category not in categories:
            problems.append(f"word {word_id}: unknown category {category!r}")
    if not word_categories:
        problems.append(f"word {word_id}: no category")
    if row.get("false_friend") not in ("", "yes", None):
        problems.append(f"word {word_id}: false_friend must be empty or 'yes'")
    image = row.get("image") or None
    sources = {}
    if row.get("text_source"):
        sources["text"] = row["text_source"]
    if record:
        sources.update(_record_sources(record))
    if image:
        sources["image"] = row.get("image_source", "")
        if not row.get("image_source"):
            problems.append(f"word {word_id}: image without image_source")
        if not (REPO / image).exists():
            problems.append(f"word {word_id}: {image} does not exist")
    return {
        "id": word_id,
        "serbian": serbian,
        "translation": "",
        "rank": position,
        "pos": record["pos"] if record else None,
        "gender": record["gender"] if record else None,
        "aspect": _aspect(record),
        "pair": row.get("pair") or None,
        "firstPerson": record["firstPerson"] if record else None,
        "stress": record["stress"] if record and _same_text(serbian, record) else None,
        "forms": record["forms"] if record else [],
        "examples": [],
        "formSentences": [],
        "image": image,
        "falseFriend": row.get("false_friend") == "yes",
        "unverified": False,
        "categories": word_categories,
        "sources": sources,
    }


def _lexicon_record(row: dict, lexicon: dict, problems: list[str]) -> dict | None:
    """The lexicon record of a word, checking that the Serbian text is the
    lemma; a word without one must name the source of its text."""
    word_id, key = row.get("id", ""), row.get("lexicon", "")
    if not key:
        if not row.get("text_source"):
            problems.append(f"word {word_id}: no lexicon key and no text_source")
        return None
    record = lexicon.get(key)
    if record is None:
        problems.append(f"word {word_id}: lexicon key {key!r} not found")
        return None
    if row.get("serbian", "").lower() != record["lemma"].lower():
        problems.append(
            f"word {word_id}: serbian {row.get('serbian')!r} is not the lexicon lemma "
            f"{record['lemma']!r}"
        )
    return record


def _same_text(serbian: str, record: dict) -> bool:
    return serbian.lower() == record["lemma"].lower()


def _aspect(record: dict | None) -> str | None:
    aspect = record["aspect"] if record else None
    return aspect if aspect in ("imperfective", "perfective") else None


def _record_sources(record: dict) -> dict[str, str]:
    sources = {}
    forms_source = record["sources"].get("forms")
    if record["forms"] and forms_source:
        entry = record["sources"].get("entry", "")
        sources["forms"] = entry if forms_source == "en.wiktionary" else forms_source
    if record["stress"] is not None and record.get("accented"):
        sources["stress"] = f"en.wiktionary: {record['accented']}"
    return sources


# --- Translations and examples ---------------------------------------------------


def _add_translations(words: list[dict], rows: list[dict], problems: list[str]) -> None:
    by_id = {word["id"]: word for word in words}
    files: dict[str, list[str]] = {}
    for row in rows:
        word_id = row.get("id", "")
        word = by_id.get(word_id)
        if word is None:
            problems.append(f"{row.get('_file')}: translation for unknown word {word_id!r}")
            continue
        files.setdefault(word_id, []).append(row.get("_file", ""))
        if len(files[word_id]) == 2:
            problems.append(
                f"word {word_id}: more than one translation row ({', '.join(files[word_id])})"
            )
        evidence = [item.strip() for item in row.get("evidence", "").split(";") if item.strip()]
        word["translation"] = row.get("translation", "")
        word["unverified"] = _unverified(word_id, row, evidence, problems)
        word["sources"] = {"translation": "; ".join(evidence), **word["sources"]}
        if not evidence:
            problems.append(f"word {word_id}: translation without evidence")
    for word in words:
        if not word["translation"]:
            problems.append(f"word {word['id']}: no translation")


def _unverified(word_id: str, row: dict, evidence: list[str], problems: list[str]) -> bool:
    """«перевод не проверен»: `unverified` (yes/no) or `verified` (1/0) when
    the row decides, otherwise fewer than two pieces of evidence."""
    flag, verified = row.get("unverified", ""), row.get("verified", "")
    if flag not in ("", "yes", "no"):
        problems.append(f"word {word_id}: unverified must be empty, 'yes' or 'no'")
    if verified not in ("", "1", "0"):
        problems.append(f"word {word_id}: verified must be empty, 1 or 0")
    if flag and verified and (flag == "yes") != (verified == "0"):
        problems.append(f"word {word_id}: unverified and verified disagree")
    if flag:
        return flag == "yes"
    if verified:
        return verified == "0"
    return len(evidence) < 2


def _add_examples(words: list[dict], rows: list[dict], lexicon: dict,
                  word_rows: list[dict], problems: list[str]) -> None:  # fmt: skip
    by_id = {word["id"]: word for word in words}
    forms_of = {
        row["id"]: set(lexicon[row["lexicon"]]["inflections"])
        for row in word_rows
        if row.get("lexicon") in lexicon
    }
    attributions: dict[str, list[str]] = {}
    files: dict[str, str] = {}
    for row in rows:
        word = by_id.get(row.get("id", ""))
        if word is None:
            problems.append(f"{row.get('_file')}: example for unknown word {row.get('id')!r}")
            continue
        first = files.setdefault(word["id"], row.get("_file", ""))
        if first != row.get("_file", ""):
            problems.append(
                f"word {word['id']}: examples in more than one file ({first}, {row.get('_file')})"
            )
        serbian, russian = row.get("serbian", ""), row.get("russian", "")
        word["examples"].append({"serbian": serbian, "russian": russian})
        _check_example(word["id"], row, forms_of.get(word["id"]), problems)
        attributions.setdefault(word["id"], []).append(
            f"{row.get('serbian_source', '')}, перевод: {row.get('russian_source', '')}"
        )
    for word_id, items in attributions.items():
        by_id[word_id]["sources"]["examples"] = " | ".join(items)


def _check_example(word_id: str, row: dict, forms: set[str] | None,
                   problems: list[str]) -> None:  # fmt: skip
    serbian, russian = row.get("serbian", ""), row.get("russian", "")
    words = _WORD.findall(serbian.lower())
    where = f"word {word_id}: example {serbian!r}"
    if not words or has_cyrillic(serbian) or not all(is_serbian_latin(w) for w in words):
        problems.append(f"{where} is not Serbian Latin text")
    if len(words) > MAX_EXAMPLE_WORDS:
        problems.append(f"{where} has more than {MAX_EXAMPLE_WORDS} words")
    if not russian:
        problems.append(f"{where} has no Russian translation")
    if not _EXAMPLE_SOURCE.match(row.get("serbian_source", "")):
        problems.append(f"{where}: serbian_source must be 'Tatoeba #id (author)' "
                        "or 'en.wiktionary: …' / 'ru.wiktionary: …'")  # fmt: skip
    if not row.get("russian_source"):
        problems.append(f"{where}: no russian_source")
    if forms is not None and not has_form(words, forms):
        problems.append(f"{where} has no form of the word")


def has_form(words: list[str], forms: set[str]) -> bool:
    """Whether a sentence of [words] holds one of [forms]; a form of several
    words (`koliko dugo`) has to stand in the sentence in that order."""
    if set(words) & forms:
        return True
    text = f" {' '.join(words)} "
    return any(f" {form} " in text for form in forms if " " in form)


def _ordered_sources(sources: dict[str, str]) -> dict[str, str]:
    order = ["translation", "text", "forms", "stress", "examples", "formSentences", "image"]
    return {key: sources[key] for key in order if key in sources}


# --- Form sentences ------------------------------------------------------------------


def _add_form_sentences(words: list[dict], rows: list[dict], problems: list[str]) -> None:
    """Adds `formSentences` to the words: each with its form, the cells that
    hold it as [table, row, column] indices into `forms`, and the sentence.
    Sentences of a word go in the order of its tables, then of the files."""
    by_id = {word["id"]: word for word in words}
    added: dict[str, list[tuple[tuple, dict, str]]] = {}
    for row in rows:
        word = by_id.get(row.get("id", ""))
        if word is None:
            problems.append(f"{row.get('_file')}: form sentence for unknown word {row.get('id')!r}")
            continue
        sentence = _form_sentence(word, row, problems)
        if sentence is not None:
            attribution = f"{row['serbian_source']}, перевод: {row['russian_source']}"
            added.setdefault(word["id"], []).append((sentence["cells"][0], sentence, attribution))
    for word_id, items in added.items():
        _check_form_counts(word_id, [sentence for _, sentence, _ in items], problems)
        items.sort(key=lambda item: item[0])
        by_id[word_id]["formSentences"] = [sentence for _, sentence, _ in items]
        by_id[word_id]["sources"]["formSentences"] = " | ".join(item[2] for item in items)


def _form_sentence(word: dict, row: dict, problems: list[str]) -> dict | None:
    form, serbian = row.get("form", ""), row.get("serbian", "")
    where = f"word {word['id']}: form sentence {serbian!r}"
    cells = form_cells(word["forms"], word["serbian"]).get(form)
    if cells is None:
        problems.append(f"{where}: {form!r} is not a form of the word's tables "
                        "(or is the dictionary form)")  # fmt: skip
        return None
    labels = {cell.label(): cell for cell in cells}
    named = [label.strip() for label in row.get("cells", "").split(";") if label.strip()]
    unknown = [label for label in named if label not in labels]
    if not named or unknown:
        problems.append(f"{where}: cells {unknown or row.get('cells')!r} are not cells of "
                        f"{form!r}; they are: {'; '.join(labels)}")  # fmt: skip
        return None
    words = _WORD.findall(serbian.lower())
    if not words or has_cyrillic(serbian) or not all(is_serbian_latin(w) for w in words):
        problems.append(f"{where} is not Serbian Latin text")
    if len(words) > MAX_EXAMPLE_WORDS:
        problems.append(f"{where} has more than {MAX_EXAMPLE_WORDS} words")
    if words.count(form) != 1:
        problems.append(f"{where} must hold {form!r} once as a word")
    if not row.get("russian"):
        problems.append(f"{where} has no Russian translation")
    if not re.fullmatch(r"Tatoeba #\d+ \(.+\)", row.get("serbian_source", "")):
        problems.append(f"{where}: serbian_source must be 'Tatoeba #id (author)'")
    if not row.get("russian_source"):
        problems.append(f"{where}: no russian_source")
    return {
        "form": form,
        "cells": sorted(_cell_index(word["forms"], labels[label]) for label in dict.fromkeys(named)),
        "serbian": serbian,
        "russian": row.get("russian", ""),
    }


def _cell_index(tables: list[dict], cell) -> list[int]:
    for t, table in enumerate(tables):
        if table["title"] != cell.table:
            continue
        for r, row in enumerate(table["rows"]):
            if row["label"] == cell.row:
                return [t, r, table["columns"].index(cell.column)]
    raise AssertionError(f"cell {cell.label()} is not in the tables")


def _check_form_counts(word_id: str, sentences: list[dict], problems: list[str]) -> None:
    per_form: dict[str, int] = {}
    used: dict[str, str] = {}
    for sentence in sentences:
        per_form[sentence["form"]] = per_form.get(sentence["form"], 0) + 1
        other = used.get(sentence["serbian"])
        used[sentence["serbian"]] = sentence["form"]
        if other == sentence["form"]:
            problems.append(f"word {word_id}: {sentence['serbian']!r} twice for {other!r}")
        elif other is not None:
            problems.append(f"word {word_id}: {sentence['serbian']!r} serves two forms, "
                            f"{other!r} and {sentence['form']!r}")  # fmt: skip
    for form, count in per_form.items():
        if count > MAX_PER_FORM:
            problems.append(f"word {word_id}: more than {MAX_PER_FORM} sentences for {form!r}")


# --- Grammar overrides -------------------------------------------------------------

# Fields overrides.tsv may correct, with their allowed values ("" = none).
OVERRIDABLE = {
    "pos": {"noun", "verb", "adjective", "pronoun", "numeral", "adverb", "preposition",
            "conjunction", "particle", "interjection", ""},
    "gender": {"masculine", "feminine", "neuter", ""},
    "aspect": {"imperfective", "perfective", ""},
}  # fmt: skip


def _apply_overrides(words: list[dict], rows: list[dict], problems: list[str]) -> None:
    """Corrections of grammar the lexicon took over from an error of its
    source: `id`, `field`, `value` (empty for none), `reason`."""
    by_id = {word["id"]: word for word in words}
    for row in rows:
        word_id, field, value = row.get("id", ""), row.get("field", ""), row.get("value", "")
        where = f"overrides.tsv: word {word_id!r}"
        if word_id not in by_id:
            problems.append(f"{where} is not on the word list")
        elif field not in OVERRIDABLE:
            problems.append(f"{where}: field must be one of {', '.join(sorted(OVERRIDABLE))}")
        elif value not in OVERRIDABLE[field]:
            problems.append(f"{where}: {value!r} is not a value of {field}")
        elif not row.get("reason"):
            problems.append(f"{where}: an override needs a reason")
        else:
            by_id[word_id][field] = value or None


# --- Checks ----------------------------------------------------------------------


def _check_ids(words: list[dict], current: dict | None, allow_removed: bool,
               problems: list[str]) -> None:  # fmt: skip
    ids = [word["id"] for word in words]
    for word_id in ids:
        if not _ID.match(word_id):
            problems.append(f"word {word_id!r}: an id is lower-case Latin, digits and hyphens")
    repeated = sorted({word_id for word_id in ids if ids.count(word_id) > 1})
    if repeated:
        problems.append(f"repeated word ids: {', '.join(repeated)}")
    if current and not allow_removed:
        removed = [word["id"] for word in current.get("words", []) if word["id"] not in ids]
        if removed:
            problems.append(
                "ids of the current asset are missing (progress is bound to them; "
                f"--allow-removed to accept): {', '.join(removed)}"
            )


def _complete_pairs(words: list[dict]) -> None:
    """A pair named on one verb only is completed on the other one, so that
    a new row pairs with a verb already on the list without editing its row.
    A verb that names another pair keeps it, and _check_pairs reports it."""
    by_id = {word["id"]: word for word in words}
    for word in words:
        other = by_id.get(word["pair"] or "")
        if other is not None and other is not word and other["pair"] is None:
            other["pair"] = word["id"]


def _check_pairs(words: list[dict], problems: list[str]) -> None:
    by_id = {word["id"]: word for word in words}
    for word in words:
        pair = word["pair"]
        if pair is None:
            continue
        other = by_id.get(pair)
        if other is None:
            problems.append(f"word {word['id']}: pair {pair!r} is not a word")
        elif other["pair"] != word["id"]:
            problems.append(f"word {word['id']}: pair {pair} does not point back")
        elif word["pos"] != "verb" or other["pos"] != "verb":
            problems.append(f"word {word['id']}: an aspect pair links two verbs")
        elif word["aspect"] == other["aspect"]:
            problems.append(f"word {word['id']}: pair {pair} has the same aspect")


def _check_word(word: dict, problems: list[str]) -> None:
    serbian = word["serbian"]
    if not serbian or not is_serbian_latin(serbian, extra=_SERBIAN_TEXT):
        problems.append(f"word {word['id']}: serbian {serbian!r} is not Serbian Latin text")
    stress = word["stress"]
    if stress is not None and not _is_stressable(serbian, stress):
        problems.append(f"word {word['id']}: stress {stress} is not a vowel of {serbian!r}")
    for table in word["forms"]:
        for row in table["rows"]:
            for value in row["values"]:
                if value and not is_serbian_latin(value, extra=" ,"):
                    problems.append(f"word {word['id']}: form {value!r} is not Serbian Latin")
    if len(word["examples"]) > MAX_EXAMPLES:
        problems.append(f"word {word['id']}: more than {MAX_EXAMPLES} examples")


def _is_stressable(serbian: str, index: int) -> bool:
    if not 0 <= index < len(serbian):
        return False
    letter = serbian[index].lower()
    return letter in VOWELS or (letter == "r" and is_syllabic_r(serbian, index))


# --- Output ----------------------------------------------------------------------


def _version(dictionary: dict, current: dict | None) -> int:
    if not current:
        return 1
    old = current.get("version", 0)
    same = {**current, "version": None} == {**dictionary, "version": None}
    return old if same else old + 1


def encode(dictionary: dict) -> str:
    """Two-space indentation, like DictionaryJson.encode in the app."""
    return json.dumps(dictionary, ensure_ascii=False, indent=2) + "\n"


def _read_json(path: Path) -> dict | None:
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else None


def _display(path: Path) -> str:
    try:
        return str(path.resolve().relative_to(REPO))
    except ValueError:
        return str(path)


if __name__ == "__main__":
    main()

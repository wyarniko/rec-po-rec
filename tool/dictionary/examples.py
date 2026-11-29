#!/usr/bin/env python3
"""Step 4: find example sentence candidates for each lemma.

    python3 tool/dictionary/examples.py           # ranked lemmas and those of words.tsv
    python3 tool/dictionary/examples.py --words   # lemmas of dictionary/curated/words.tsv
    python3 tool/dictionary/examples.py --all     # every lexicon lemma

Writes build/dictionary-work/examples.jsonl: per lemma, up to 10 Tatoeba
sentences that contain one of its forms (the form tables of lexicon.jsonl;
the words of a phrase in their order), have at most 8 words and a direct
translation — Russian first, then English. Sentences keep their Tatoeba ids and authors (CC BY 2.0 FR asks
for attribution); Cyrillic sentences are transliterated to Latin. Example
sentences of the Wiktionary entries follow under `wiktionary`.

A sentence is skipped when it has an Ijekavian form (ijekavian-forms.txt
from extract.py) or a letter outside the Serbian alphabet.
"""

from __future__ import annotations

import argparse
import re
import sys
from collections import defaultdict
from dataclasses import dataclass, field
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from shared import (  # noqa: E402
    CURATED,
    LEXICON,
    SOURCES,
    WIKTIONARY_EXAMPLES,
    WORK,
    has_cyrillic,
    is_serbian_latin,
    log,
    open_text,
    read_jsonl,
    read_tsv,
    require,
    to_latin,
    write_jsonl,
)

TATOEBA = SOURCES / "tatoeba"
EXAMPLES = WORK / "examples.jsonl"
IJEKAVIAN_FORMS = WORK / "ijekavian-forms.txt"
MAX_WORDS = 8
MAX_EXAMPLES = 10
_WORD = re.compile(r"[^\W\d_]+")


@dataclass
class Sentence:
    id: int
    text: str
    """Latin text."""
    author: str
    script: str
    words: list[str]
    ids: list[int] = field(default_factory=list)
    """Every Tatoeba id with this text (Latin and Cyrillic copies)."""
    ru: list[dict] = field(default_factory=list)
    en: list[dict] = field(default_factory=list)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    scope = parser.add_mutually_exclusive_group()
    scope.add_argument("--words", action="store_true", help="only words.tsv lemmas")
    scope.add_argument("--all", action="store_true", help="every lexicon lemma")
    args = parser.parse_args()
    require(LEXICON, "extract.py")
    for name in ("srp_sentences_detailed", "rus_sentences_detailed", "eng_sentences_detailed"):
        require(TATOEBA / f"{name}.tsv.bz2", "fetch.py")

    records = select_records(list(read_jsonl(LEXICON)), args)
    ijekavian = _read_words(IJEKAVIAN_FORMS)
    sentences = read_serbian(ijekavian)
    attach_translations(sentences)
    sentences = {key: s for key, s in sentences.items() if s.ru or s.en}
    index = word_index(sentences.values())
    wiktionary = wiktionary_examples(ijekavian)

    output = [lemma_examples(record, index, wiktionary) for record in records]
    write_jsonl(EXAMPLES, output)
    report(output)


def select_records(records: list[dict], args) -> list[dict]:
    if args.all:
        return records
    if args.words:
        keys = _selected_keys(require(CURATED / "words.tsv", "the selection step"))
        return [record for record in records if record["key"] in keys]
    keys = _selected_keys(CURATED / "words.tsv")
    return [record for record in records if record["freq"] or record["key"] in keys]


def _selected_keys(path: Path) -> set[str]:
    if not path.exists():
        return set()
    return {row["lexicon"] for row in read_tsv(path) if row.get("lexicon")}


# --- Tatoeba ---------------------------------------------------------------------


def _rows(name: str):
    for line in open_text(TATOEBA / f"{name}.tsv.bz2"):
        yield line.rstrip("\n").split("\t")


def read_serbian(ijekavian: set[str]) -> dict[str, Sentence]:
    """Serbian sentences of at most MAX_WORDS words, by Latin text.

    Tatoeba often has a sentence twice, in Latin and in Cyrillic; the copies
    are merged, the Latin original is preferred.
    """
    sentences: dict[str, Sentence] = {}
    for parts in _rows("srp_sentences_detailed"):
        if len(parts) < 4:
            continue
        sentence_id, text, author = int(parts[0]), parts[2].strip(), parts[3]
        script = "cyrillic" if has_cyrillic(text) else "latin"
        latin = to_latin(text) if script == "cyrillic" else text
        words = _WORD.findall(latin.lower())
        if not words or len(words) > MAX_WORDS or not _is_clean(latin, words, ijekavian):
            continue
        key = " ".join(latin.split())
        sentence = sentences.get(key)
        if sentence is None or (sentence.script == "cyrillic" and script == "latin"):
            ids = sentence.ids if sentence else []
            sentence = Sentence(sentence_id, key, author, script, words, ids)
            sentences[key] = sentence
        sentence.ids.append(sentence_id)
    log(f"tatoeba: {len(sentences)} short Ekavian Serbian sentences")
    return sentences


def _is_clean(latin: str, words: list[str], ijekavian: set[str]) -> bool:
    if has_cyrillic(latin) or not all(is_serbian_latin(word) for word in words):
        return False
    return not any(word in ijekavian for word in words)


def attach_translations(sentences: dict[str, Sentence]) -> None:
    by_id = {sentence_id: s for s in sentences.values() for sentence_id in s.ids}
    for lang in ("rus", "eng"):
        links: dict[int, list[Sentence]] = defaultdict(list)
        for parts in _rows(f"srp-{lang}_links"):
            if len(parts) >= 2 and int(parts[0]) in by_id:
                links[int(parts[1])].append(by_id[int(parts[0])])
        for parts in _rows(f"{lang}_sentences_detailed"):
            if len(parts) < 4 or int(parts[0]) not in links:
                continue
            translation = {"id": int(parts[0]), "text": parts[2].strip(), "author": parts[3]}
            for sentence in links[int(parts[0])]:
                target = sentence.ru if lang == "rus" else sentence.en
                if translation["id"] not in {item["id"] for item in target}:
                    target.append(translation)


def word_index(sentences) -> dict[str, list[Sentence]]:
    index: dict[str, list[Sentence]] = defaultdict(list)
    for sentence in sentences:
        for word in set(sentence.words):
            index[word].append(sentence)
    return index


# --- Per lemma -------------------------------------------------------------------


def lemma_examples(record: dict, index, wiktionary) -> dict:
    forms = set(record["inflections"])
    found: dict[int, Sentence] = {}
    for form in forms:
        for sentence in index.get(form.split()[0], []):
            if matches(sentence.words, form):
                found[sentence.id] = sentence
    ranked = sorted(found.values(), key=_preference)[:MAX_EXAMPLES]
    return {
        "key": record["key"],
        "lemma": record["lemma"],
        "freq": record["freq"],
        "tatoeba": [_tatoeba_json(sentence, forms) for sentence in ranked],
        "wiktionary": wiktionary.get((record["lemma"], record["pos"] or "phrase"), [])[:MAX_EXAMPLES],
    }


def _preference(sentence: Sentence):
    """Russian translation first, then Latin originals, shorter first."""
    return (not sentence.ru, sentence.script != "latin", len(sentence.words), sentence.id)


def _tatoeba_json(sentence: Sentence, forms: set[str]) -> dict:
    return {
        "id": sentence.id,
        "serbian": sentence.text,
        "author": sentence.author,
        "script": sentence.script,
        "copies": [other for other in sentence.ids if other != sentence.id],
        "match": sorted(form for form in forms if matches(sentence.words, form)),
        "words": len(sentence.words),
        "ru": sentence.ru[:3],
        "en": sentence.en[:3],
    }


def matches(words: list[str], form: str) -> bool:
    """Whether a sentence of [words] holds [form]; the words of a phrase
    (`koliko dugo`) in their order."""
    if " " not in form:
        return form in words
    return f" {form} " in f" {' '.join(words)} "


def wiktionary_examples(ijekavian: set[str]) -> dict[tuple[str, str], list[dict]]:
    found: dict[tuple[str, str], list[dict]] = defaultdict(list)
    if not WIKTIONARY_EXAMPLES.exists():
        return found
    for example in read_jsonl(WIKTIONARY_EXAMPLES):
        words = _WORD.findall(example["serbian"].lower())
        if words and len(words) <= MAX_WORDS and _is_clean(example["serbian"], words, ijekavian):
            found[(example["lemma"], example["pos"])].append(example)
    return found


def report(output: list[dict]) -> None:
    """Counts per lexicon record, and per lemma for the most frequent ones."""

    def has_ru(item) -> bool:
        return any(sentence["ru"] for sentence in item["tatoeba"])

    def count(predicate, items=output) -> int:
        return sum(1 for item in items if predicate(item))

    log(f"{EXAMPLES.relative_to(WORK.parents[1])}: {len(output)} records")
    log(f"  with a Tatoeba sentence: {count(lambda i: i['tatoeba'])}")
    log(f"  with a Russian translation: {count(has_ru)}")
    log(f"  with English only: {count(lambda i: i['tatoeba'] and not has_ru(i))}")
    log(f"  with a Wiktionary example: {count(lambda i: i['wiktionary'])}")
    by_rank: dict[int, list[dict]] = defaultdict(list)
    for item in output:
        if item["freq"]:
            by_rank[item["freq"]].append(item)
    for size in (1000, 2000, 3000):
        top = [group for rank, group in by_rank.items() if rank <= size]
        ru = sum(1 for group in top if any(has_ru(i) for i in group))
        any_tatoeba = sum(1 for group in top if any(i["tatoeba"] for i in group))
        log(f"  top {size} lemmas: {ru} with Russian, {any_tatoeba - ru} English only, "
            f"{len(top) - any_tatoeba} without a Tatoeba sentence")  # fmt: skip


def _read_words(path: Path) -> set[str]:
    if not path.exists():
        return set()
    return {line.strip() for line in path.read_text(encoding="utf-8").splitlines() if line.strip()}


if __name__ == "__main__":
    main()

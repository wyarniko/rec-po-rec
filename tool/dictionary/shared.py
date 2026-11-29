"""Paths, script conversion, stress and file helpers shared by the pipeline.

Every step of the dictionary pipeline imports this module. Nothing here
writes Serbian text: the helpers only convert, compare and locate what the
sources already contain.
"""

from __future__ import annotations

import bz2
import csv
import gzip
import json
import os
import sys
import unicodedata
from contextlib import contextmanager
from pathlib import Path
from typing import IO, Iterable, Iterator

REPO = Path(__file__).resolve().parents[2]
SOURCES = REPO / "build" / "dictionary-sources"
WORK = REPO / "build" / "dictionary-work"
CURATED = REPO / "dictionary" / "curated"
ASSET = REPO / "assets" / "dictionary" / "dictionary.json"

LEXICON = WORK / "lexicon.jsonl"
WIKTIONARY_EXAMPLES = WORK / "wiktionary-examples.jsonl"

USER_AGENT = "rec-po-rec-dictionary-build/0.1 (open-source vocabulary app)"

# Serbian Cyrillic to Latin, the reverse of lib/domain/script/transliterator.dart.
_CYRILLIC = {
    "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "ђ": "đ", "е": "e",
    "ж": "ž", "з": "z", "и": "i", "ј": "j", "к": "k", "л": "l", "љ": "lj",
    "м": "m", "н": "n", "њ": "nj", "о": "o", "п": "p", "р": "r", "с": "s",
    "т": "t", "ћ": "ć", "у": "u", "ф": "f", "х": "h", "ц": "c", "ч": "č",
    "џ": "dž", "ш": "š",
}  # fmt: skip

LATIN_LETTERS = set("abcčćdđefghijklmnoprsštuvzž")
SERBIAN_CYRILLIC = set(_CYRILLIC)
VOWELS = set("aeiou")

# Combining marks of the dictionary accentuation. The four tone marks give
# the stressed syllable; macron and tilde mark length only.
_TONE_MARKS = {"̀", "́", "̏", "̑", "̂"}
_LENGTH_MARKS = {"̄", "̃", "̆"}
_ACCENT_BASES = set("aeiourAEIOUR")


def to_latin(text: str) -> str:
    """Serbian Cyrillic to Latin; other characters are kept as they are.

    Upper-case `Љ`, `Њ`, `Џ` become `Lj`, `Nj`, `Dž`, or `LJ`, `NJ`, `DŽ`
    inside an all-caps word, like the app's transliterator.
    """
    out = []
    for index, char in enumerate(text):
        latin = _CYRILLIC.get(char.lower())
        if latin is None:
            out.append(char)
        elif char.islower():
            out.append(latin)
        elif _all_caps_at(text, index):
            out.append(latin.upper())
        else:
            out.append(latin[0].upper() + latin[1:])
    return "".join(out)


def _all_caps_at(text: str, index: int) -> bool:
    following = text[index + 1] if index + 1 < len(text) else ""
    if following.isalpha():
        return following.isupper()
    return index > 0 and text[index - 1].isupper()


def has_cyrillic(text: str) -> bool:
    return any("Ѐ" <= char <= "ӿ" for char in text)


def is_serbian_latin(text: str, extra: str = "") -> bool:
    """Whether [text] holds only letters of the Serbian Latin alphabet.

    Case is ignored; [extra] lists other allowed characters (space, hyphen).
    """
    return bool(text) and all(
        char in LATIN_LETTERS or char in extra for char in text.lower()
    )


def is_serbian_cyrillic(text: str, extra: str = "") -> bool:
    return bool(text) and all(
        char in SERBIAN_CYRILLIC or char in extra for char in text.lower()
    )


def nfc(text: str) -> str:
    return unicodedata.normalize("NFC", text)


def strip_accents(accented: str) -> tuple[str, list[int]]:
    """Removes accentuation marks from a Latin headword.

    Returns the plain word and the indices (in the plain word) of the
    letters that carry a tone mark: the stressed vowel or syllabic `r`.
    Letters of the alphabet that look accented (`ć`, `č`, `š`, `ž`) keep
    their marks.
    """
    plain: list[str] = []
    stressed: list[int] = []
    for char in nfc(accented):
        base, marks = _split_accent(char)
        if base is None:
            if marks & _TONE_MARKS and plain and plain[-1] in _ACCENT_BASES:
                _add_once(stressed, len(plain) - 1)
            continue
        plain.append(base)
        if marks & _TONE_MARKS:
            _add_once(stressed, len(plain) - 1)
    return nfc("".join(plain)), stressed


def _add_once(indices: list[int], index: int) -> None:
    if index not in indices:
        indices.append(index)


def _split_accent(char: str) -> tuple[str | None, set[str]]:
    """A character as (base letter, accent marks); base is None for a lone
    combining mark."""
    if unicodedata.combining(char):
        return None, {char}
    decomposed = unicodedata.normalize("NFD", char)
    base, marks = decomposed[0], set(decomposed[1:])
    if base in _ACCENT_BASES and marks and marks <= _TONE_MARKS | _LENGTH_MARKS:
        return base, marks
    return char, set()


def latin_plain(text: str) -> str:
    """[text] in Latin script without accent marks, as a dictionary would
    print it: Cyrillic is transliterated, tone and length marks dropped."""
    decomposed = unicodedata.normalize("NFD", text.strip())
    plain, _ = strip_accents(to_latin(decomposed))
    return plain


def stress_index(accented: str, plain: str) -> int | None:
    """Index of the stressed letter of [plain], read from the accented
    headword; None when the headword does not match or is ambiguous."""
    stripped, stressed = strip_accents(accented)
    if stripped.lower() != plain.lower() or len(stressed) != 1:
        return None
    index = stressed[0]
    letter = plain[index].lower()
    if letter in VOWELS or (letter == "r" and is_syllabic_r(plain, index)):
        return index
    return None


def is_syllabic_r(word: str, index: int) -> bool:
    """`r` is a syllable of its own when no vowel stands next to it."""
    before = word[index - 1].lower() if index > 0 else ""
    after = word[index + 1].lower() if index + 1 < len(word) else ""
    return before not in VOWELS and after not in VOWELS


def open_text(path: Path) -> Iterator[str]:
    """Lines of a text file, transparently decompressing `.gz` and `.bz2`."""
    if path.suffix == ".gz":
        handle = gzip.open(path, "rt", encoding="utf-8")
    elif path.suffix == ".bz2":
        handle = bz2.open(path, "rt", encoding="utf-8")
    else:
        handle = open(path, encoding="utf-8")
    with handle:
        yield from handle


def read_jsonl(path: Path) -> Iterator[dict]:
    for line in open_text(path):
        if line.strip():
            yield json.loads(line)


@contextmanager
def replacing(path: Path) -> Iterator[IO[str]]:
    """Writes [path] through a `.part` file that replaces it at the end, so
    that a reader never sees a half-written file."""
    path.parent.mkdir(parents=True, exist_ok=True)
    part = path.with_name(path.name + ".part")
    try:
        with open(part, "w", encoding="utf-8", newline="") as out:
            yield out
        os.replace(part, path)
    finally:
        part.unlink(missing_ok=True)


def write_text(path: Path, text: str) -> None:
    with replacing(path) as out:
        out.write(text)


def write_jsonl(path: Path, records: Iterable[dict]) -> int:
    count = 0
    with replacing(path) as out:
        for record in records:
            out.write(json.dumps(record, ensure_ascii=False) + "\n")
            count += 1
    return count


def read_tsv(path: Path) -> list[dict[str, str]]:
    """Rows of a curated TSV file with a header line.

    Lines starting with `#` and empty lines are skipped; cells are stripped.
    """
    with open(path, encoding="utf-8", newline="") as handle:
        lines = [
            line for line in handle if line.strip() and not line.startswith("#")
        ]
    reader = csv.DictReader(lines, delimiter="\t", quoting=csv.QUOTE_NONE)
    return [
        {key.strip(): (value or "").strip() for key, value in row.items() if key}
        for row in reader
    ]


def write_tsv(path: Path, header: list[str], rows: Iterable[list]) -> int:
    count = 0
    with replacing(path) as out:
        out.write("\t".join(header) + "\n")
        for row in rows:
            cells = ["" if cell is None else str(cell) for cell in row]
            out.write("\t".join(_tsv_cell(cell) for cell in cells) + "\n")
            count += 1
    return count


def _tsv_cell(cell: str) -> str:
    return cell.replace("\t", " ").replace("\n", " ").replace("\r", " ")


def require(path: Path, step: str) -> Path:
    """Exits with a hint when an input of the pipeline is missing."""
    if not path.exists():
        sys.exit(f"{path.relative_to(REPO)} is missing: run {step} first")
    return path


def log(message: str) -> None:
    print(message, file=sys.stderr, flush=True)

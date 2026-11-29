#!/usr/bin/env python3
"""Step 1: download the dictionary sources into build/dictionary-sources/.

    python3 tool/dictionary/fetch.py            # download what is missing
    python3 tool/dictionary/fetch.py --force    # download everything again
    python3 tool/dictionary/fetch.py --only tatoeba-srp srlex

A file that is already on disk is not downloaded again. Downloads go to a
`.part` file first, so an interrupted run never leaves a truncated source.
`manifest.json` next to the files records the URL, size, SHA-256, date and
licence of each source.
"""

from __future__ import annotations

import argparse
import datetime
import gzip
import hashlib
import json
import sys
import time
import urllib.error
import urllib.request
from dataclasses import dataclass
from pathlib import Path
from typing import Callable

sys.path.insert(0, str(Path(__file__).resolve().parent))

from shared import SOURCES, USER_AGENT, log  # noqa: E402

KAIKKI = "https://kaikki.org"
TATOEBA = "https://downloads.tatoeba.org/exports/per_language"
RU_SERBIAN = "%D0%A1%D0%B5%D1%80%D0%B1%D1%81%D0%BA%D0%B8%D0%B9"  # Сербский

WIKTIONARY_LICENCE = "CC BY-SA 4.0 / GFDL (Wiktionary), extracted by kaikki.org"
TATOEBA_LICENCE = "CC BY 2.0 FR (Tatoeba); authors in the username column"


def _top_level_lang(code: str) -> Callable[[str], bool]:
    """Keeps JSONL lines whose entry (not a nested translation) is in [code]."""
    marker = f'"lang_code": "{code}"'

    def keep(line: str) -> bool:
        return marker in line and json.loads(line).get("lang_code") == code

    return keep


def _has_serbian_translation(line: str) -> bool:
    """A Russian entry whose translation table lists a Serbian word."""
    if '"lang_code": "sr"' not in line:
        return False
    entry = json.loads(line)
    if entry.get("lang_code") != "ru":
        return False
    translations = entry.get("translations", [])
    for sense in entry.get("senses", []):
        translations = translations + sense.get("translations", [])
    return any(item.get("lang_code") == "sr" for item in translations)


@dataclass(frozen=True)
class Source:
    name: str
    url: str
    path: str
    licence: str
    note: str = ""
    keep: Callable[[str], bool] | None = None
    """Line filter: the file keeps only the lines it accepts."""
    gunzip: bool = False
    fallback: "Source | None" = None


SOURCE_LIST = [
    Source(
        name="wiktionary-en",
        url=f"{KAIKKI}/dictionary/Serbo-Croatian/"
        "kaikki.org-dictionary-SerboCroatian.jsonl",
        path="kaikki/en-wiktionary-sh.jsonl",
        licence=WIKTIONARY_LICENCE,
        note="English Wiktionary, Serbo-Croatian entries: forms, accents, "
        "aspect, English glosses.",
        fallback=Source(
            name="wiktionary-en",
            url=f"{KAIKKI}/dictionary/raw-wiktextract-data.jsonl.gz",
            path="kaikki/en-wiktionary-sh.jsonl",
            licence=WIKTIONARY_LICENCE,
            note="Raw English Wiktionary extraction filtered to Serbo-Croatian "
            "(the per-language file was removed).",
            keep=_top_level_lang("sh"),
            gunzip=True,
        ),
    ),
    Source(
        name="wiktionary-ru",
        url=f"{KAIKKI}/ruwiktionary/{RU_SERBIAN}/"
        f"kaikki.org-dictionary-{RU_SERBIAN}.jsonl",
        path="kaikki/ru-wiktionary-sr.jsonl",
        licence=WIKTIONARY_LICENCE,
        note="Russian Wiktionary, Serbian entries: Russian meanings.",
    ),
    Source(
        name="wiktionary-ru-translations",
        url=f"{KAIKKI}/dictionary/downloads/ru/ru-extract.jsonl.gz",
        path="kaikki/ru-wiktionary-ru-with-sr.jsonl",
        licence=WIKTIONARY_LICENCE,
        note="Russian Wiktionary, Russian entries whose translation table "
        "lists a Serbian word. Filtered while downloading the raw extraction "
        "(295 MB gzip): the per-language file has no translation tables.",
        keep=_has_serbian_translation,
        gunzip=True,
    ),
    Source(
        name="tatoeba-srp",
        url=f"{TATOEBA}/srp/srp_sentences_detailed.tsv.bz2",
        path="tatoeba/srp_sentences_detailed.tsv.bz2",
        licence=TATOEBA_LICENCE,
        note="Serbian sentences: id, lang, text, username, added, modified.",
    ),
    Source(
        name="tatoeba-srp-rus",
        url=f"{TATOEBA}/srp/srp-rus_links.tsv.bz2",
        path="tatoeba/srp-rus_links.tsv.bz2",
        licence=TATOEBA_LICENCE,
        note="Direct translation links Serbian → Russian.",
    ),
    Source(
        name="tatoeba-srp-eng",
        url=f"{TATOEBA}/srp/srp-eng_links.tsv.bz2",
        path="tatoeba/srp-eng_links.tsv.bz2",
        licence=TATOEBA_LICENCE,
        note="Direct translation links Serbian → English.",
    ),
    Source(
        name="tatoeba-rus",
        url=f"{TATOEBA}/rus/rus_sentences_detailed.tsv.bz2",
        path="tatoeba/rus_sentences_detailed.tsv.bz2",
        licence=TATOEBA_LICENCE,
        note="Russian sentences with authors.",
    ),
    Source(
        name="tatoeba-eng",
        url=f"{TATOEBA}/eng/eng_sentences_detailed.tsv.bz2",
        path="tatoeba/eng_sentences_detailed.tsv.bz2",
        licence=TATOEBA_LICENCE,
        note="English sentences with authors.",
    ),
    Source(
        name="frequency",
        url="https://raw.githubusercontent.com/hermitdave/FrequencyWords/"
        "master/content/2018/sr/sr_50k.txt",
        path="frequency/sr_50k.txt",
        licence="CC BY-SA 4.0 (content of hermitdave/FrequencyWords; "
        "code MIT), counted on OpenSubtitles 2018",
        note="50 000 most frequent word forms of Serbian subtitles.",
    ),
    Source(
        name="srlex",
        url="https://www.clarin.si/repository/xmlui/bitstream/handle/"
        "11356/1233/srLex_v1.3.gz?sequence=3&isAllowed=y",
        path="srlex/srLex_v1.3.gz",
        licence="CC BY-SA 4.0 (srLex 1.3, CLARIN.SI, hdl.handle.net/11356/1233)",
        note="Inflectional lexicon: form, lemma, MSD, features, UPOS, UD "
        "features, frequency, per-million frequency (54 MB gzip).",
    ),
    Source(
        name="wikivoyage",
        url="https://en.wikivoyage.org/w/index.php?"
        "title=Serbian_phrasebook&action=raw",
        path="wikivoyage/Serbian_phrasebook.wikitext",
        licence="CC BY-SA 4.0 (Wikivoyage)",
        note="English Wikivoyage Serbian phrasebook, wikitext.",
    ),
]


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--force", action="store_true", help="download again")
    parser.add_argument("--only", nargs="*", help="source names to fetch")
    args = parser.parse_args()

    names = {source.name for source in SOURCE_LIST}
    unknown = set(args.only or []) - names
    if unknown:
        sys.exit(f"unknown sources: {', '.join(sorted(unknown))}; "
                 f"known: {', '.join(sorted(names))}")

    manifest = _read_manifest()
    for source in SOURCE_LIST:
        if args.only and source.name not in args.only:
            continue
        entry = fetch(source, force=args.force)
        if entry:
            manifest[source.name] = entry
    _write_manifest(manifest)


def fetch(source: Source, force: bool) -> dict | None:
    target = SOURCES / source.path
    if target.exists() and target.stat().st_size and not force:
        log(f"cached  {source.path}")
        return None
    try:
        return _download(source, target)
    except urllib.error.HTTPError as error:
        if error.code == 404 and source.fallback:
            log(f"{source.url} is gone (404), using the fallback")
            return _download(source.fallback, target)
        raise


def _download(source: Source, target: Path) -> dict:
    target.parent.mkdir(parents=True, exist_ok=True)
    partial = target.with_name(target.name + ".part")
    log(f"fetch   {source.path} <- {source.url}")
    started = time.monotonic()
    request = urllib.request.Request(source.url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=120) as response:
        if source.keep:
            _copy_filtered(response, partial, source)
        else:
            _copy(response, partial)
    partial.replace(target)
    size = target.stat().st_size
    log(f"        {size / 1e6:.1f} MB in {time.monotonic() - started:.0f} s")
    return {
        "url": source.url,
        "path": source.path,
        "bytes": size,
        "sha256": _sha256(target),
        "fetched": datetime.date.today().isoformat(),
        "licence": source.licence,
        "note": source.note,
    }


def _copy(response, partial: Path) -> None:
    total = int(response.headers.get("Content-Length") or 0)
    done = 0
    next_report = 50_000_000
    with open(partial, "wb") as out:
        while chunk := response.read(1 << 20):
            out.write(chunk)
            done += len(chunk)
            if done >= next_report:
                _progress(done, total)
                next_report += 50_000_000


def _copy_filtered(response, partial: Path, source: Source) -> None:
    stream = gzip.GzipFile(fileobj=response) if source.gunzip else response
    kept = read = 0
    with open(partial, "w", encoding="utf-8") as out:
        for raw in stream:
            read += 1
            line = raw.decode("utf-8")
            if source.keep(line):
                out.write(line if line.endswith("\n") else line + "\n")
                kept += 1
            if read % 200_000 == 0:
                log(f"        {read} lines read, {kept} kept")
    log(f"        {read} lines read, {kept} kept")


def _progress(done: int, total: int) -> None:
    share = f" of {total / 1e6:.0f}" if total else ""
    log(f"        {done / 1e6:.0f}{share} MB")


def _sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        while chunk := handle.read(1 << 20):
            digest.update(chunk)
    return digest.hexdigest()


def _manifest_path() -> Path:
    return SOURCES / "manifest.json"


def _read_manifest() -> dict:
    path = _manifest_path()
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def _write_manifest(manifest: dict) -> None:
    SOURCES.mkdir(parents=True, exist_ok=True)
    _manifest_path().write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )


if __name__ == "__main__":
    main()

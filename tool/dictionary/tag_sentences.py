#!/usr/bin/env python3
"""Step 4b: tag the Tatoeba sentences with lemma and grammar (CLASSLA).

    python3 -m venv build/classla-venv
    build/classla-venv/bin/pip install classla==2.2.3
    build/classla-venv/bin/python tool/dictionary/tag_sentences.py

Writes build/dictionary-work/sentence-tags.jsonl: for each short Ekavian
Tatoeba sentence with a Russian or English translation (the sentences of
examples.py), its words with the lemma and the grammar features the CLASSLA
tagger gives them in context. form_sentences.py uses them to tell `je` of
`biti` from `je` of `ona`, and the case of `kuće` in `kod kuće`.

The tagger only reads the sentences: it writes no Serbian text. It is the one
step of the pipeline outside the standard library, so it runs in its own
virtual environment; its models (CLASSLA, CC BY-SA 4.0) are downloaded on the
first run into ~/classla_resources. Sentences tagged before are not tagged
again unless --force is given.
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from examples import (  # noqa: E402
    IJEKAVIAN_FORMS,
    TATOEBA,
    _read_words,
    attach_translations,
    read_serbian,
)
from shared import LEXICON, WORK, log, read_jsonl, require, write_jsonl  # noqa: E402

TAGS = WORK / "sentence-tags.jsonl"
_TOKEN = re.compile(r"[^\W_]+|[^\w\s]")
BATCH = 2000


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--force", action="store_true", help="tag every sentence again")
    args = parser.parse_args()
    require(LEXICON, "extract.py")
    require(TATOEBA / "srp_sentences_detailed.tsv.bz2", "fetch.py")
    try:
        import classla
    except ImportError:
        sys.exit("classla is missing: run this step in its virtual environment "
                 "(see the top of tool/dictionary/tag_sentences.py)")  # fmt: skip

    sentences = read_serbian(_read_words(IJEKAVIAN_FORMS))
    attach_translations(sentences)
    texts = sorted(text for text, sentence in sentences.items() if sentence.ru or sentence.en)
    known = {} if args.force or not TAGS.exists() else {r["text"]: r for r in read_jsonl(TAGS)}
    missing = [text for text in texts if text not in known]
    log(f"tag: {len(texts)} sentences, {len(missing)} to tag")
    if missing:
        classla.download("sr", type="standard", logging_level="WARN")
        nlp = classla.Pipeline(
            "sr", processors="tokenize,pos,lemma", tokenize_pretokenized=True, logging_level="WARN"
        )
        for start in range(0, len(missing), BATCH):
            for text, tokens in zip(missing[start:start + BATCH], _tag(nlp, missing[start:start + BATCH])):
                known[text] = {"text": text, "tokens": tokens}
            log(f"  {min(start + BATCH, len(missing))} of {len(missing)}")
    count = write_jsonl(TAGS, (known[text] for text in texts))
    log(f"{TAGS.relative_to(WORK.parents[1])}: {count} sentences")


def tokens(text: str) -> list[str]:
    """Words and punctuation marks of [text], in order."""
    return _TOKEN.findall(text)


def _tag(nlp, texts: list[str]) -> list[list[list[str]]]:
    """Words of each text: [text, lemma, upos, xpos, feats]. The texts are
    tokenized here, so that each stays one sentence for the tagger."""
    document = nlp([tokens(text) for text in texts])
    if len(document.sentences) != len(texts):
        sys.exit(f"tagger returned {len(document.sentences)} sentences for {len(texts)} texts")
    return [
        [[w.text, w.lemma, w.upos, w.xpos, w.feats or ""] for w in sentence.words]
        for sentence in document.sentences
    ]


if __name__ == "__main__":
    main()

"""build.py on a small curated set with a hand-made lexicon.

The words are the ones named in the project docs; their forms here are
artificial letter strings, not Serbian.
"""

import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from build import BuildError, build, encode  # noqa: E402

CATEGORIES = "id\ttitle\tsort_order\tgroup\nfirst-words\tПервые слова\t10\t\nbasic-verbs\tГлаголы\t20\t\n"
WORDS_HEADER = "id\tserbian\tlexicon\tcategories\tpair\tfalse_friend\timage\timage_source\ttext_source\tnote\n"
WORDS = WORDS_HEADER + (
    "voda\tvoda\tvoda\tfirst-words\t\t\t\t\t\t\n"
    "pisati\tpisati\tpisati\tbasic-verbs\tnapisati\t\t\t\t\t\n"
    "napisati\tnapisati\tnapisati\tbasic-verbs\tpisati\t\t\t\t\t\n"
    "dobar-dan\tDobar dan\t\tfirst-words\t\t\t\t\tWikivoyage: Serbian phrasebook\t\n"
)
TRANSLATIONS = (
    "id\ttranslation\tevidence\tunverified\tnote\n"
    "voda\tвода\tru.wiktionary: вода; en.wiktionary: water\t\t\n"
    "pisati\tписать\tru.wiktionary: писати\t\t\n"
    "napisati\tнаписать\tru.wiktionary: написати; en.wiktionary: to write\t\t\n"
    "dobar-dan\tДобрый день\ten.wiktionary: good day\tno\tчастое приветствие\n"
)
EXAMPLES = (
    "id\tserbian\trussian\tserbian_source\trussian_source\tnote\n"
    "voda\tAbc voda.\tАбв вода.\tTatoeba #1 (someone)\tTatoeba #2 (someone else)\t\n"
)
NOUN_TABLE = [{"title": "Падежи", "columns": ["ед. ч."],
               "rows": [{"label": "родительный", "values": ["abe"]},
                        {"label": "винительный", "values": ["abu, voda"]}]}]  # fmt: skip
FORM_SENTENCES = "id\tform\tcells\tserbian\trussian\tserbian_source\trussian_source\tnote\n" + (
    "voda\tabu\tПадежи: винительный, ед. ч.\tAbu abc.\tАбу абв.\tTatoeba #3 (someone)\tTatoeba #4 (someone else)\t\n"
)
LEXICON = [
    {"key": "voda", "lemma": "voda", "pos": "noun", "gender": "feminine", "aspect": None,
     "firstPerson": None, "stress": 1, "accented": "vòda", "forms": NOUN_TABLE,
     "inflections": ["voda", "abe", "abu"], "sources": {"entry": "en.wiktionary: voda", "forms": "en.wiktionary"}},
    {"key": "pisati", "lemma": "pisati", "pos": "verb", "gender": None, "aspect": "imperfective",
     "firstPerson": "abem", "stress": None, "accented": None, "forms": [],
     "inflections": ["pisati"], "sources": {}},
    {"key": "napisati", "lemma": "napisati", "pos": "verb", "gender": None, "aspect": "perfective",
     "firstPerson": None, "stress": 3, "accented": "napísati", "forms": [],
     "inflections": ["napisati"], "sources": {}},
]  # fmt: skip


class BuildTest(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.root = Path(self.directory.name)
        self.files = {
            "categories.tsv": CATEGORIES, "words.tsv": WORDS,
            "translations.tsv": TRANSLATIONS, "examples.tsv": EXAMPLES,
        }  # fmt: skip
        self.lexicon = LEXICON

    def tearDown(self):
        self.directory.cleanup()

    def run_build(self, current=None, allow_removed=False, selection_only=False):
        curated = self.root / "curated"
        curated.mkdir(exist_ok=True)
        for name, text in self.files.items():
            (curated / name).write_text(text, encoding="utf-8")
        lexicon = self.root / "lexicon.jsonl"
        lexicon.write_text(
            "".join(json.dumps(record, ensure_ascii=False) + "\n" for record in self.lexicon),
            encoding="utf-8",
        )
        return build(curated, lexicon, current, allow_removed, selection_only=selection_only)

    def problems(self, **kwargs):
        with self.assertRaises(BuildError) as raised:
            self.run_build(**kwargs)
        return "\n".join(raised.exception.problems)

    def test_builds_words_in_the_asset_format(self):
        dictionary = self.run_build()
        voda, pisati, napisati, phrase = dictionary["words"]

        self.assertEqual(dictionary["version"], 1)
        self.assertEqual(dictionary["categories"][0], {
            "id": "first-words", "title": "Первые слова", "sortOrder": 10, "group": None,
        })  # fmt: skip
        self.assertEqual(list(voda), [
            "id", "serbian", "translation", "rank", "pos", "gender", "aspect", "pair",
            "firstPerson", "stress", "forms", "examples", "formSentences", "image", "falseFriend",
            "unverified", "categories", "sources",
        ])  # fmt: skip
        self.assertEqual((voda["pos"], voda["gender"], voda["stress"]), ("noun", "feminine", 1))
        self.assertEqual(voda["forms"], NOUN_TABLE)
        self.assertEqual(voda["examples"], [{"serbian": "Abc voda.", "russian": "Абв вода."}])
        self.assertEqual(list(voda["sources"]), ["translation", "forms", "stress", "examples"])
        self.assertEqual(voda["sources"]["stress"], "en.wiktionary: vòda")
        self.assertFalse(voda["unverified"])
        self.assertEqual([w["rank"] for w in dictionary["words"]], [1, 2, 3, 4])
        self.assertEqual((pisati["aspect"], pisati["pair"], pisati["firstPerson"]),
                         ("imperfective", "napisati", "abem"))  # fmt: skip
        self.assertTrue(pisati["unverified"], "one piece of evidence")
        self.assertEqual(napisati["pair"], "pisati")
        self.assertEqual((phrase["serbian"], phrase["pos"]), ("Dobar dan", None))
        self.assertFalse(phrase["unverified"], "set explicitly")
        self.assertEqual(phrase["sources"], {
            "translation": "en.wiktionary: good day", "text": "Wikivoyage: Serbian phrasebook",
        })  # fmt: skip

    def test_version_goes_up_only_when_the_content_changes(self):
        first = json.loads(encode(self.run_build()))
        first["version"] = 7
        self.assertEqual(self.run_build(current=first)["version"], 7)
        self.files["translations.tsv"] = TRANSLATIONS.replace("вода\t", "водичка\t")
        self.assertEqual(self.run_build(current=first)["version"], 8)

    def test_adds_form_sentences_with_their_cells(self):
        self.files["form-sentences-part1.tsv"] = FORM_SENTENCES + (
            "voda\tabe\tПадежи: родительный, ед. ч.\tAbc abe.\tАбв.\tTatoeba #5 (someone)"
            "\tClaude, from English Tatoeba #6 (someone else)\t\n"
        )
        voda = self.run_build()["words"][0]

        self.assertEqual(voda["formSentences"], [
            {"form": "abe", "cells": [[0, 0, 0]], "serbian": "Abc abe.", "russian": "Абв."},
            {"form": "abu", "cells": [[0, 1, 0]], "serbian": "Abu abc.", "russian": "Абу абв."},
        ], "in the order of the table")  # fmt: skip
        self.assertEqual(voda["sources"]["formSentences"],
                         "Tatoeba #5 (someone), перевод: Claude, from English Tatoeba #6 (someone else) | "
                         "Tatoeba #3 (someone), перевод: Tatoeba #4 (someone else)")  # fmt: skip
        self.assertEqual(self.run_build()["words"][1]["formSentences"], [])

    def test_checks_form_sentences(self):
        rows = [
            "voda\tvoda\tПадежи: винительный, ед. ч.\tAbc voda.\tАбв.\tTatoeba #1 (a)\tTatoeba #2 (b)\t",
            "voda\tabu\tПадежи: родительный, ед. ч.\tAbc abu.\tАбв.\tTatoeba #1 (a)\tTatoeba #2 (b)\t",
            "voda\tabu\tПадежи: винительный, ед. ч.\tAbu abu.\tАбв.\tTatoeba #1 (a)\tTatoeba #2 (b)\t",
            "voda\tabe\tПадежи: родительный, ед. ч.\tAbc abe.\t\tsomewhere\t\t",
            "pisati\tabu\tПадежи: винительный, ед. ч.\tAbu.\tАбв.\tTatoeba #1 (a)\tTatoeba #2 (b)\t",
        ]
        self.files["form-sentences.tsv"] = FORM_SENTENCES + "\n".join(rows) + "\n"
        problems = self.problems()

        self.assertIn("'voda' is not a form of the word's tables (or is the dictionary form)", problems)
        self.assertIn("cells ['Падежи: родительный, ед. ч.'] are not cells of 'abu'", problems)
        self.assertIn("must hold 'abu' once as a word", problems)
        self.assertIn("'Abc abe.' has no Russian translation", problems)
        self.assertIn("serbian_source must be 'Tatoeba #id (author)'", problems)
        self.assertIn("'Abc abe.': no russian_source", problems)
        self.assertIn("form sentence 'Abu.': 'abu' is not a form", problems)

    def test_limits_form_sentences(self):
        row = "voda\t{form}\tПадежи: {case}, ед. ч.\t{text}\tАбв.\tTatoeba #1 (a)\tTatoeba #2 (b)\t"
        rows = [row.format(form="abu", case="винительный", text=f"Abu {text}.")
                for text in ("abd", "abf", "abg", "abe")] + [
            row.format(form="abe", case="родительный", text="Abu abe."),
            row.format(form="abe", case="родительный", text="Abc abe."),
            row.format(form="abe", case="родительный", text="Abc abe."),
        ]  # fmt: skip
        self.files["form-sentences.tsv"] = FORM_SENTENCES.splitlines()[0] + "\n" + "\n".join(rows) + "\n"
        problems = self.problems()

        self.assertIn("word voda: more than 3 sentences for 'abu'", problems)
        self.assertIn("'Abu abe.' serves two forms, 'abu' and 'abe'", problems)
        self.assertIn("'Abc abe.' twice for 'abe'", problems)

    def test_refuses_without_selected_words(self):
        self.files["words.tsv"] = WORDS_HEADER
        self.assertIn("has no words", self.problems())

    def test_every_word_needs_a_translation(self):
        self.files["translations.tsv"] = TRANSLATIONS.replace("voda\tвода", "voda\t")
        self.assertIn("word voda: no translation", self.problems())

    def test_serbian_text_comes_from_the_lexicon_or_a_named_source(self):
        self.files["words.tsv"] = WORDS.replace("voda\tvoda\tvoda", "voda\tvodа\tvoda")
        self.assertIn("is not the lexicon lemma", self.problems())
        self.files["words.tsv"] = WORDS.replace("Wikivoyage: Serbian phrasebook", "")
        self.assertIn("no lexicon key and no text_source", self.problems())

    def test_unknown_category_and_repeated_id(self):
        self.files["words.tsv"] = WORDS.replace("voda\tfirst-words", "voda\tnone") + (
            "voda\tvoda\tvoda\tfirst-words\t\t\t\t\t\t\n"
        )
        problems = self.problems()
        self.assertIn("unknown category 'none'", problems)
        self.assertIn("repeated word ids: voda", problems)

    def test_a_pair_named_on_one_verb_is_completed_on_the_other(self):
        self.files["words.tsv"] = WORDS.replace("pisati\tbasic-verbs\tnapisati", "pisati\tbasic-verbs\t")
        _, pisati, napisati, _ = self.run_build()["words"]
        self.assertEqual((pisati["pair"], napisati["pair"]), ("napisati", "pisati"))

    def test_pairs_point_at_each_other(self):
        self.files["words.tsv"] = WORDS.replace("napisati\tbasic-verbs\tpisati", "napisati\tbasic-verbs\tvoda")
        problems = self.problems()
        self.assertIn("word pisati: pair napisati does not point back", problems)
        self.assertIn("word napisati: an aspect pair links two verbs", problems)

    def test_pairs_link_verbs_of_different_aspects(self):
        self.lexicon = LEXICON[:2] + [dict(LEXICON[2], aspect="imperfective")]
        self.assertIn("word pisati: pair napisati has the same aspect", self.problems())

    def test_examples(self):
        long_example = "voda\t" + " ".join(["voda"] * 9) + "\tАбв\tTatoeba #3 (someone)\tTatoeba #4 (x)\t\n"
        self.files["examples.tsv"] = EXAMPLES + long_example + (
            "voda\tAbc abc.\tАбв.\tsomewhere\tTatoeba #5 (x)\t\n"
        )
        problems = self.problems()
        self.assertIn("has more than 8 words", problems)
        self.assertIn("serbian_source must be", problems)
        self.assertIn("has no form of the word", problems)

    def test_a_form_of_several_words_stands_in_the_sentence_in_order(self):
        self.files["words.tsv"] = WORDS.replace(
            "dobar-dan\tDobar dan\t\tfirst-words\t\t\t\t\tWikivoyage: Serbian phrasebook",
            "dobar-dan\tDobar dan\tdobar-dan\tfirst-words\t\t\t\t\t",
        )
        self.lexicon = LEXICON + [{
            "key": "dobar-dan", "lemma": "Dobar dan", "pos": None, "gender": None, "aspect": None,
            "firstPerson": None, "stress": None, "accented": None, "forms": [],
            "inflections": ["dobar dan"], "sources": {},
        }]  # fmt: skip
        self.files["examples.tsv"] = EXAMPLES + (
            "dobar-dan\tDobar dan, abc.\tДобрый день, абв.\tTatoeba #6 (x)\tTatoeba #7 (y)\t\n"
        )
        self.assertEqual(len(self.run_build()["words"][3]["examples"]), 1)
        self.files["examples.tsv"] = EXAMPLES + (
            "dobar-dan\tDan, dobar abc.\tДень, добрый абв.\tTatoeba #6 (x)\tTatoeba #7 (y)\t\n"
        )
        self.assertIn("has no form of the word", self.problems())

    def test_overrides_correct_the_grammar_of_the_lexicon(self):
        self.files["overrides.tsv"] = (
            "# a comment\n"
            "id\tfield\tvalue\treason\n"
            "napisati\taspect\timperfective\tthe source is wrong\n"
            "voda\tgender\t\tthe source is wrong\n"
        )
        problems = self.problems()
        self.assertIn("word pisati: pair napisati has the same aspect", problems)
        self.files["overrides.tsv"] = self.files["overrides.tsv"].replace(
            "napisati\taspect\timperfective", "napisati\taspect\tperfective"
        )
        voda, _, napisati, _ = self.run_build()["words"]
        self.assertEqual((voda["gender"], napisati["aspect"]), (None, "perfective"))

    def test_overrides_are_checked(self):
        self.files["overrides.tsv"] = (
            "id\tfield\tvalue\treason\n"
            "ruka\taspect\tperfective\tx\n"
            "voda\tserbian\tabc\tx\n"
            "voda\tgender\tabc\tx\n"
            "pisati\taspect\tperfective\t\n"
        )
        problems = self.problems()
        self.assertIn("overrides.tsv: word 'ruka' is not on the word list", problems)
        self.assertIn("overrides.tsv: word 'voda': field must be one of", problems)
        self.assertIn("'abc' is not a value of gender", problems)
        self.assertIn("overrides.tsv: word 'pisati': an override needs a reason", problems)

    def test_stress_must_point_at_a_vowel(self):
        self.lexicon = [dict(LEXICON[0], stress=0)] + LEXICON[1:]
        self.assertIn("stress 0 is not a vowel", self.problems())

    def test_forms_must_be_latin(self):
        table = [{"title": "Падежи", "columns": ["ед. ч."],
                  "rows": [{"label": "винительный", "values": ["вода"]}]}]  # fmt: skip
        self.lexicon = [dict(LEXICON[0], forms=table)] + LEXICON[1:]
        self.assertIn("is not Serbian Latin", self.problems())

    def test_translations_and_examples_come_in_parts(self):
        rows = TRANSLATIONS.splitlines(keepends=True)
        self.files["translations.tsv"] = "".join(rows[:2])
        self.files["translations-part1.tsv"] = "".join(rows[:1] + rows[2:4])
        self.files["translations-part2.tsv"] = "".join(rows[:1] + rows[4:])
        self.files["examples.tsv"] = "id\tserbian\trussian\tserbian_source\trussian_source\tnote\n"
        self.files["examples-part2.tsv"] = EXAMPLES
        dictionary = self.run_build()
        self.assertEqual([w["translation"] for w in dictionary["words"]],
                         ["вода", "писать", "написать", "Добрый день"])  # fmt: skip
        self.assertEqual(len(dictionary["words"][0]["examples"]), 1)

    def test_a_word_is_translated_in_one_part(self):
        self.files["translations-part1.tsv"] = TRANSLATIONS.splitlines(keepends=True)[0] + (
            "voda\tводичка\tru.wiktionary: вода\t\t\n"
        )
        self.files["examples-part1.tsv"] = EXAMPLES
        problems = self.problems()
        self.assertIn(
            "word voda: more than one translation row (translations-part1.tsv, translations.tsv)",
            problems,
        )
        self.assertIn(
            "word voda: examples in more than one file (examples-part1.tsv, examples.tsv)",
            problems,
        )

    def test_verified_column(self):
        self.files["translations.tsv"] = (
            "id\ttranslation\tevidence\tverified\tnote\n"
            "voda\tвода\tru.wiktionary: вода; en.wiktionary: water\t0\t\n"
            "pisati\tписать\tru.wiktionary: писати\t1\t\n"
            "napisati\tнаписать\tru.wiktionary: написати; en.wiktionary: to write\t\t\n"
            "dobar-dan\tДобрый день\ten.wiktionary: good day\t2\t\n"
        )
        self.assertIn("word dobar-dan: verified must be empty, 1 or 0", self.problems())
        self.files["translations.tsv"] = self.files["translations.tsv"].replace("\t2\t", "\t\t")
        voda, pisati, napisati, phrase = self.run_build()["words"]
        self.assertEqual(
            [voda["unverified"], pisati["unverified"], napisati["unverified"], phrase["unverified"]],
            [True, False, False, True],
        )

    def test_check_selection_needs_no_translations(self):
        self.files["translations.tsv"] = "id\ttranslation\tevidence\tunverified\tnote\n"
        self.files["examples.tsv"] = EXAMPLES + "voda\tAbc.\t\tsomewhere\t\t\n"
        self.assertIn("word voda: no translation", self.problems())
        self.assertEqual(len(self.run_build(selection_only=True)["words"]), 4)
        self.files["words.tsv"] = WORDS.replace("voda\tfirst-words", "voda\tnone")
        self.assertIn("unknown category 'none'", self.problems(selection_only=True))

    def test_shipped_ids_stay(self):
        current = {"version": 2, "categories": [], "words": [{"id": "ruka"}]}
        self.assertIn("ids of the current asset are missing", self.problems(current=current))
        self.assertEqual(self.run_build(current=current, allow_removed=True)["version"], 3)


if __name__ == "__main__":
    unittest.main()

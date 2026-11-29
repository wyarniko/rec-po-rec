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
               "rows": [{"label": "винительный", "values": ["abu"]}]}]  # fmt: skip
LEXICON = [
    {"key": "voda", "lemma": "voda", "pos": "noun", "gender": "feminine", "aspect": None,
     "firstPerson": None, "stress": 1, "accented": "vòda", "forms": NOUN_TABLE,
     "inflections": ["voda", "abu"], "sources": {"entry": "en.wiktionary: voda", "forms": "en.wiktionary"}},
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

    def run_build(self, current=None, allow_removed=False):
        curated = self.root / "curated"
        curated.mkdir(exist_ok=True)
        for name, text in self.files.items():
            (curated / name).write_text(text, encoding="utf-8")
        lexicon = self.root / "lexicon.jsonl"
        lexicon.write_text(
            "".join(json.dumps(record, ensure_ascii=False) + "\n" for record in self.lexicon),
            encoding="utf-8",
        )
        return build(curated, lexicon, current, allow_removed)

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
            "firstPerson", "stress", "forms", "examples", "image", "falseFriend",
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

    def test_version_goes_up_only_when_the_content_changes(self):
        first = json.loads(encode(self.run_build()))
        first["version"] = 7
        self.assertEqual(self.run_build(current=first)["version"], 7)
        self.files["translations.tsv"] = TRANSLATIONS.replace("вода\t", "водичка\t")
        self.assertEqual(self.run_build(current=first)["version"], 8)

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

    def test_pairs_point_at_each_other(self):
        self.files["words.tsv"] = WORDS.replace("napisati\tbasic-verbs\tpisati", "napisati\tbasic-verbs\t")
        self.assertIn("word pisati: pair napisati does not point back", self.problems())

    def test_examples(self):
        long_example = "voda\t" + " ".join(["voda"] * 9) + "\tАбв\tTatoeba #3 (someone)\tTatoeba #4 (x)\t\n"
        self.files["examples.tsv"] = EXAMPLES + long_example + (
            "voda\tAbc abc.\tАбв.\tsomewhere\tTatoeba #5 (x)\t\n"
        )
        problems = self.problems()
        self.assertIn("has more than 8 words", problems)
        self.assertIn("serbian_source must be", problems)
        self.assertIn("has no form of the word", problems)

    def test_stress_must_point_at_a_vowel(self):
        self.lexicon = [dict(LEXICON[0], stress=0)] + LEXICON[1:]
        self.assertIn("stress 0 is not a vowel", self.problems())

    def test_forms_must_be_latin(self):
        table = [{"title": "Падежи", "columns": ["ед. ч."],
                  "rows": [{"label": "винительный", "values": ["вода"]}]}]  # fmt: skip
        self.lexicon = [dict(LEXICON[0], forms=table)] + LEXICON[1:]
        self.assertIn("is not Serbian Latin", self.problems())

    def test_shipped_ids_stay(self):
        current = {"version": 2, "categories": [], "words": [{"id": "ruka"}]}
        self.assertIn("ids of the current asset are missing", self.problems(current=current))
        self.assertEqual(self.run_build(current=current, allow_removed=True)["version"], 3)


if __name__ == "__main__":
    unittest.main()

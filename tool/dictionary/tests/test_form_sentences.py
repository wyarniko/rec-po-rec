"""form_sentences.py: forms of a word, the tagger check and the choice.

Serbian strings are the words named in the project docs (ADR 0004) and
artificial ones.
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from form_sentences import (  # noqa: E402
    Candidate,
    Cell,
    choose,
    drilled_cells,
    fits,
    form_cells,
    parse_features,
    same_lemma,
    tagged_cells,
)

PRESENT = {
    "title": "Настоящее время",
    "columns": ["ед. ч.", "мн. ч."],
    "rows": [
        {"label": "1-е лицо", "values": ["jesam, sam", "jesmo, smo"]},
        {"label": "2-е лицо", "values": ["jesi, si", "jeste, ste"]},
        {"label": "3-е лицо", "values": ["jeste, je", "jesu, su"]},
    ],
}
BITI = {"lemma": "biti", "pos": "verb", "forms": [PRESENT]}
FIRST_SINGULAR = Cell("Настоящее время", "1-е лицо", "ед. ч.")
PRESENT_FIRST = "Mood=Ind|Number=Sing|Person=1|Tense=Pres|VerbForm=Fin"


def candidate(form, text, russian="абв", english=False):
    words = len(text.split())
    source = "" if english else "Tatoeba #2 (b)"
    return Candidate("biti-verb", form, text, 1, "a", "" if english else russian, source,
                     english, "abc" if english else "", "", words, [FIRST_SINGULAR], "ok")  # fmt: skip


class FormCellsTest(unittest.TestCase):
    def test_every_variant_of_a_cell_is_a_form(self):
        cells = form_cells([PRESENT], "biti")

        self.assertEqual(cells["sam"], [FIRST_SINGULAR])
        self.assertEqual(cells["jesam"], [FIRST_SINGULAR])
        self.assertEqual(cells["jeste"], [
            Cell("Настоящее время", "2-е лицо", "мн. ч."),
            Cell("Настоящее время", "3-е лицо", "ед. ч."),
        ])  # fmt: skip
        self.assertEqual(FIRST_SINGULAR.label(), "Настоящее время: 1-е лицо, ед. ч.")

    def test_the_dictionary_form_and_forms_of_several_words_are_left_out(self):
        table = {"title": "Падежи", "columns": ["ед. ч."],
                 "rows": [{"label": "именительный", "values": ["voda"]},
                          {"label": "винительный", "values": ["abu, abc abd"]}]}  # fmt: skip

        self.assertEqual(list(form_cells([table], "Voda")), ["abu"])

    def test_a_word_sharing_its_table_drills_its_own_part(self):
        table = {"title": "Единственное число", "columns": ["м. р.", "ж. р."],
                 "rows": [{"label": "дательный", "values": ["abu", "abe"]}]}  # fmt: skip

        self.assertEqual(list(drilled_cells("on", [table], "on")), ["abu"])
        self.assertEqual(list(drilled_cells("ona", [table], "ona")), ["abe"])
        self.assertEqual(list(drilled_cells("voda", [table], "voda")), ["abu", "abe"])


class TaggerTest(unittest.TestCase):
    def test_a_cell_fits_the_features_the_tagger_names(self):
        self.assertTrue(fits(FIRST_SINGULAR, parse_features(PRESENT_FIRST)))
        self.assertFalse(fits(FIRST_SINGULAR, parse_features(PRESENT_FIRST.replace("=1", "=2"))))
        self.assertFalse(fits(FIRST_SINGULAR, parse_features("Mood=Imp|Number=Sing|Person=1")))
        genitive = Cell("Множественное число", "родительный", "м. р.")
        self.assertTrue(fits(genitive, parse_features("Case=Gen|Number=Plur|Person=3")), "no gender")
        self.assertFalse(fits(genitive, parse_features("")), "names nothing")
        self.assertTrue(fits(genitive, parse_features("Case=Gen|Gender=Masc,Neut|Number=Plur")))

    def test_lemmas_of_the_same_word(self):
        self.assertTrue(same_lemma("Biti", "biti"))
        self.assertTrue(same_lemma("voliti", "voleti"), "srLex spelling of an Ekavian verb")
        self.assertTrue(same_lemma("mi", "ja"), "plural pronoun under its singular")
        self.assertFalse(same_lemma("ona", "biti"))

    def test_cells_of_the_form_in_the_sentence(self):
        tokens = [["Gladan", "gladan", "ADJ", "A", "Case=Nom"], ["sam", "biti", "AUX", "V", PRESENT_FIRST]]
        cells = form_cells([PRESENT], "biti")["sam"]

        self.assertEqual(tagged_cells("sam", cells, BITI, tokens), ([FIRST_SINGULAR], "ok"))
        other_lemma = [tokens[0], ["sam", "sam", "ADJ", "A", "Case=Nom"]]
        self.assertEqual(tagged_cells("sam", cells, BITI, other_lemma), ([], "tagger lemma sam"))
        noun = [tokens[0], ["sam", "biti", "NOUN", "N", "Case=Nom"]]
        self.assertEqual(tagged_cells("sam", cells, BITI, noun), ([], "tagger part of speech NOUN"))
        second = [tokens[0], ["sam", "biti", "AUX", "V", PRESENT_FIRST.replace("=1", "=2")]]
        self.assertEqual(tagged_cells("sam", cells, BITI, second)[1], f"tagger grammar {second[1][4]}")
        self.assertEqual(tagged_cells("sam", cells, BITI, None), ([], "not tagged"))


class ChooseTest(unittest.TestCase):
    def test_up_to_three_different_sentences_per_form(self):
        found = [
            candidate("sam", "Gladan sam abc."),
            candidate("sam", "Gladna sam abc."),
            candidate("sam", "Abc sam."),
            candidate("sam", "Abd abf sam."),
            candidate("sam", "Abg abh abj sam."),
            candidate("sam", "Abk sam.", english=True),
        ]

        chosen = [c.text for c in choose(found)]

        self.assertEqual(chosen, ["Abc sam.", "Gladan sam abc.", "Abd abf sam."],
                         "shorter first, a version differing in one word left out")  # fmt: skip

    def test_a_sentence_serves_one_form_and_english_only_forms_get_one(self):
        found = [
            candidate("sam", "Abc sam si."),
            candidate("si", "Abc sam si."),
            candidate("si", "Abd si."),
            candidate("smo", "Abc smo.", english=True),
            candidate("smo", "Abd smo.", english=True),
        ]

        chosen = [(c.form, c.text) for c in choose(found)]

        self.assertEqual(chosen, [("sam", "Abc sam si."), ("si", "Abd si."), ("smo", "Abc smo.")])


if __name__ == "__main__":
    unittest.main()

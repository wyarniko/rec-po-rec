"""Script conversion and accent marks.

Serbian test strings are the words named in the project docs or artificial
letter strings: the tests must not make up Serbian.
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from shared import (  # noqa: E402
    is_serbian_latin,
    latin_plain,
    strip_accents,
    stress_index,
    to_latin,
)


class ToLatinTest(unittest.TestCase):
    def test_letters(self):
        self.assertEqual(to_latin("вода"), "voda")
        self.assertEqual(to_latin("инјекција"), "injekcija")
        self.assertEqual(to_latin("ђ ћ џ љ њ ј"), "đ ć dž lj nj j")

    def test_case_of_digraphs(self):
        self.assertEqual(to_latin("Љаб"), "Ljab")
        self.assertEqual(to_latin("ЉАБ"), "LJAB")
        self.assertEqual(to_latin("Добар дан"), "Dobar dan")

    def test_keeps_other_characters(self):
        self.assertEqual(to_latin("Вода, рука!"), "Voda, ruka!")


class AccentTest(unittest.TestCase):
    def test_tone_marks_give_the_stressed_letter(self):
        self.assertEqual(strip_accents("vòda"), ("voda", [1]))
        self.assertEqual(strip_accents("rúka"), ("ruka", [1]))
        self.assertEqual(strip_accents("abȁ"), ("aba", [2]))
        self.assertEqual(strip_accents("abȃ"), ("aba", [2]))

    def test_length_marks_are_not_stress(self):
        self.assertEqual(strip_accents("vòdā"), ("voda", [1]))

    def test_alphabet_letters_keep_their_marks(self):
        self.assertEqual(strip_accents("ćačšž"), ("ćačšž", []))
        self.assertEqual(strip_accents("ćȁ"), ("ća", [1]))

    def test_combining_marks(self):
        self.assertEqual(strip_accents("vòda"), ("voda", [1]))
        self.assertEqual(latin_plain("во̀да"), "voda")

    def test_stress_index(self):
        self.assertEqual(stress_index("vòda", "voda"), 1)
        self.assertEqual(stress_index("injèkcija", "injekcija"), 3)
        self.assertIsNone(stress_index("voda", "voda"))
        self.assertIsNone(stress_index("vòdà", "voda"), "two tone marks")
        self.assertIsNone(stress_index("vòda", "ruka"), "another word")

    def test_syllabic_r(self):
        self.assertEqual(stress_index("bȑb", "brb"), 1)
        self.assertIsNone(stress_index("bȑa", "bra"), "r next to a vowel")


class LatinCheckTest(unittest.TestCase):
    def test_serbian_latin(self):
        self.assertTrue(is_serbian_latin("stolica"))
        self.assertTrue(is_serbian_latin("Dobar dan", extra=" "))
        self.assertFalse(is_serbian_latin("Dobar dan"))
        self.assertFalse(is_serbian_latin("вода"))
        self.assertFalse(is_serbian_latin("qwxy"))
        self.assertFalse(is_serbian_latin(""))


if __name__ == "__main__":
    unittest.main()

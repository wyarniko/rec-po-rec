"""The Wikivoyage phrasebook parser.

Serbian test strings are the words named in the project docs.
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from candidates import phrasebook_rows, split_scripts  # noqa: E402

PHRASEBOOK = """
==Pronunciation guide==
; Water : Вода. Voda.
==Phrase list==
===Basics===
; Water : Вода. Voda. (''VOH-dah'')
; Hand (m = said by a man) : Рука, ruka (''ROO-kah'') (m = said by a man)
==== Good afternoon. ====
:Добар дан. Dobar dan. ''(DOH-bar DAHN)''
====Things====
; Chair : столица stolica
; Pride : понос ponos slovo
"""


class SplitScriptsTest(unittest.TestCase):
    def test_latin_half_matches_the_cyrillic_half(self):
        self.assertEqual(split_scripts("Добар дан. Dobar dan."), ("Добар дан.", "Dobar dan.", ""))
        self.assertEqual(split_scripts("вода, voda"), ("вода,", "voda", ""))

    def test_mismatch_is_reported(self):
        self.assertEqual(split_scripts("понос ponos slovo"), ("понос", "ponos slovo", "scripts differ"))


class PhrasebookTest(unittest.TestCase):
    def test_rows(self):
        rows = list(phrasebook_rows(PHRASEBOOK, known={"voda", "dobar", "dan"}, ijekavian=set()))
        by_english = {row[2]: row for row in rows}

        self.assertEqual(
            [row[1] for row in rows], ["Voda.", "ruka", "Dobar dan.", "stolica", "ponos slovo"]
        )
        self.assertEqual(by_english["Water"][0], "Basics")
        self.assertEqual(by_english["Good afternoon."][0], "Basics")
        self.assertEqual(by_english["Chair"][0], "Basics / Things")
        self.assertEqual(by_english["Pride"][4], "scripts differ")
        self.assertEqual(by_english["Chair"][5], "stolica", "unknown words are listed")
        self.assertEqual(by_english["Water"][3], "Wikivoyage: Serbian phrasebook")

    def test_ijekavian_words_are_flagged(self):
        rows = list(phrasebook_rows(PHRASEBOOK, known=set(), ijekavian={"voda"}))
        self.assertIn("Ijekavian form", rows[0][4])


if __name__ == "__main__":
    unittest.main()

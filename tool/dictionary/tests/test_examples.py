"""examples.py: which sentences hold a form of the lemma.

Serbian strings are the words named in the project docs and artificial ones.
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from examples import Sentence, lemma_examples, matches, word_index  # noqa: E402


def sentence(sentence_id, text):
    words = text.lower().replace(".", "").split()
    return Sentence(sentence_id, text, "someone", "latin", words, [sentence_id],
                    ru=[{"id": 9, "text": "абв", "author": "x"}])  # fmt: skip


class MatchesTest(unittest.TestCase):
    def test_a_phrase_matches_its_words_in_order(self):
        self.assertTrue(matches(["dobar", "dan", "abc"], "dobar dan"))
        self.assertFalse(matches(["dan", "dobar", "abc"], "dobar dan"))
        self.assertFalse(matches(["dobar", "abc", "dan"], "dobar dan"))
        self.assertTrue(matches(["abc", "voda"], "voda"))
        self.assertFalse(matches(["abc", "vode"], "voda"))

    def test_phrase_examples(self):
        index = word_index([sentence(1, "Dobar dan abc."), sentence(2, "Dan dobar.")])
        record = {"key": "dobar-dan", "lemma": "Dobar dan", "pos": None, "freq": None,
                  "inflections": ["dobar dan"]}  # fmt: skip
        found = lemma_examples(record, index, {})
        self.assertEqual([item["id"] for item in found["tatoeba"]], [1])
        self.assertEqual(found["tatoeba"][0]["match"], ["dobar dan"])


if __name__ == "__main__":
    unittest.main()

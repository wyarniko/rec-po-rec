"""extract.py on hand-made kaikki.org entries.

The words are the ones named in the project docs; the other strings are
artificial, not Serbian.
"""

import sys
import unittest
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from extract import (  # noqa: E402
    EnglishWiktionary,
    _content_senses,
    borrow_partner_glosses,
    english_record,
    is_ekavian,
    link_pairs,
    new_record,
    rank,
)


def entry(word, head="", alternatives=(), sense_tags=(), pos="noun"):
    return {
        "word": word,
        "pos": pos,
        "head_templates": [{"expansion": head or word}],
        "forms": [{"form": form, "tags": ["alternative", *tags]} for form, tags in alternatives],
        "senses": [{"glosses": ["abc"], "tags": list(sense_tags)}],
    }


def aspect_entry(word, aspect, partner):
    return {
        "word": word,
        "pos": "verb",
        "head_templates": [{"expansion": f"{word} impf"}],
        "forms": [{"form": word, "tags": ["canonical", aspect]}],
        "senses": [{
            "glosses": [f"{aspect} form of {partner}"],
            "tags": ["form-of", aspect],
            "form_of": [{"word": partner}],
        }],
    }  # fmt: skip


def ekavian(raw):
    return is_ekavian(raw, _content_senses(raw))


class EkavianTest(unittest.TestCase):
    def test_an_entry_naming_a_standard_ekavian_alternative_is_the_other_variant(self):
        self.assertFalse(ekavian(entry("vjoda", alternatives=[("vȍda", ["Ekavian"])])))
        self.assertFalse(ekavian(entry("vjoda", head="vjoda (Ijekavian)")))

    def test_the_ekavian_head_with_an_ijekavian_alternative_is_ekavian(self):
        raw = entry("voda", head="vȍda (Ekavian)", alternatives=[
            ("vod", ["Ekavian"]), ("vjoda", ["Ijekavian"]), ("vixa", ["Ikavian"]),
        ])  # fmt: skip
        self.assertTrue(ekavian(raw))

    def test_dialectal_and_non_serbian_alternatives_do_not_count(self):
        self.assertTrue(ekavian(entry("voda", alternatives=[
            ("vjoda", ["Ijekavian"]), ("vod", ["Ekavian", "dialectal"]),
        ])))  # fmt: skip
        self.assertTrue(ekavian(entry("voda", alternatives=[
            ("vjoda", ["Ijekavian"]), ("śoda", ["Ekavian"]),
        ])))  # fmt: skip

    def test_every_sense_in_a_dialect(self):
        self.assertFalse(ekavian(entry("voda", sense_tags=["Ijekavian"])))
        self.assertTrue(ekavian(entry("voda", sense_tags=["Ekavian"])))

    def test_ekavian_alternatives_are_collected_from_every_entry(self):
        english = EnglishWiktionary()
        english._entry(entry("vjoda", alternatives=[("vȍda", ["Ekavian"]), ("vod", ["Ekavian", "dialectal"])]))
        self.assertEqual(english.ekavian_alternatives, {"voda"})
        self.assertEqual(english.records, [])


class AspectFormTest(unittest.TestCase):
    def test_an_aspect_partner_is_a_verb_of_its_own(self):
        raw = aspect_entry("pisati", "imperfective", "napísati")
        senses = _content_senses(raw)
        self.assertEqual(len(senses), 1)
        record = english_record(raw, "pisati", "verb", senses)
        self.assertEqual(record["aspect"], "imperfective")
        self.assertEqual(record["pairs"], ["napisati"])
        self.assertEqual(record["en"], ["imperfective form of napisati"])

    def test_inflected_forms_stay_form_of(self):
        raw = aspect_entry("pisati", "imperfective", "napísati")
        raw["senses"][0]["glosses"] = ["first-person singular present of napisati"]
        self.assertEqual(_content_senses(raw), [])

    def test_the_partner_glosses_follow_and_the_pair_goes_both_ways(self):
        pisati = english_record(
            aspect_entry("pisati", "imperfective", "napísati"), "pisati", "verb",
            _content_senses(aspect_entry("pisati", "imperfective", "napísati")),
        )  # fmt: skip
        napisati = new_record("napisati", "verb")
        napisati.update(aspect="perfective", en=["to write"])
        records = [pisati, napisati]
        link_pairs(records)
        borrow_partner_glosses(records)
        self.assertEqual(pisati["en"], ["imperfective form of napisati", "to write"])
        self.assertEqual(napisati["pairs"], ["pisati"])
        self.assertEqual(napisati["en"], ["to write"])


class FakeSrLex:
    def __init__(self, by_form):
        self.by_form = by_form


class RankTest(unittest.TestCase):
    def test_a_differently_named_srlex_lemma_counts_for_the_lexicon_lemma(self):
        pisati = new_record("pisati", "verb")
        pisati["inflections"] = ["pisati", "abem"]
        voda = new_record("voda", "noun")
        srlex = FakeSrLex({
            "abem": Counter({("pisiti", "verb"): 3, ("vodati", "noun"): 1}),
            "voda": Counter({("voda", "noun"): 1}),
        })  # fmt: skip
        rank([pisati, voda], Counter({"abem": 100, "voda": 50}), srlex, {})
        self.assertEqual(pisati["count"], 75, "pisiti stands for pisati; vodati has no lexicon lemma")
        self.assertEqual(voda["count"], 50)
        self.assertEqual((pisati["freq"], voda["freq"]), (1, 2))


if __name__ == "__main__":
    unittest.main()

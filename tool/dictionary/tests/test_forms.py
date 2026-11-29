"""Form tables from Wiktionary and srLex cells.

Inflected forms here are artificial letter strings (`abem`, `abeš`): the
tests check the table logic, not Serbian.
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from forms import (  # noqa: E402
    Cell,
    build_tables,
    first_person,
    is_yat_variant,
    srlex_cells,
    table_forms,
    wiktionary_cells,
)


def entry(*forms, source="conjugation"):
    return {"forms": [{"form": form, "tags": tags, "source": source} for form, tags in forms]}


def rows(table):
    return {row["label"]: row["values"] for row in table["rows"]}


class VerbTest(unittest.TestCase):
    verb = entry(
        ("no-table-tags", ["table-tags"]),
        ("abȅm", ["present", "singular"]),
        ("abeš", ["present", "singular"]),
        ("abe", ["present", "singular", "third-person"]),
        ("abemo", ["present", "plural"]),
        ("abete", ["present", "plural"]),
        ("abu", ["present", "plural", "third-person"]),
        ("-", ["imperative", "singular"]),
        ("abi", ["imperative", "singular"]),
        ("-", ["imperative", "singular", "third-person"]),
        ("abimo", ["imperative", "plural"]),
        ("abite", ["imperative", "plural"]),
        ("abao m", ["error-unrecognized-form", "singular", "third-person"]),
        ("abala f", ["error-unrecognized-form", "singular", "third-person"]),
        ("abalo n", ["error-unrecognized-form", "singular", "third-person"]),
        ("abali m", ["error-unrecognized-form", "plural", "third-person"]),
        ("aban m", ["error-unrecognized-form", "singular", "third-person"]),
        ("abana f", ["error-unrecognized-form", "singular", "third-person"]),
    )

    def test_tables(self):
        cells = wiktionary_cells(self.verb)
        present, past, imperative = build_tables("verb", cells)

        self.assertEqual(present["title"], "Настоящее время")
        self.assertEqual(present["columns"], ["ед. ч.", "мн. ч."])
        self.assertEqual(rows(present), {
            "1-е лицо": ["abem", "abemo"],
            "2-е лицо": ["abeš", "abete"],
            "3-е лицо": ["abe", "abu"],
        })  # fmt: skip
        self.assertEqual(rows(past), {
            "мужской род": ["abao"], "женский род": ["abala"], "средний род": ["abalo"],
        })  # fmt: skip
        self.assertEqual(rows(imperative), {
            "1-е лицо": ["", "abimo"], "2-е лицо": ["abi", "abite"],
        })  # fmt: skip
        self.assertEqual(first_person(cells), "abem")

    def test_variants_share_a_cell(self):
        cells = wiktionary_cells(entry(
            ("abem", ["present", "singular"]),
            ("abim", ["present", "singular"]),
            ("abeš", ["present", "singular"]),
            ("abiš", ["present", "singular"]),
        ))  # fmt: skip
        (present,) = build_tables("verb", cells)
        self.assertEqual(rows(present)["1-е лицо"], ["abem, abim"])
        self.assertEqual(rows(present)["2-е лицо"], ["abeš, abiš"])

    def test_dialect_forms_and_archaic_tables_are_skipped(self):
        cells = wiktionary_cells(entry(
            ("abem", ["present", "singular"]),
            ("abijem", ["present", "singular", "Ijekavian"]),
            ("archaic", ["table-tags"]),
            ("abom", ["present", "singular"]),
        ))  # fmt: skip
        self.assertEqual([cell.form for cell in cells], ["abem"])


class NounTest(unittest.TestCase):
    def test_uncountable_noun_has_no_plural_column(self):
        noun = entry(
            ("aba", ["nominative", "singular"]),
            ("abe", ["genitive", "singular"]),
            ("-", ["nominative", "plural"]),
            source="declension",
        )
        (table,) = build_tables("noun", wiktionary_cells(noun))
        self.assertEqual(table["title"], "Падежи")
        self.assertEqual(table["columns"], ["ед. ч."])
        self.assertEqual(rows(table), {"именительный": ["aba"], "родительный": ["abe"]})

    def test_table_forms(self):
        tables = [{"title": "t", "columns": [], "rows": [{"label": "l", "values": ["ab, ac", "ab"]}]}]
        self.assertEqual(table_forms(tables), ["ab", "ac"])


class AdjectiveTest(unittest.TestCase):
    def test_genders_and_comparative(self):
        cells = [
            Cell(frozenset({"nominative", "singular", "positive", "indefinite", "masculine"}), "abar"),
            Cell(frozenset({"nominative", "singular", "positive", "indefinite", "feminine"}), "abra"),
            Cell(frozenset({"nominative", "singular", "positive", "indefinite", "neuter"}), "abro"),
            Cell(frozenset({"nominative", "singular", "positive", "definite", "masculine"}), "abri"),
            Cell(frozenset({"nominative", "singular", "comparative", "masculine"}), "abriji"),
        ]
        (table,) = build_tables("adjective", cells)
        self.assertEqual(table["columns"], ["м. р.", "ж. р.", "ср. р."])
        self.assertEqual(rows(table), {
            "положительная степень": ["abar", "abra", "abro"],
            "сравнительная степень": ["abriji", "", ""],
        })  # fmt: skip


class PronounTest(unittest.TestCase):
    def test_gender_columns_per_number(self):
        cells = [
            Cell(frozenset({"nominative", "singular", "masculine"}), "ab"),
            Cell(frozenset({"nominative", "singular", "feminine"}), "aba"),
            Cell(frozenset({"nominative", "plural", "masculine"}), "abi"),
        ]
        singular, plural = build_tables("pronoun", cells)
        self.assertEqual(singular["title"], "Единственное число")
        self.assertEqual(singular["columns"], ["м. р.", "ж. р."])
        self.assertEqual(rows(plural), {"именительный": ["abi"]})

    def test_no_gender_declines_like_a_noun(self):
        cells = [Cell(frozenset({"nominative", "singular"}), "ab")]
        (table,) = build_tables("pronoun", cells)
        self.assertEqual(table["title"], "Падежи")

    def test_words_without_forms(self):
        self.assertEqual(build_tables("adverb", [Cell(frozenset({"nominative"}), "ab")]), [])


class SrLexTest(unittest.TestCase):
    def test_features_become_tags(self):
        cells = srlex_cells([
            ("abem", "Type=main|VForm=present|Person=first|Number=singular"),
            ("abao", "Type=main|VForm=participle|Number=singular|Gender=masculine"),
        ])  # fmt: skip
        present, past = build_tables("verb", cells)
        self.assertEqual(rows(present), {"1-е лицо": ["abem"]})
        self.assertEqual(rows(past), {"мужской род": ["abao"]})

    def test_ijekavian_twins_are_dropped(self):
        features = "Type=common|Gender=neuter|Number=singular|Case=genitive"
        cells = srlex_cells([("abeka", features), ("abijeka", features), ("abâ", features)])
        self.assertEqual([cell.form for cell in cells], ["abeka"])

    def test_yat_variant(self):
        self.assertTrue(is_yat_variant("abije", ["abe"]))
        self.assertTrue(is_yat_variant("abje", ["abe"]))
        self.assertFalse(is_yat_variant("abije", ["abo"]))
        self.assertFalse(is_yat_variant("abe", ["abije"]))


if __name__ == "__main__":
    unittest.main()

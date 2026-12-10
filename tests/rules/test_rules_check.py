"""The offline quote check must reject text that is not verbatim BOE text of its own item.

Run: python3 -m unittest discover -s tests/rules   (needs build/parsed/ from tools/boe_parse.py)
"""

import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))

from rules_check import check_module  # noqa: E402

CE = (ROOT / "EsLaw" / "Rules" / "CE.lean").read_text(encoding="utf-8")
A1 = "1. España se constituye en un Estado social y democrático de Derecho"


class QuoteCheck(unittest.TestCase):
    def test_generated_module_passes(self):
        self.assertEqual(check_module("CE", CE)[0], [])

    def test_altered_quote_fails(self):
        errs, _ = check_module("CE", CE.replace(A1, A1.replace("España", "Espana"), 1))
        self.assertTrue(any("CE:a1/1" in e for e in errs))

    def test_quote_from_another_subdivision_fails(self):
        a1_2 = "2. La soberanía nacional reside en el pueblo español, del que emanan los poderes del Estado."
        a1_3 = "3. La forma política del Estado español es la Monarquía parlamentaria."
        errs, _ = check_module("CE", CE.replace(f'quote := "{a1_3}"', f'quote := "{a1_2}"', 1))
        self.assertTrue(any("CE:a1/3" in e for e in errs))


if __name__ == "__main__":
    unittest.main()

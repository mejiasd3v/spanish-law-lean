"""Regression tests for tools/taxcalc_ground.py and tools/taxcalc_golden.py.

Run from the repository root:  python3 -m unittest discover -s tests/taxcalc
Needs the cached BOE XML in data/boe/ (tools/boe_fetch.py). The golden check skips when
`lake build taxcalc` has not been run.
"""

import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
GROUND = ROOT / "tools" / "taxcalc_ground.py"
GOLDEN = ROOT / "tools" / "taxcalc_golden.py"
XML = ROOT / "data" / "boe" / "BOE-A-2006-20764" / "texto.xml"


def run(*args: str) -> subprocess.CompletedProcess:
    return subprocess.run([sys.executable, *args], capture_output=True, text=True, cwd=ROOT)


@unittest.skipUnless(XML.exists(), "cached BOE XML not present")
class GroundingTest(unittest.TestCase):
    def test_tax_year_2026_is_grounded(self):
        r = run(str(GROUND))
        self.assertEqual(r.returncode, 0, r.stderr)

    def test_stale_figures_are_detected(self):
        # RDL 38/2026 rewrites DA 61.ª from 1 January 2027, so the 2026 figures must fail,
        # even though the 2027 version quotes the old text under "Redacción anterior".
        r = run(str(GROUND), "--year", "2027")
        self.assertEqual(r.returncode, 1)
        self.assertIn("DA 61.ª.a 590,89 €", r.stderr)


class GoldenTest(unittest.TestCase):
    def test_committed_vectors_match_lean(self):
        r = run(str(GOLDEN), "--check")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)


if __name__ == "__main__":
    unittest.main()

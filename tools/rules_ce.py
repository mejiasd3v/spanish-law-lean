#!/usr/bin/env python3
"""Generate `EsLaw/Rules/CE.lean` (kept for the documented pipeline; see `tools/rules_gen.py`)."""

import sys

from rules_gen import main

if __name__ == "__main__":
    sys.exit(main(["CE"]))

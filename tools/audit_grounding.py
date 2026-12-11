#!/usr/bin/env python3
"""Check hand-written legal data in TitleX and TaxMandate against the official parsed BOE text.

Lean checks that every `Loc` in `TaxMandate.Corpus` exists and is in force, but the BOE wording
lives outside Lean (`build/parsed/<BOE-ID>.json`). This script closes the gap for data that is
restated by hand in Lean source:

1. every verbatim `quote := "..."` in `TaxMandate/Corpus.lean` occurs in the text of the
   provision (and subdivision) named by its `loc := loc_*` (an `...` ellipsis splits the quote);
2. every threshold, majority, or deadline that `TitleX` and `TaxMandate` restate as a Lean
   constant occurs in the official article that the docstring cites (table `FACTS`);
3. every enacted reform in `TitleX/Articles.lean` (`boeId`, `articleNum`) is the amending norm
   that the BOE consolidated text records for that article of the Constitution.

It also lists which `TaxMandate.Corpus.mandateRefs` links are textual (the source provision's
text names the destination article) and which are author-asserted (informational only).
Exit code 1 on any mismatch. Requires `build/parsed/` (produced by `tools/boe_parse.py`).
"""
import json
import re
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PARSED = ROOT / "build" / "parsed"

# Lean constant restated by hand -> official wording that must occur in the cited provision.
FACTS = [
    # TitleX.Kernel / TitleX.Articles (Arts. 166-169 CE)
    ("CE", "a166", "", "apartados 1 y 2 del artículo 87", "validInitiative: Art. 87.1-2 only"),
    ("CE", "a167", "1", "mayoría de tres quintos de cada una de las Cámaras", "ChamberVote.threeFifths"),
    ("CE", "a167", "2", "mayoría absoluta del Senado", "ChamberVote.absMajority (Senado)"),
    ("CE", "a167", "2", "por mayoría de dos tercios, podrá aprobar la reforma", "ChamberVote.twoThirds (Congreso)"),
    ("CE", "a167", "3", "dentro de los quince días siguientes", "Art167Record.requestWithin15Days"),
    ("CE", "a167", "3", "una décima parte de los miembros de cualquiera de las Cámaras", "Art167Record.referendumRequested"),
    ("CE", "a168", "1", "revisión total de la Constitución o una parcial que afecte al Título preliminar, "
     "al Capítulo segundo, Sección primera del Título I, o al Título II", "ce1978ProtectedParts"),
    ("CE", "a168", "1", "mayoría de dos tercios de cada Cámara, y a la disolución inmediata de las Cortes",
     "Art168Record initial votes + cortesDissolved"),
    ("CE", "a168", "2", "aprobado por mayoría de dos tercios de ambas Cámaras", "Art168Record final votes"),
    ("CE", "a168", "3", "será sometida a referéndum para su ratificación", "Art168Record.referendumRatified"),
    ("CE", "a169", "", "No podrá iniciarse la reforma constitucional en tiempo de guerra o de vigencia de "
     "alguno de los estados previstos en el artículo 116", "art169_emergency_lock"),
    ("CE", "a87", "3", "iniciativa popular", "Initiative.iniciativaPopular"),
    # TaxMandate.Kernel / TaxMandate.Theorems (restated thresholds)
    ("IRPF", "a9", "1/a", "más de 183 días, durante el año natural", "isHabitualResidentInSpain (daysInSpain > 183)"),
    ("IRPF", "a96", "2/a", "22.000 euros", "IsTypicalSpanishWageEarner (grossWorkIncome > euros 22000)"),
    ("IRPF", "a96", "3", "15.876 euros", "two-payer threshold used in proofs"),
    ("IRPF", "a96", "3/a", "1.500 euros", "secondPayerIncome threshold"),
    ("IRPF", "a8", "2", "cuatro períodos impositivos siguientes", "Person.movedToTaxHavenWithin4Years"),
    ("IVA", "a90", "1", "21 por ciento", "Person.vatRateBps default 2100"),
    ("LGT", "a191", "2", "inferior o igual a 3.000 euros", "classifyLgtArt191 (euros 3000)"),
    ("LGT", "a191", "", "multa pecuniaria proporcional del 50 por ciento", "LgtSanctionBand.leve50Pct"),
    ("CP", "a305", "1", "exceda de ciento veinte mil euros", "triggersCriminalTaxFraud (euros 120000)"),
    ("CP", "a305", "1", "prisión de uno a cinco años y multa del tanto al séxtuplo", "Art. 305.1 docstrings"),
]


def norm(s: str) -> str:
    s = unicodedata.normalize("NFC", s)
    s = s.replace("−", "-").replace("–", "-").replace("—", "-")
    return re.sub(r"\s+", " ", s).strip()


def load_laws():
    laws = {}
    for f in PARSED.glob("*.json"):
        d = json.loads(f.read_text(encoding="utf-8"))
        laws[d["code"]] = d
    return laws


def text_of(laws, code, key, path):
    prov = laws[code]["provisions"][key]
    if path == "":
        return norm(" ".join(prov["paragraphs"])), prov
    subs = [s for s in prov["subs"] if s["path"] == path or s["path"].startswith(path + "/")]
    if not subs:
        raise KeyError(f"{code} {key} has no subdivision {path!r}")
    return norm(" ".join(s["text"] for s in subs)), prov


def main() -> int:
    if not PARSED.is_dir():
        print("FAIL: build/parsed/ missing; run tools/boe_parse.py first")
        return 1
    laws = load_laws()
    errors = []

    # 1. Verbatim quotes in TaxMandate.Corpus
    corpus = (ROOT / "TaxMandate" / "Corpus.lean").read_text(encoding="utf-8")
    locs = {m[0]: (m[1], m[2], m[3]) for m in re.findall(
        r"def (loc_\w+)\s*:\s*Loc := ⟨(\w+)\.«(\w+)»,\s*\"([^\"]*)\"", corpus)}
    items = re.findall(r"loc := (loc_\w+)(.*?)quote := \"((?:[^\"\\]|\\.)*)\"", corpus, flags=re.S)
    for loc, _, quote in items:
        code, key, path = locs[loc]
        txt, _ = text_of(laws, code, key, path)
        for frag in quote.split("..."):
            frag = norm(frag)
            if frag and frag not in txt:
                errors.append(f"quote for {loc} ({code} {key} {path!r}) not in BOE text: {frag[:80]!r}")
    print(f"grounding: {len(items)} verbatim quotes checked against {len(locs)} Loc definitions")

    # 2. Restated constants
    for code, key, path, phrase, used_by in FACTS:
        txt, _ = text_of(laws, code, key, path)
        if norm(phrase) not in txt:
            errors.append(f"{used_by}: {code} {key} {path!r} does not contain {phrase!r}")
    print(f"grounding: {len(FACTS)} restated thresholds/majorities/deadlines checked")

    # 3. Historical reforms
    arts = (ROOT / "TitleX" / "Articles.lean").read_text(encoding="utf-8")
    reforms = re.findall(r"boeId\s*:= \"(BOE-A-\d{4}-\d+)\"\s*\n\s*articleNum\s*:= (\d+)", arts)
    for boe, num in reforms:
        prov = laws["CE"]["provisions"][f"a{num}"]
        if prov["introduced_by"] != boe:
            errors.append(f"TitleX reform {boe}: BOE records Art. {num} CE as amended by {prov['introduced_by']}")
    print(f"grounding: {len(reforms)} historical reforms matched to the BOE amendment record")

    # Informational: textual vs author-asserted mandateRefs
    refs = re.findall(r"⟨(loc_\w+),\s*(loc_\w+)⟩", corpus)
    textual = 0
    for src, dst in refs:
        scode, skey, spath = locs[src]
        dcode, dkey, _ = locs[dst]
        stxt, _ = text_of(laws, scode, skey, spath)
        num = re.sub(r"^a", "", dkey)
        same_law = scode == dcode
        if same_law and re.search(rf"artículos? {num}\b", stxt) or (not same_law and dcode == "CE" and "Constitución" in stxt):
            textual += 1
    print(f"grounding: mandateRefs: {textual} of {len(refs)} name their destination in the source text; "
          f"the rest are author-asserted links (Ref.ok checks only that both ends exist and are in force)")

    for e in errors:
        print(f"FAIL: {e}")
    if errors:
        return 1
    print("OK: hand-written legal data matches the parsed BOE text")
    return 0


if __name__ == "__main__":
    sys.exit(main())

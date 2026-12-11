package irpf

import (
	"encoding/json"
	"os"
	"testing"
)

func TestUnitKeyTheorems(t *testing.T) {
	// smi_worker_zero_tax: 15.876 € gross, 1.024 € SS -> base 5.550 €, cuota íntegra 0, no filing.
	smi := Compute(IrpfInput{Salary: 15876, SS: 1024, Age: 35, Payers: 1})
	if smi.BaseGeneralCents != 555000 || smi.TotalTaxCents != 0 || smi.MustFile {
		t.Fatalf("SMI 2024 worker: base %d, tax %d, mustFile %v", smi.BaseGeneralCents, smi.TotalTaxCents, smi.MustFile)
	}

	// art20_taper_elevated_marginal_rate: cuota íntegra deltas for +100 € gross.
	for _, c := range []struct{ salary, delta int }{{18400, 6600}, {16500, 5224}, {19500, 5136}} {
		a := Compute(IrpfInput{Salary: c.salary, SS: 1000, Age: 35, Payers: 1})
		b := Compute(IrpfInput{Salary: c.salary + 100, SS: 1000, Age: 35, Payers: 1})
		if got := b.TotalTaxCents - a.TotalTaxCents; got != int64(c.delta) {
			t.Errorf("cuota íntegra delta at %d € = %d, want %d", c.salary, got, c.delta)
		}
	}

	// art20_da61_combined_marginal_rate: +100 € at 18.400 € raises the 2026 cuota by 86,00 €.
	taper := Compute(IrpfInput{Salary: 18400, SS: 1000, Age: 35, Payers: 1})
	if !taper.InArt20Taper || taper.MarginalRateBps != 6600 || taper.MarginalResultanteBps != 8600 {
		t.Fatalf("18400 €: inArt20Taper %v, marginal %d / %d bps, want true, 6600 and 8600",
			taper.InArt20Taper, taper.MarginalRateBps, taper.MarginalResultanteBps)
	}

	// Normalization clamps negatives, under3 <= children, asc75 <= asc65, payers >= 1, disability.
	norm := (IrpfInput{Salary: -100, SS: -50, Children: 1, Under3: 5, Asc65: 1, Asc75: 3, Payers: 0, Disability: "x"}).Normalize()
	if norm.Salary != 0 || norm.SS != 0 || norm.Under3 != 1 || norm.Asc75 != 1 || norm.Payers != 1 || norm.Disability != DisabilityNone {
		t.Fatalf("unexpected normalization: %+v", norm)
	}
}

func TestFormatHelpers(t *testing.T) {
	cases := map[string]string{
		FormatEuros(1234567):  "12.345,67 €",
		FormatEuros(0):        "0,00 €",
		FormatRateBps(1950):   "19,50%",
		FormatRateBps(6600):   "66,00%",
		FormatEuros(10000000): "100.000,00 €",
	}
	for got, want := range cases {
		if got != want {
			t.Errorf("got %q, want %q", got, want)
		}
	}
}

func TestBuildCurveIncludesCurrentSalaryAndSpike(t *testing.T) {
	curve := BuildCurve(IrpfInput{Salary: 18400, SS: 1000, Age: 35, Payers: 1})
	if len(curve) < 40 {
		t.Fatalf("expected >= 40 curve points, got %d", len(curve))
	}
	for _, pt := range curve {
		if pt.GrossEuros == 18400 && pt.MarginalRateBps == 6600 && pt.MarginalResultanteBps == 8600 {
			return
		}
	}
	t.Fatalf("curve missing the 18.400 € point at 6600 / 8600 bps")
}

// leanInputEcho lists keys of `taxcalc --json` that echo inputs rather than results.
var leanInputEcho = map[string]bool{
	"age": true, "children": true, "under3": true, "asc65": true, "asc75": true,
	"disability": true, "payers": true, "secondPayerCents": true,
}

// TestLeanGoldenVectors checks the Go port against the verified Lean calculator to the cent.
// testdata/lean_golden.json is produced by `lake exe taxcalc --json` through
// tools/taxcalc_golden.py; every Lean result field must exist in IrpfResult and match.
func TestLeanGoldenVectors(t *testing.T) {
	raw, err := os.ReadFile("testdata/lean_golden.json")
	if err != nil {
		t.Fatal(err)
	}
	var golden struct {
		Vectors []struct {
			Name  string                     `json:"name"`
			Input IrpfInput                  `json:"input"`
			Lean  map[string]json.RawMessage `json:"lean"`
		} `json:"vectors"`
	}
	if err := json.Unmarshal(raw, &golden); err != nil {
		t.Fatal(err)
	}
	if len(golden.Vectors) < 300 {
		t.Fatalf("expected at least 300 golden vectors, got %d", len(golden.Vectors))
	}
	for _, v := range golden.Vectors {
		t.Run(v.Name, func(t *testing.T) {
			encoded, err := json.Marshal(computeCore(v.Input))
			if err != nil {
				t.Fatal(err)
			}
			var got map[string]json.RawMessage
			if err := json.Unmarshal(encoded, &got); err != nil {
				t.Fatal(err)
			}
			for key, want := range v.Lean {
				if leanInputEcho[key] {
					continue
				}
				g, ok := got[key]
				if !ok {
					t.Errorf("Lean field %q has no Go counterpart", key)
					continue
				}
				if string(g) != string(want) {
					t.Errorf("%s: Go %s, Lean %s", key, g, want)
				}
			}
		})
	}
}

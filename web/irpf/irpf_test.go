package irpf

import (
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"
	"testing"
)

func TestUnitKeyTheorems(t *testing.T) {
	// Theorem 8: SMI reference worker -> exact 0 tax, baseGeneral == 5550 €, mustFile == false.
	smi := Compute(IrpfInput{Salary: 15876, SS: 1024, Age: 35, Payers: 1})
	if smi.BaseGeneralCents != 555000 {
		t.Fatalf("SMI baseGeneral = %d, want 555000", smi.BaseGeneralCents)
	}
	if smi.TotalTaxCents != 0 {
		t.Fatalf("SMI totalTax = %d, want 0", smi.TotalTaxCents)
	}
	if smi.MustFile {
		t.Fatalf("SMI mustFile = true, want false")
	}

	// Theorem 7: Art. 20 taper marginal rate spike (18,400 -> 18,500 = +66.00 € = 6600 bps).
	taper := Compute(IrpfInput{Salary: 18400, SS: 1000, Age: 35, Payers: 1})
	if !taper.InArt20Taper {
		t.Fatalf("18400 worker should be inArt20Taper")
	}
	if taper.MarginalRateBps != 6600 {
		t.Fatalf("18400 marginalRateBps = %d, want 6600", taper.MarginalRateBps)
	}

	// Band (b) 19% bracket: 16,500 -> 16,600 = +52.24 € = 5224 bps.
	taper165 := Compute(IrpfInput{Salary: 16500, SS: 1000, Age: 35, Payers: 1})
	if taper165.MarginalRateBps != 5224 {
		t.Fatalf("16500 marginalRateBps = %d, want 5224", taper165.MarginalRateBps)
	}

	// Band (c) 24% bracket: 19,500 -> 19,600 = +51.36 € = 5136 bps.
	taper195 := Compute(IrpfInput{Salary: 19500, SS: 1000, Age: 35, Payers: 1})
	if taper195.MarginalRateBps != 5136 {
		t.Fatalf("19500 marginalRateBps = %d, want 5136", taper195.MarginalRateBps)
	}

	// Normalization clamps negatives, under3 <= children, payers >= 1.
	norm := (IrpfInput{Salary: -100, SS: -50, Children: 1, Under3: 5, Payers: 0}).Normalize()
	if norm.Salary != 0 || norm.SS != 0 || norm.Under3 != 1 || norm.Payers != 1 {
		t.Fatalf("unexpected normalization: %+v", norm)
	}
}

func TestFormatHelpers(t *testing.T) {
	if got := FormatEuros(1234567); got != "12.345,67 €" {
		t.Fatalf("FormatEuros(1234567) = %q, want %q", got, "12.345,67 €")
	}
	if got := FormatEuros(0); got != "0,00 €" {
		t.Fatalf("FormatEuros(0) = %q, want %q", got, "0,00 €")
	}
	if got := FormatRateBps(1950); got != "19,50%" {
		t.Fatalf("FormatRateBps(1950) = %q, want %q", got, "19,50%")
	}
	if got := FormatRateBps(6600); got != "66,00%" {
		t.Fatalf("FormatRateBps(6600) = %q, want %q", got, "66,00%")
	}
}

func TestBuildCurveIncludesCurrentSalaryAndSpike(t *testing.T) {
	in := IrpfInput{Salary: 18400, SS: 1000, Age: 35, Payers: 1}
	curve := BuildCurve(in)
	if len(curve) < 40 {
		t.Fatalf("expected >= 40 curve points, got %d", len(curve))
	}
	foundSpike := false
	for _, pt := range curve {
		if pt.GrossEuros == 18400 && pt.MarginalRateBps == 6600 {
			foundSpike = true
			break
		}
	}
	if !foundSpike {
		t.Fatalf("curve missing 18400 € 6600 bps Art. 20 taper spike")
	}
}

type leanParsed struct {
	art19Cents       int64
	art20Cents       int64
	baseGenCents     int64
	baseSavCents     int64
	minimoTotalCents int64
	minimoGenCents   int64
	minimoSavCents   int64
	stateGenCents    int64
	regGenCents      int64
	stateSavCents    int64
	regSavCents      int64
	totalTaxCents    int64
	effGrossBps      int64
	effBasesBps      int64
	mustFile         bool
}

var (
	euroRe = regexp.MustCompile(`([0-9.]+),([0-9]{2}) €`)
	rateRe = regexp.MustCompile(`([0-9]+),([0-9]{2})%`)
)

func parseEuroCents(t *testing.T, s string) int64 {
	t.Helper()
	m := euroRe.FindStringSubmatch(s)
	if m == nil {
		t.Fatalf("could not parse euro amount from %q", s)
	}
	whole, err := strconv.ParseInt(strings.ReplaceAll(m[1], ".", ""), 10, 64)
	if err != nil {
		t.Fatalf("parse whole euros %q: %v", m[1], err)
	}
	frac, err := strconv.ParseInt(m[2], 10, 64)
	if err != nil {
		t.Fatalf("parse frac euros %q: %v", m[2], err)
	}
	return whole*100 + frac
}

func parseAllEuroCents(t *testing.T, s string) []int64 {
	t.Helper()
	matches := euroRe.FindAllStringSubmatch(s, -1)
	out := make([]int64, 0, len(matches))
	for _, m := range matches {
		whole, err := strconv.ParseInt(strings.ReplaceAll(m[1], ".", ""), 10, 64)
		if err != nil {
			t.Fatalf("parse whole euros %q: %v", m[1], err)
		}
		frac, err := strconv.ParseInt(m[2], 10, 64)
		if err != nil {
			t.Fatalf("parse frac euros %q: %v", m[2], err)
		}
		out = append(out, whole*100+frac)
	}
	return out
}

func parseRateBps(t *testing.T, s string) int64 {
	t.Helper()
	m := rateRe.FindStringSubmatch(s)
	if m == nil {
		t.Fatalf("could not parse rate from %q", s)
	}
	whole, err := strconv.ParseInt(m[1], 10, 64)
	if err != nil {
		t.Fatalf("parse rate whole %q: %v", m[1], err)
	}
	frac, err := strconv.ParseInt(m[2], 10, 64)
	if err != nil {
		t.Fatalf("parse rate frac %q: %v", m[2], err)
	}
	return whole*100 + frac
}

func parseLeanOutput(t *testing.T, output string) leanParsed {
	t.Helper()
	var p leanParsed
	for line := range strings.SplitSeq(output, "\n") {
		line = strings.TrimSpace(line)
		switch {
		case strings.HasPrefix(line, "Art. 19 Deductible Exp"):
			p.art19Cents = parseEuroCents(t, line)
		case strings.HasPrefix(line, "Art. 20 Work Reduction"):
			p.art20Cents = parseEuroCents(t, line)
		case strings.HasPrefix(line, "Base Liquidable General"):
			p.baseGenCents = parseEuroCents(t, line)
		case strings.HasPrefix(line, "Base Liquidable Ahorro"):
			p.baseSavCents = parseEuroCents(t, line)
		case strings.HasPrefix(line, "Mínimo Personal/Fam."):
			vals := parseAllEuroCents(t, line)
			if len(vals) != 3 {
				t.Fatalf("expected 3 euro amounts in minimo line %q, got %d", line, len(vals))
			}
			p.minimoTotalCents = vals[0]
			p.minimoGenCents = vals[1]
			p.minimoSavCents = vals[2]
		case strings.HasPrefix(line, "Cuota General Estatal"):
			p.stateGenCents = parseEuroCents(t, line)
		case strings.HasPrefix(line, "Cuota General Auton."):
			p.regGenCents = parseEuroCents(t, line)
		case strings.HasPrefix(line, "Cuota Ahorro (Est+Aut)"):
			vals := parseAllEuroCents(t, line)
			if len(vals) != 3 {
				t.Fatalf("expected 3 euro amounts in ahorro line %q, got %d", line, len(vals))
			}
			p.stateSavCents = vals[1]
			p.regSavCents = vals[2]
		case strings.HasPrefix(line, "TOTAL CUOTA ÍNTEGRA"):
			p.totalTaxCents = parseEuroCents(t, line)
		case strings.HasPrefix(line, "Effective Rate (Gross)"):
			p.effGrossBps = parseRateBps(t, line)
		case strings.HasPrefix(line, "Effective Rate (Bases)"):
			p.effBasesBps = parseRateBps(t, line)
		case strings.HasPrefix(line, "Must File Return (A96)"):
			p.mustFile = strings.HasSuffix(line, "YES")
		}
	}
	return p
}

func findTaxCalcBinary() string {
	candidates := []string{
		"/home/jose/.t3/projects/spanish-law-lean/.lake/build/bin/taxcalc",
		filepath.Join("..", "..", ".lake", "build", "bin", "taxcalc"),
	}
	for _, c := range candidates {
		if info, err := os.Stat(c); err == nil && !info.IsDir() {
			return c
		}
	}
	return ""
}

// TestDifferentialEquivalenceWithLean4 runs the compiled Lean 4 `taxcalc` binary
// on 14 diverse Spanish taxpayer scenarios and asserts exact 0-cent agreement on
// every single field of IrpfResult.
func TestDifferentialEquivalenceWithLean4(t *testing.T) {
	bin := findTaxCalcBinary()
	if bin == "" {
		t.Skip("Lean 4 taxcalc binary not found (expected outside repo / inside container)")
	}

	scenarios := []struct {
		name  string
		input IrpfInput
	}{
		{
			name:  "SMI_15876",
			input: IrpfInput{Salary: 15876, SS: 1024, Age: 35, Payers: 1},
		},
		{
			name:  "Art20_taper_18400",
			input: IrpfInput{Salary: 18400, SS: 1000, Age: 35, Payers: 1},
		},
		{
			name:  "Art20_taper_18500",
			input: IrpfInput{Salary: 18500, SS: 1000, Age: 35, Payers: 1},
		},
		{
			name:  "Art20_band_b_16500",
			input: IrpfInput{Salary: 16500, SS: 1000, Age: 35, Payers: 1},
		},
		{
			name:  "Art20_band_c_19500",
			input: IrpfInput{Salary: 19500, SS: 1000, Age: 35, Payers: 1},
		},
		{
			name:  "Single_35000",
			input: IrpfInput{Salary: 35000, SS: 2258, Age: 35, Payers: 1},
		},
		{
			name:  "Family_45000_2kids_5k_savings",
			input: IrpfInput{Salary: 45000, SS: 2900, Savings: 5000, Children: 2, Age: 40, Payers: 1},
		},
		{
			name:  "Family_60000_2kids_1under3_10k_savings",
			input: IrpfInput{Salary: 60000, SS: 3600, Savings: 10000, Children: 2, Under3: 1, Age: 38, Payers: 1},
		},
		{
			name:  "HighEarner_350000_80k_savings",
			input: IrpfInput{Salary: 350000, SS: 3800, Savings: 80000, Age: 48, Payers: 1},
		},
		{
			name:  "Senior_age68",
			input: IrpfInput{Salary: 28000, SS: 0, Savings: 4000, Age: 68, Payers: 1},
		},
		{
			name:  "Senior_age78_low_work_savings_overflow",
			input: IrpfInput{Salary: 8000, SS: 0, Savings: 12000, Age: 78, Payers: 1},
		},
		{
			name:  "Two_payers_17000_second_2500",
			input: IrpfInput{Salary: 17000, SS: 1100, Age: 30, Payers: 2, SecondPayer: 2500},
		},
		{
			name:  "Large_family_4kids_2under3_other_income",
			input: IrpfInput{Salary: 52000, SS: 3200, Other: 7000, Savings: 3000, Children: 4, Under3: 2, Age: 42, Payers: 1},
		},
		{
			name:  "Ultra_savings_350k_above_top_ahorro_bracket",
			input: IrpfInput{Salary: 0, Other: 2000, Savings: 350000, Age: 55, Payers: 1},
		},
	}

	for _, sc := range scenarios {
		t.Run(sc.name, func(t *testing.T) {
			in := sc.input
			args := []string{
				"--salary", strconv.Itoa(in.Salary),
				"--ss", strconv.Itoa(in.SS),
				"--other", strconv.Itoa(in.Other),
				"--savings", strconv.Itoa(in.Savings),
				"--children", strconv.Itoa(in.Children),
				"--under3", strconv.Itoa(in.Under3),
				"--age", strconv.Itoa(in.Age),
				"--payers", strconv.Itoa(in.Payers),
				"--second-payer", strconv.Itoa(in.SecondPayer),
			}
			out, err := exec.Command(bin, args...).CombinedOutput()
			if err != nil {
				t.Fatalf("taxcalc failed: %v\noutput: %s", err, string(out))
			}

			want := parseLeanOutput(t, string(out))
			got := Compute(in)

			if got.Art19ExpensesCents != want.art19Cents {
				t.Errorf("Art19ExpensesCents = %d, Lean = %d", got.Art19ExpensesCents, want.art19Cents)
			}
			if got.Art20ReductionCents != want.art20Cents {
				t.Errorf("Art20ReductionCents = %d, Lean = %d", got.Art20ReductionCents, want.art20Cents)
			}
			if got.BaseGeneralCents != want.baseGenCents {
				t.Errorf("BaseGeneralCents = %d, Lean = %d", got.BaseGeneralCents, want.baseGenCents)
			}
			if got.BaseSavingsCents != want.baseSavCents {
				t.Errorf("BaseSavingsCents = %d, Lean = %d", got.BaseSavingsCents, want.baseSavCents)
			}
			if got.MinimoTotalCents != want.minimoTotalCents {
				t.Errorf("MinimoTotalCents = %d, Lean = %d", got.MinimoTotalCents, want.minimoTotalCents)
			}
			if got.MinimoGeneralCents != want.minimoGenCents {
				t.Errorf("MinimoGeneralCents = %d, Lean = %d", got.MinimoGeneralCents, want.minimoGenCents)
			}
			if got.MinimoSavingsCents != want.minimoSavCents {
				t.Errorf("MinimoSavingsCents = %d, Lean = %d", got.MinimoSavingsCents, want.minimoSavCents)
			}
			if got.StateGeneralTaxCents != want.stateGenCents {
				t.Errorf("StateGeneralTaxCents = %d, Lean = %d", got.StateGeneralTaxCents, want.stateGenCents)
			}
			if got.RegionalGeneralTaxCents != want.regGenCents {
				t.Errorf("RegionalGeneralTaxCents = %d, Lean = %d", got.RegionalGeneralTaxCents, want.regGenCents)
			}
			if got.StateSavingsTaxCents != want.stateSavCents {
				t.Errorf("StateSavingsTaxCents = %d, Lean = %d", got.StateSavingsTaxCents, want.stateSavCents)
			}
			if got.RegionalSavingsTaxCents != want.regSavCents {
				t.Errorf("RegionalSavingsTaxCents = %d, Lean = %d", got.RegionalSavingsTaxCents, want.regSavCents)
			}
			if got.TotalTaxCents != want.totalTaxCents {
				t.Errorf("TotalTaxCents = %d, Lean = %d", got.TotalTaxCents, want.totalTaxCents)
			}
			if got.EffectiveRateGrossBps != want.effGrossBps {
				t.Errorf("EffectiveRateGrossBps = %d, Lean = %d", got.EffectiveRateGrossBps, want.effGrossBps)
			}
			if got.EffectiveRateBasesBps != want.effBasesBps {
				t.Errorf("EffectiveRateBasesBps = %d, Lean = %d", got.EffectiveRateBasesBps, want.effBasesBps)
			}
			if got.MustFile != want.mustFile {
				t.Errorf("MustFile = %v, Lean = %v", got.MustFile, want.mustFile)
			}
		})
	}
}

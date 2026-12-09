// Package irpf implements exact integer euro-cent Spanish IRPF (Ley 35/2006,
// BOE-A-2006-20764, live 2026 text) arithmetic differentially verified against
// the Lean 4 TaxCalc.Irpf kernel model.
package irpf

import (
	"fmt"
	"slices"
	"strconv"
	"strings"
)

// Bracket mirrors TaxCalc.Bracket from TaxCalc/Money.lean.
type Bracket struct {
	HasUpper bool
	UpTo     int64 // cumulative ceiling in cents when HasUpper is true
	RateBps  int64 // rate in basis points (10000 = 100.00%)
}

// IrpfInput holds taxpayer inputs in whole euros (matching the Lean CLI & JSON contract).
type IrpfInput struct {
	Salary      int `json:"salary"`
	SS          int `json:"ss"`
	Other       int `json:"other"`
	Savings     int `json:"savings"`
	Children    int `json:"children"`
	Under3      int `json:"under3"`
	Age         int `json:"age"`
	Payers      int `json:"payers"`
	SecondPayer int `json:"secondPayer"`
}

// IrpfResult holds the complete itemized IRPF settlement in exact euro cents
// and basis points, plus Spanish-formatted display strings.
type IrpfResult struct {
	GrossWorkCents          int64 `json:"grossWorkCents"`
	OtherGeneralCents       int64 `json:"otherGeneralCents"`
	SavingsCents            int64 `json:"savingsCents"`
	SocialSecurityCents     int64 `json:"socialSecurityCents"`
	Art19ExpensesCents      int64 `json:"art19ExpensesCents"`
	Art20ReductionCents     int64 `json:"art20ReductionCents"`
	BaseGeneralCents        int64 `json:"baseGeneralCents"`
	BaseSavingsCents        int64 `json:"baseSavingsCents"`
	MinimoTotalCents        int64 `json:"minimoTotalCents"`
	MinimoGeneralCents      int64 `json:"minimoGeneralCents"`
	MinimoSavingsCents      int64 `json:"minimoSavingsCents"`
	StateGeneralTaxCents    int64 `json:"stateGeneralTaxCents"`
	RegionalGeneralTaxCents int64 `json:"regionalGeneralTaxCents"`
	StateSavingsTaxCents    int64 `json:"stateSavingsTaxCents"`
	RegionalSavingsTaxCents int64 `json:"regionalSavingsTaxCents"`
	TotalTaxCents           int64 `json:"totalTaxCents"`
	NetIncomeCents          int64 `json:"netIncomeCents"`
	EffectiveRateGrossBps   int64 `json:"effectiveRateGrossBps"`
	EffectiveRateBasesBps   int64 `json:"effectiveRateBasesBps"`
	MarginalRateBps         int64 `json:"marginalRateBps"`
	MustFile                bool  `json:"mustFile"`
	InArt20Taper            bool  `json:"inArt20Taper"`

	// Formatted Spanish euro & percentage helpers matching TaxCalc/Money.lean.
	TotalTaxFormatted           string `json:"totalTaxFormatted"`
	NetIncomeFormatted          string `json:"netIncomeFormatted"`
	EffectiveRateGrossFormatted string `json:"effectiveRateGrossFormatted"`
	EffectiveRateBasesFormatted string `json:"effectiveRateBasesFormatted"`
	MarginalRateFormatted       string `json:"marginalRateFormatted"`
}

// CurvePoint represents a single point on the effective/marginal rate curve.
type CurvePoint struct {
	GrossEuros       int   `json:"grossEuros"`
	TotalTaxCents    int64 `json:"totalTaxCents"`
	EffectiveRateBps int64 `json:"effectiveRateBps"`
	MarginalRateBps  int64 `json:"marginalRateBps"`
}

// IrpfPreset defines a canonical taxpayer scenario shown in the UI.
type IrpfPreset struct {
	ID       string    `json:"id"`
	Label    string    `json:"label"`
	Subtitle string    `json:"subtitle"`
	Input    IrpfInput `json:"input"`
}

// TheoremInfo describes a kernel-verified Lean 4 theorem.
type TheoremInfo struct {
	Name    string `json:"name"`
	Module  string `json:"module"`
	Axioms  string `json:"axioms"`
	Summary string `json:"summary"`
}

// Statutory scales from live 2026 BOE XML (BOE-A-2006-20764), verbatim from TaxCalc/Irpf.lean.
var (
	// Art. 63.1 Ley 35/2006 (BOE-A-2020-17339): 9.50% - 24.50%.
	escalaEstatalGeneral = []Bracket{
		{HasUpper: true, UpTo: euros(12450), RateBps: 950},
		{HasUpper: true, UpTo: euros(20200), RateBps: 1200},
		{HasUpper: true, UpTo: euros(35200), RateBps: 1500},
		{HasUpper: true, UpTo: euros(60000), RateBps: 1850},
		{HasUpper: true, UpTo: euros(300000), RateBps: 2250},
		{HasUpper: false, RateBps: 2450},
	}

	// Art. 74 & Art. 65 Ley 35/2006 (BOE-A-2014-12327): 9.50% - 22.50%.
	escalaAutonomicaGeneral = []Bracket{
		{HasUpper: true, UpTo: euros(12450), RateBps: 950},
		{HasUpper: true, UpTo: euros(20200), RateBps: 1200},
		{HasUpper: true, UpTo: euros(35200), RateBps: 1500},
		{HasUpper: true, UpTo: euros(60000), RateBps: 1850},
		{HasUpper: false, RateBps: 2250},
	}

	// Art. 66.1 Ley 35/2006 (Ley 7/2024 DF 7, BOE-A-2024-26694): 9.50% - 15.00%.
	escalaEstatalAhorro = []Bracket{
		{HasUpper: true, UpTo: euros(6000), RateBps: 950},
		{HasUpper: true, UpTo: euros(50000), RateBps: 1050},
		{HasUpper: true, UpTo: euros(200000), RateBps: 1150},
		{HasUpper: true, UpTo: euros(300000), RateBps: 1350},
		{HasUpper: false, RateBps: 1500},
	}

	// Art. 76 Ley 35/2006 (Ley 7/2024 DF 7, BOE-A-2024-26694): 9.50% - 15.00%.
	escalaAutonomicaAhorro = []Bracket{
		{HasUpper: true, UpTo: euros(6000), RateBps: 950},
		{HasUpper: true, UpTo: euros(50000), RateBps: 1050},
		{HasUpper: true, UpTo: euros(200000), RateBps: 1150},
		{HasUpper: true, UpTo: euros(300000), RateBps: 1350},
		{HasUpper: false, RateBps: 1500},
	}
)

// DefaultInput returns the canonical initial calculator profile (€35,000 single worker).
func DefaultInput() IrpfInput {
	return IrpfInput{
		Salary:      35000,
		SS:          2258,
		Other:       0,
		Savings:     0,
		Children:    0,
		Under3:      0,
		Age:         35,
		Payers:      1,
		SecondPayer: 0,
	}
}

// Normalize clamps negative amounts to 0, under3 <= children, and payers >= 1.
func (in IrpfInput) Normalize() IrpfInput {
	if in.Salary < 0 {
		in.Salary = 0
	}
	if in.SS < 0 {
		in.SS = 0
	}
	if in.Other < 0 {
		in.Other = 0
	}
	if in.Savings < 0 {
		in.Savings = 0
	}
	if in.Children < 0 {
		in.Children = 0
	}
	if in.Under3 < 0 {
		in.Under3 = 0
	}
	if in.Under3 > in.Children {
		in.Under3 = in.Children
	}
	if in.Age < 0 {
		in.Age = 0
	}
	if in.Payers < 1 {
		in.Payers = 1
	}
	if in.SecondPayer < 0 {
		in.SecondPayer = 0
	}
	return in
}

func euros(n int) int64 {
	return int64(n) * 100
}

func eurosCents(e, c int64) int64 {
	return e*100 + c
}

// satSub mirrors Lean Nat subtraction (clamped at 0).
func satSub(a, b int64) int64 {
	if a <= b {
		return 0
	}
	return a - b
}

// applyRate mirrors TaxCalc.applyRate: exact integer floor division by 10000.
func applyRate(amount, bps int64) int64 {
	return (amount * bps) / 10000
}

// effectiveRateBps mirrors TaxCalc.effectiveRateBps.
func effectiveRateBps(tax, base int64) int64 {
	if base == 0 {
		return 0
	}
	return (tax * 10000) / base
}

func applyScaleFrom(lower int64, scale []Bracket, base int64) int64 {
	if len(scale) == 0 || base <= lower {
		return 0
	}
	b := scale[0]
	if !b.HasUpper {
		return applyRate(base-lower, b.RateBps)
	}
	if b.UpTo <= lower {
		return applyScaleFrom(lower, scale[1:], base)
	}
	slice := min(base, b.UpTo) - lower
	return applyRate(slice, b.RateBps) + applyScaleFrom(b.UpTo, scale[1:], base)
}

func applyScale(scale []Bracket, base int64) int64 {
	return applyScaleFrom(0, scale, base)
}

func cuotaFromScale(scale []Bracket, base, minimo int64) int64 {
	return satSub(applyScale(scale, base), applyScale(scale, minimo))
}

// art20RawReduction mirrors TaxCalc.art20RawReduction (BOE-A-2024-12944, RDL 4/2024).
func art20RawReduction(rntPrevio int64) int64 {
	if rntPrevio <= euros(14852) {
		return euros(7302)
	}
	if rntPrevio <= eurosCents(17673, 52) {
		return satSub(euros(7302), ((rntPrevio-euros(14852))*175)/100)
	}
	if rntPrevio < eurosCents(19747, 50) {
		return satSub(eurosCents(2364, 34), ((rntPrevio-eurosCents(17673, 52))*114)/100)
	}
	return 0
}

func minimoContribuyente(age int) int64 {
	total := euros(5550)
	if age >= 65 {
		total += euros(1150)
	}
	if age >= 75 {
		total += euros(1400)
	}
	return total
}

func childAllowance(k int) int64 {
	switch k {
	case 0:
		return 0
	case 1:
		return euros(2400)
	case 2:
		return euros(2700)
	case 3:
		return euros(4000)
	default:
		return euros(4500)
	}
}

func minimoDescendientes(numChildren, childrenUnder3 int) int64 {
	var base int64
	for k := 1; k <= numChildren; k++ {
		base += childAllowance(k)
	}
	return base + int64(min(childrenUnder3, numChildren))*euros(2800)
}

func workFilingThreshold(payers int, secondPayerCents int64) int64 {
	if payers > 1 && secondPayerCents > euros(1500) {
		return euros(15876)
	}
	return euros(22000)
}

func mustFileReturn(grossWork, otherGeneral, savings int64, payers int, secondPayer int64) bool {
	totalGross := grossWork + otherGeneral + savings
	if totalGross <= euros(1000) {
		return false
	}
	return grossWork > workFilingThreshold(payers, secondPayer) ||
		savings > euros(1600) ||
		otherGeneral > euros(1000)
}

func computeCore(in IrpfInput) IrpfResult {
	in = in.Normalize()

	grossWork := euros(in.Salary)
	otherGen := euros(in.Other)
	savings := euros(in.Savings)
	ss := euros(in.SS)
	secondPayer := euros(in.SecondPayer)

	grossTotal := grossWork + otherGen + savings

	// Art. 19 deductible work expenses.
	rntPrevio := satSub(grossWork, ss)
	otherArt19f := min(euros(2000), rntPrevio)
	dedExp := min(grossWork, ss) + otherArt19f
	netPreArt20 := satSub(rntPrevio, otherArt19f)

	// Art. 20 work income reduction.
	nonWork := otherGen + savings
	var red20 int64
	inTaper := false
	if nonWork <= euros(6500) {
		red20 = min(netPreArt20, art20RawReduction(rntPrevio))
		if rntPrevio > euros(14852) && rntPrevio < eurosCents(19747, 50) {
			inTaper = true
		}
	}

	netWork := satSub(netPreArt20, red20)
	baseGen := netWork + otherGen
	baseSav := savings

	// Arts. 56-58 personal & family minimum.
	mpf := minimoContribuyente(in.Age) + minimoDescendientes(in.Children, in.Under3)
	minGen := min(baseGen, mpf)
	minSav := min(baseSav, satSub(mpf, baseGen))

	// Arts. 63, 74/65, 66, 76 quotas.
	stGen := cuotaFromScale(escalaEstatalGeneral, baseGen, minGen)
	regGen := cuotaFromScale(escalaAutonomicaGeneral, baseGen, minGen)
	stSav := cuotaFromScale(escalaEstatalAhorro, baseSav, minSav)
	regSav := cuotaFromScale(escalaAutonomicaAhorro, baseSav, minSav)

	totalTax := stGen + regGen + stSav + regSav
	netIncome := satSub(grossTotal, totalTax+min(grossWork, ss))
	effGross := effectiveRateBps(totalTax, grossTotal)
	effBases := effectiveRateBps(totalTax, baseGen+baseSav)
	mustFile := mustFileReturn(grossWork, otherGen, savings, in.Payers, secondPayer)

	return IrpfResult{
		GrossWorkCents:              grossWork,
		OtherGeneralCents:           otherGen,
		SavingsCents:                savings,
		SocialSecurityCents:         ss,
		Art19ExpensesCents:          dedExp,
		Art20ReductionCents:         red20,
		BaseGeneralCents:            baseGen,
		BaseSavingsCents:            baseSav,
		MinimoTotalCents:            mpf,
		MinimoGeneralCents:          minGen,
		MinimoSavingsCents:          minSav,
		StateGeneralTaxCents:        stGen,
		RegionalGeneralTaxCents:     regGen,
		StateSavingsTaxCents:        stSav,
		RegionalSavingsTaxCents:     regSav,
		TotalTaxCents:               totalTax,
		NetIncomeCents:              netIncome,
		EffectiveRateGrossBps:       effGross,
		EffectiveRateBasesBps:       effBases,
		MustFile:                    mustFile,
		InArt20Taper:                inTaper,
		TotalTaxFormatted:           FormatEuros(totalTax),
		NetIncomeFormatted:          FormatEuros(netIncome),
		EffectiveRateGrossFormatted: FormatRateBps(effGross),
		EffectiveRateBasesFormatted: FormatRateBps(effBases),
	}
}

// Compute evaluates the full Spanish IRPF settlement for in, including the exact
// +100 € gross-salary marginal rate in basis points.
func Compute(in IrpfInput) IrpfResult {
	in = in.Normalize()
	res := computeCore(in)

	next := in
	next.Salary = in.Salary + 100
	nextRes := computeCore(next)
	// +100 € = 10,000 cents, so delta in cents equals exact marginal rate in bps.
	res.MarginalRateBps = satSub(nextRes.TotalTaxCents, res.TotalTaxCents)
	res.MarginalRateFormatted = FormatRateBps(res.MarginalRateBps)
	return res
}

// BuildCurve computes an effective & marginal rate curve across gross work incomes,
// with fine sampling across the Art. 20 taper zone (14.500 € – 22.500 €) and always
// including the taxpayer's current salary.
func BuildCurve(in IrpfInput) []CurvePoint {
	in = in.Normalize()

	salaries := make([]int, 0, 120)
	for g := 0; g <= 14000; g += 1000 {
		salaries = append(salaries, g)
	}
	// Fine resolution through the Art. 20 clawback zone (salto del tipo marginal).
	for g := 14500; g <= 23000; g += 250 {
		salaries = append(salaries, g)
	}
	// Key exact statutory/theorem milestones.
	salaries = append(salaries, 15876, 18400, 18500)
	for g := 24000; g <= 70000; g += 2000 {
		salaries = append(salaries, g)
	}
	for g := 75000; g <= 120000; g += 5000 {
		salaries = append(salaries, g)
	}
	if in.Salary > 0 {
		salaries = append(salaries, in.Salary)
	}

	slices.Sort(salaries)
	salaries = slices.Compact(salaries)

	points := make([]CurvePoint, 0, len(salaries))
	for _, g := range salaries {
		sample := in
		sample.Salary = g
		if sample.SS > g {
			sample.SS = g
		}
		r := Compute(sample)
		points = append(points, CurvePoint{
			GrossEuros:       g,
			TotalTaxCents:    r.TotalTaxCents,
			EffectiveRateBps: r.EffectiveRateGrossBps,
			MarginalRateBps:  r.MarginalRateBps,
		})
	}
	return points
}

// FormatEuros formats cents in Spanish euro notation matching TaxCalc.formatEuros,
// e.g. 1234567 -> "12.345,67 €".
func FormatEuros(c int64) string {
	if c < 0 {
		return "-" + FormatEuros(-c)
	}
	whole := c / 100
	frac := c % 100
	return fmt.Sprintf("%s,%02d €", insertThousandsSep(strconv.FormatInt(whole, 10)), frac)
}

// FormatRateBps formats basis points in Spanish percentage notation matching
// TaxCalc.formatRateBps, e.g. 1950 -> "19,50%".
func FormatRateBps(bps int64) string {
	if bps < 0 {
		return "-" + FormatRateBps(-bps)
	}
	whole := bps / 100
	frac := bps % 100
	return fmt.Sprintf("%d,%02d%%", whole, frac)
}

func insertThousandsSep(s string) string {
	n := len(s)
	if n <= 3 {
		return s
	}
	var b strings.Builder
	b.Grow(n + n/3)
	rem := n % 3
	if rem > 0 {
		b.WriteString(s[:rem])
		if n > rem {
			b.WriteByte('.')
		}
	}
	for i := rem; i < n; i += 3 {
		if i > rem {
			b.WriteByte('.')
		}
		b.WriteString(s[i : i+3])
	}
	return b.String()
}

// Presets returns realistic Spanish taxpayer profiles matching TaxCalc/Demo.lean.
func Presets() []IrpfPreset {
	return []IrpfPreset{
		{
			ID:       "smi",
			Label:    "SMI · 15.876 €",
			Subtitle: "Cuota 0,00 €",
			Input: IrpfInput{
				Salary: 15876, SS: 1024, Age: 35, Payers: 1,
			},
		},
		{
			ID:       "taper",
			Label:    "Pico Art. 20 · 18.400 €",
			Subtitle: "Marginal del 66 %",
			Input: IrpfInput{
				Salary: 18400, SS: 1000, Age: 35, Payers: 1,
			},
		},
		{
			ID:       "single35k",
			Label:    "Soltero · 35.000 €",
			Subtitle: "Sin hijos",
			Input: IrpfInput{
				Salary: 35000, SS: 2258, Age: 35, Payers: 1,
			},
		},
		{
			ID:       "family60k",
			Label:    "Familia · 60.000 €",
			Subtitle: "2 hijos + 10k ahorro",
			Input: IrpfInput{
				Salary: 60000, SS: 3600, Savings: 10000, Children: 2, Under3: 1, Age: 40, Payers: 1,
			},
		},
		{
			ID:       "high350k",
			Label:    "Renta alta · 350.000 €",
			Subtitle: "Tramo máximo + 80k ahorro",
			Input: IrpfInput{
				Salary: 350000, SS: 3800, Savings: 80000, Age: 48, Payers: 1,
			},
		},
		{
			ID:       "senior78",
			Label:    "+75 años · 28.000 €",
			Subtitle: "Mínimo 8.100 €",
			Input: IrpfInput{
				Salary: 28000, SS: 0, Age: 78, Payers: 1,
			},
		},
	}
}

// Theorems returns metadata for the Lean 4 kernel-verified IRPF theorems in TaxCalc.Theorems.
func Theorems() []TheoremInfo {
	return []TheoremInfo{
		{
			Name:    "applyScale_monotone",
			Module:  "TaxCalc.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "Toda tarifa progresiva bien formada es monótona no decreciente: subir de tramo nunca provoca inversiones de cuota.",
		},
		{
			Name:    "applyScale_le_base",
			Module:  "TaxCalc.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "Ninguna escala progresiva con tipos marginales ≤ 100% puede generar una cuota superior a su base liquidable.",
		},
		{
			Name:    "cuotaGeneral_zero_below_minimo",
			Module:  "TaxCalc.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "Siempre que la base liquidable sea menor o igual que el mínimo personal y familiar, la cuota íntegra es exactamente 0,00 €.",
		},
		{
			Name:    "boe_scales_valid",
			Module:  "TaxCalc.Theorems",
			Axioms:  "Ninguno (decide +kernel)",
			Summary: "Valida en el núcleo las cuatro escalas vigentes del BOE 2026 (Arts. 63, 65/74, 66 y 76) y sus hitos acumulados al céntimo.",
		},
		{
			Name:    "totalTax_le_taxableBases",
			Module:  "TaxCalc.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "No confiscatoriedad (Art. 31.1 CE): para todo contribuyente posible, la cuota íntegra total nunca supera la suma de bases liquidables.",
		},
		{
			Name:    "totalTax_antitone_in_children",
			Module:  "TaxCalc.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "Añadir un descendiente a cargo nunca reduce el mínimo personal y familiar ni aumenta la cuota total de IRPF.",
		},
		{
			Name:    "art20_taper_elevated_marginal_rate",
			Module:  "TaxCalc.Theorems",
			Axioms:  "Ninguno (decide +kernel)",
			Summary: "Demostración constructiva del salto del tipo marginal (RDL 4/2024): de 18.400 € a 18.500 € brutos, +100 € suben el IRPF +66,00 € (66,00% > 47,00% máximo).",
		},
		{
			Name:    "smi_worker_zero_tax",
			Module:  "TaxCalc.Theorems",
			Axioms:  "Ninguno (decide +kernel)",
			Summary: "Verifica la ecuación de calibración del SMI (15.876 € brutos, 1.024 € SS): base general = 5.550 € = mínimo personal, cuota = 0,00 € y exento de declarar (Art. 96).",
		},
		{
			Name:    "universal_positive_irpf_above_minimo",
			Module:  "TaxCalc.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "Complemento positivo universal: para todo contribuyente y cualquier escala autonómica, si la base liquidable general supera el mínimo personal y familiar en ≥ 1,00 €, la cuota estatal (Art. 63) y total son estrictamente positivas.",
		},
	}
}

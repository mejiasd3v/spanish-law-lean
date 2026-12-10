package feature_test

import (
	"testing"

	"go.laravel.com/laraveltest"
	"go.laravel.com/webtest"

	"app/irpf"
	"app/tests"
)

func assertInertiaPage(t *testing.T, client *laraveltest.Client, path, component string) *webtest.Response {
	t.Helper()
	return client.Get(path).AssertOK().AssertInertia(component)
}

func TestHealthRouteRespondsOK(t *testing.T) {
	client := tests.New(t)
	client.Get("/up").AssertOK()
}

func TestHomePageRendersWithSummaryAndCalculators(t *testing.T) {
	client := tests.New(t)

	assertInertiaPage(t, client, "/", "Home").
		AssertProp("summary.laws_modelled", 32).
		AssertProp("summary.faults_total", 243).
		AssertProp("summary.faults_proved_in_lean", 36).
		AssertProp("calculators.0.slug", "irpf").
		AssertProp("calculators.0.status", "live")
}

func TestFaultsIndexRendersAllFaultsAndDeepLinkFilters(t *testing.T) {
	client := tests.New(t)

	assertInertiaPage(t, client, "/errores?law=IRPF&proved=true&q=art", "Faults/Index").
		AssertProp("summary.faults_total", 243).
		AssertProp("filters.law", "IRPF").
		AssertProp("filters.proved", "true").
		AssertProp("filters.q", "art")
}

func TestFaultsShowRendersKnownFaultAndReturns404ForUnknown(t *testing.T) {
	client := tests.New(t)

	// Known proved fault from faults.jsonl (LECrim a746 refToInactive).
	assertInertiaPage(t, client, "/errores/21e14cf3e56a", "Faults/Show").
		AssertProp("fault.id", "21e14cf3e56a").
		AssertProp("fault.site_code", "LECrim").
		AssertProp("fault.proved", true).
		AssertProp("law.code", "LECrim")

	// Unknown fault ID must 404.
	client.Get("/errores/does-not-exist").AssertNotFound()
}

func TestCalculatorsHubAndIrpfPageRender(t *testing.T) {
	client := tests.New(t)

	assertInertiaPage(t, client, "/calculadoras", "Calculators/Index").
		AssertProp("calculators.0.slug", "irpf")

	assertInertiaPage(t, client, "/calculadoras/irpf", "Calculators/Irpf").
		AssertProp("initialInput.salary", 35000).
		AssertProp("presets.0.id", "smi").
		AssertProp("theorems.0.module", "TaxCalc.Theorems")
}

func TestTitleXAndBillLintPagesRender(t *testing.T) {
	client := tests.New(t)

	assertInertiaPage(t, client, "/titulo-x", "TitleX/Show").
		AssertProp("reforms.0.year", 1992).
		AssertProp("reforms.3.year", 2026).
		AssertProp("protectedParts.0.id", "tituloPreliminar")

	assertInertiaPage(t, client, "/linter", "BillLint/Show").
		AssertProp("originalFaults.0.kind", "duplicateDesignation").
		AssertProp("bills.0.expediente", "621/000001")
}

func TestTaxMandatePageRendersVerifiedChainAndScenarios(t *testing.T) {
	client := tests.New(t)

	assertInertiaPage(t, client, "/deber-tributario", "TaxMandate/Show").
		AssertProp("stats.locsInForce", 110).
		AssertProp("stats.refsSound", 27).
		AssertProp("stats.statutes", 7).
		AssertProp("tiers.0.boeId", "BOE-A-1978-31229").
		AssertProp("scenarios.0.id", "typical_median").
		AssertProp("scenarios.0.irpfCents", 308556).
		AssertProp("scenarios.0.hasBindingMandate", true).
		// 18.400 €: cuota íntegra 1.336,68 € minus the 2026 DA 61.ª deduction, as proved in
		// TaxMandate.below_22k_exempt_from_filing_but_owes_irpf.
		AssertProp("scenarios.1.id", "under_22k_single").
		AssertProp("scenarios.1.irpfCents", 100699).
		AssertProp("scenarios.4.id", "emigrant").
		AssertProp("scenarios.4.hasBindingMandate", false).
		AssertProp("theorems.0.module", "TaxMandate.Corpus")
}

func TestAPISummaryAndFaultsFiltering(t *testing.T) {
	client := tests.New(t)

	client.GetJSON("/api/summary").
		AssertOK().
		AssertJSONPath("laws_modelled", 32).
		AssertJSONPath("faults_total", 243).
		AssertJSONPath("faults_proved_in_lean", 36)

	client.GetJSON("/api/faults").
		AssertOK().
		AssertJSONPath("total", 243).
		AssertJSONCount("faults", 243)

	client.GetJSON("/api/faults?proved=true").
		AssertOK().
		AssertJSONPath("total", 36).
		AssertJSONCount("faults", 36)

	client.GetJSON("/api/faults?law=IRPF").
		AssertOK().
		AssertJSONPath("total", 6).
		AssertJSONCount("faults", 6)

	client.GetJSON("/api/faults?kind=danglingRef").
		AssertOK().
		AssertJSONPath("total", 2).
		AssertJSONCount("faults", 2)
}

func TestAPIIrpfGetAndPostComputeExactSettlements(t *testing.T) {
	client := tests.New(t)

	type irpfAPIResp struct {
		Input  irpf.IrpfInput    `json:"input"`
		Result irpf.IrpfResult   `json:"result"`
		Curve  []irpf.CurvePoint `json:"curve"`
	}

	// GET with Art. 20 taper spike worker (18,400 € gross, 1,000 € SS -> 66.00% marginal).
	getResp := client.GetJSON("/api/calculators/irpf?salary=18400&ss=1000").
		AssertOK().
		JSON[irpfAPIResp]()

	if getResp.Input.Salary != 18400 || getResp.Input.SS != 1000 {
		t.Fatalf("GET input = %+v, want salary=18400 ss=1000", getResp.Input)
	}
	if !getResp.Result.InArt20Taper || getResp.Result.MarginalRateBps != 6600 {
		t.Fatalf("GET result = %+v, want inArt20Taper=true marginalRateBps=6600", getResp.Result)
	}
	if len(getResp.Curve) < 40 {
		t.Fatalf("GET curve length = %d, want >= 40", len(getResp.Curve))
	}

	// POST with SMI reference worker (15,876 € gross, 1,024 € SS -> exact 0 € tax).
	postResp := client.PostJSON("/api/calculators/irpf", map[string]any{
		"salary":      15876,
		"ss":          1024,
		"other":       0,
		"savings":     0,
		"children":    0,
		"under3":      0,
		"age":         35,
		"payers":      2,
		"secondPayer": 5000,
	}).AssertOK().JSON[irpfAPIResp]()

	if postResp.Result.TotalTaxCents != 0 {
		t.Fatalf("POST SMI totalTaxCents = %d, want 0", postResp.Result.TotalTaxCents)
	}
	if postResp.Result.BaseGeneralCents != 555000 {
		t.Fatalf("POST SMI baseGeneralCents = %d, want 555000", postResp.Result.BaseGeneralCents)
	}
	if postResp.Result.MustFile {
		t.Fatalf("POST SMI mustFile = true, want false")
	}

	// POST with negative & invalid under3 inputs -> safely clamped.
	clamped := client.PostJSON("/api/calculators/irpf", map[string]any{
		"salary":   -500,
		"children": 1,
		"under3":   9,
		"payers":   0,
	}).AssertOK().JSON[irpfAPIResp]()

	if clamped.Input.Salary != 0 || clamped.Input.Under3 != 1 || clamped.Input.Payers != 1 {
		t.Fatalf("POST clamping failed: %+v", clamped.Input)
	}
}

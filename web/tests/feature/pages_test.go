package feature_test

import (
	"testing"

	"app/tests"
)

func TestUnknownPagesRenderTheSpanishErrorPage(t *testing.T) {
	client := tests.New(t)

	for _, path := range []string{"/no-existe", "/errores/does-not-exist"} {
		client.Get(path).AssertNotFound().
			AssertInertia("Error").
			AssertProp("error.status", 404)
	}
}

func TestMethodPageSplitsFaultsByProofAndSource(t *testing.T) {
	client := tests.New(t)

	assertInertiaPage(t, client, "/metodo", "Method/Show").
		AssertProp("summary.faults_proved_in_lean", 36).
		AssertProp("summary.faults_recorded", 207).
		AssertProp("provedByKind.refToInactive", 20).
		AssertProp("provedByKind.duplicateDesignation", 13).
		AssertProp("recordedBySource.reading", 166).
		AssertProp("recordedBySource.annulledByTC", 30).
		AssertProp("recordedBySource.overlap", 11)
}

func TestTitleXTheoremsReportTheirActualAxioms(t *testing.T) {
	client := tests.New(t)

	assertInertiaPage(t, client, "/titulo-x", "TitleX/Show").
		AssertProp("theorems.0.name", "no_popular_initiative").
		AssertProp("theorems.0.axioms", "Ninguno").
		AssertProp("theorems.3.name", "literal_reading_two_step_loophole").
		AssertProp("theorems.3.axioms", "propext")
}

func TestPagesShareTheBOESnapshotOnlyWhenTheDataHasIt(t *testing.T) {
	client := tests.New(t)

	// web/data/summary.json does not export a snapshot yet.
	assertInertiaPage(t, client, "/", "Home").AssertProp("boeSnapshot", nil)
	client.GetJSON("/api/summary").AssertOK().AssertJSONMissingPath("snapshot")
}

func TestResponsesCarrySecurityHeadersAndCompressPages(t *testing.T) {
	client := tests.New(t)

	client.WithHeader("Accept-Encoding", "gzip").Get("/errores").AssertOK().
		AssertHeader("Content-Encoding", "gzip").
		AssertHeaderContains("Vary", "Accept-Encoding").
		AssertHeader("Referrer-Policy", "strict-origin-when-cross-origin").
		AssertHeaderPresent("Permissions-Policy").
		AssertHeaderMissing("Strict-Transport-Security")

	client.Get("/errores").AssertOK().AssertHeaderMissing("Content-Encoding")
	client.WithHeader("Accept-Encoding", "gzip;q=0").Get("/errores").AssertOK().
		AssertHeaderMissing("Content-Encoding")
}

package feature_test

import (
	"testing"

	"app/services"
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
	corpus := embeddedCorpus(t)
	proved := countFaults(corpus, isProved)
	provedOfKind := func(kind string) int {
		return countFaults(corpus, func(f services.Fault) bool { return f.Proved && f.Kind == kind })
	}
	recordedOfKind := func(kind string) int {
		return countFaults(corpus, func(f services.Fault) bool { return !f.Proved && f.Kind == kind })
	}

	assertInertiaPage(t, client, "/metodo", "Method/Show").
		AssertProp("summary.faults_proved_in_lean", proved).
		AssertProp("summary.faults_recorded", len(corpus.Faults)-proved).
		AssertProp("provedByKind.refToInactive", provedOfKind("refToInactive")).
		AssertProp("provedByKind.duplicateDesignation", provedOfKind("duplicateDesignation")).
		AssertProp("recordedBySource.annulledByTC", recordedOfKind("heldUnconstitutional")).
		AssertProp("recordedBySource.overlap", recordedOfKind("conflictingDefinition"))
}

func TestTitleXTheoremsReportTheirActualAxioms(t *testing.T) {
	client := tests.New(t)

	assertInertiaPage(t, client, "/titulo-x", "TitleX/Show").
		AssertProp("theorems.0.name", "no_popular_initiative").
		AssertProp("theorems.0.axioms", "Ninguno").
		AssertProp("theorems.3.name", "literal_reading_two_step_loophole").
		AssertProp("theorems.3.axioms", "propext")
}

func TestPagesShareTheBOESnapshotDates(t *testing.T) {
	client := tests.New(t)
	snapshot := embeddedCorpus(t).Summary.Snapshot
	if snapshot == nil {
		t.Fatal("web/data/summary.json has no snapshot: the BOE reuse terms require the update dates")
	}

	assertInertiaPage(t, client, "/", "Home").
		AssertProp("boeSnapshot.oldest_boe_update", snapshot.OldestBOEUpdate).
		AssertProp("boeSnapshot.newest_boe_update", snapshot.NewestBOEUpdate)
	client.GetJSON("/api/summary").AssertOK().
		AssertJSONPath("snapshot.newest_boe_update", snapshot.NewestBOEUpdate)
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

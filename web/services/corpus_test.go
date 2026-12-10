package services_test

import (
	"testing"

	"app/services"
)

const (
	corpusJSON = `[{"code":"CE","boe_id":"BOE-A-1978-31229","name":"Constitución Española","in_scope":true}]`
	billsJSON  = `{"bills":[]}`
	faultsJSON = `{"id":"abc","kind":"danglingRef","proved":true,"site_code":"CE"}` + "\n"
)

func TestParseCorpusReadsTheOptionalBOEUpdateDates(t *testing.T) {
	store, err := services.ParseCorpus(
		[]byte(`{"faults_total":1,"snapshot":{"oldest_boe_update":"2024-03-01","newest_boe_update":"2026-11-30"}}`),
		[]byte(`[{"code":"CE","boe_id":"BOE-A-1978-31229","boe_last_update":"2024-09-27"}]`),
		[]byte(billsJSON),
		[]byte(faultsJSON),
	)
	if err != nil {
		t.Fatal(err)
	}

	if store.Summary.Snapshot == nil || store.Summary.Snapshot.NewestBOEUpdate != "2026-11-30" ||
		store.Summary.Snapshot.OldestBOEUpdate != "2024-03-01" {
		t.Fatalf("snapshot = %+v, want 2024-03-01 to 2026-11-30", store.Summary.Snapshot)
	}
	if law, ok := store.LawByCode("ce"); !ok || law.BOELastUpdate != "2024-09-27" {
		t.Fatalf("law = %+v, want boe_last_update 2024-09-27", law)
	}
}

func TestParseCorpusAcceptsDataWithoutBOEUpdateDates(t *testing.T) {
	store, err := services.ParseCorpus([]byte(`{"faults_total":1}`), []byte(corpusJSON), []byte(billsJSON), []byte(faultsJSON))
	if err != nil {
		t.Fatal(err)
	}

	if store.Summary.Snapshot != nil {
		t.Fatalf("snapshot = %+v, want nil", store.Summary.Snapshot)
	}
	if law, _ := store.LawByCode("CE"); law.BOELastUpdate != "" {
		t.Fatalf("boe_last_update = %q, want empty", law.BOELastUpdate)
	}
	if _, ok := store.FaultByID("abc"); !ok {
		t.Fatal("fault abc not found")
	}
}

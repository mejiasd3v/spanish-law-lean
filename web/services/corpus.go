package services

import (
	"bufio"
	"bytes"
	"encoding/json"
	"fmt"
	"strings"

	"app/data"
)

// Fault matches a single record from web/data/faults.jsonl.
type Fault struct {
	ID           string         `json:"id"`
	Kind         string         `json:"kind"`
	Family       string         `json:"family"`
	Proved       bool           `json:"proved"`
	SiteBOE      string         `json:"site_boe"`
	SiteCode     string         `json:"site_code"`
	SiteKey      string         `json:"site_key"`
	SitePath     string         `json:"site_path"`
	SiteIdx      *int           `json:"site_idx"`
	Words        string         `json:"words"`
	Evidence     map[string]any `json:"evidence"`
	Note         string         `json:"note"`
	IntroducedBy string         `json:"introduced_by"`
}

// Summary matches web/data/summary.json.
type Summary struct {
	LawsModelled       int            `json:"laws_modelled"`
	LawsInScope        int            `json:"laws_in_scope"`
	ProvisionsTotal    int            `json:"provisions_total"`
	ProvisionsInForce  int            `json:"provisions_in_force"`
	SubdivisionsTotal  int            `json:"subdivisions_total"`
	ValidRefsProved    int            `json:"valid_refs_proved"`
	FaultsTotal        int            `json:"faults_total"`
	FaultsProvedInLean int            `json:"faults_proved_in_lean"`
	FaultsRecorded     int            `json:"faults_recorded"`
	ByFamily           map[string]int `json:"by_family"`
	ByKind             map[string]int `json:"by_kind"`
	ByLaw              map[string]int `json:"by_law"`
	// Snapshot is optional until the pipeline exports it.
	Snapshot *Snapshot `json:"snapshot,omitempty"`
}

// Snapshot holds the range of BOE "last update" dates across the corpus.
type Snapshot struct {
	OldestBOEUpdate string `json:"oldest_boe_update"`
	NewestBOEUpdate string `json:"newest_boe_update"`
}

// CorpusLaw matches an entry from web/data/corpus.json.
type CorpusLaw struct {
	Code              string `json:"code"`
	BoeID             string `json:"boe_id"`
	Name              string `json:"name"`
	Category          string `json:"category"`
	InScope           bool   `json:"in_scope"`
	URLELI            string `json:"url_eli"`
	Provisions        int    `json:"provisions"`
	ProvisionsInForce int    `json:"provisions_in_force"`
	Subdivisions      int    `json:"subdivisions"`
	RefsProved        int    `json:"refs_proved"`
	Faults            int    `json:"faults"`
	BOELastUpdate     string `json:"boe_last_update,omitempty"`
}

// Bill matches a parliamentary initiative entry in web/data/bills.json.
type Bill struct {
	Expediente        string `json:"expediente"`
	Tipo              string `json:"tipo"`
	Titulo            string `json:"titulo"`
	Situacion         string `json:"situacion"`
	Active            bool   `json:"active"`
	FechaPresentacion string `json:"fecha_presentacion"`
	Comision          string `json:"comision"`
	Legislatura       string `json:"legislatura"`
	URL               string `json:"url"`
	XMLURL            string `json:"xml_url"`
	EnmiendasXMLURL   string `json:"enmiendas_xml_url"`
	Chamber           string `json:"chamber"`
	Procedimiento     string `json:"procedimiento"`
}

// BillsDataset matches the top-level structure of web/data/bills.json.
type BillsDataset struct {
	FetchedAt        string `json:"fetched_at"`
	Source           string `json:"source"`
	SourceURL        string `json:"source_url"`
	CongresoEndpoint string `json:"congreso_endpoint"`
	CongresoNote     string `json:"congreso_note"`
	Legislatura      string `json:"legislatura"`
	TotalBills       int    `json:"total_bills"`
	ActiveBills      int    `json:"active_bills"`
	Bills            []Bill `json:"bills"`
}

// CorpusStore holds the immutable embedded EsLaw corpus parsed once at startup.
type CorpusStore struct {
	Summary      Summary
	Laws         []CorpusLaw
	Faults       []Fault
	BillsDataset BillsDataset

	lawsByCode map[string]CorpusLaw
	faultsByID map[string]Fault
}

// NewCorpusStore decodes the embedded JSON/JSONL corpus files into memory.
func NewCorpusStore() (*CorpusStore, error) {
	return ParseCorpus(data.SummaryJSON, data.CorpusJSON, data.BillsJSON, data.FaultsJSONL)
}

// ParseCorpus decodes corpus files in the formats that tools/sync_web_data.py writes.
func ParseCorpus(summaryJSON, corpusJSON, billsJSON, faultsJSONL []byte) (*CorpusStore, error) {
	store := &CorpusStore{
		lawsByCode: make(map[string]CorpusLaw),
		faultsByID: make(map[string]Fault),
	}

	if err := json.Unmarshal(summaryJSON, &store.Summary); err != nil {
		return nil, fmt.Errorf("services: decode summary.json: %w", err)
	}
	if err := json.Unmarshal(corpusJSON, &store.Laws); err != nil {
		return nil, fmt.Errorf("services: decode corpus.json: %w", err)
	}
	if err := json.Unmarshal(billsJSON, &store.BillsDataset); err != nil {
		return nil, fmt.Errorf("services: decode bills.json: %w", err)
	}
	if store.BillsDataset.Bills == nil {
		store.BillsDataset.Bills = []Bill{}
	}

	for _, law := range store.Laws {
		store.lawsByCode[strings.ToUpper(law.Code)] = law
	}

	scanner := bufio.NewScanner(bytes.NewReader(faultsJSONL))
	scanner.Buffer(make([]byte, 0, 64*1024), 4*1024*1024)
	store.Faults = make([]Fault, 0, store.Summary.FaultsTotal)
	for scanner.Scan() {
		line := bytes.TrimSpace(scanner.Bytes())
		if len(line) == 0 {
			continue
		}
		var f Fault
		if err := json.Unmarshal(line, &f); err != nil {
			return nil, fmt.Errorf("services: decode faults.jsonl: %w", err)
		}
		store.Faults = append(store.Faults, f)
		store.faultsByID[f.ID] = f
	}
	if err := scanner.Err(); err != nil {
		return nil, fmt.Errorf("services: scan faults.jsonl: %w", err)
	}

	return store, nil
}

// LawByCode looks up a law by short code (case-insensitive).
func (s *CorpusStore) LawByCode(code string) (CorpusLaw, bool) {
	law, ok := s.lawsByCode[strings.ToUpper(strings.TrimSpace(code))]
	return law, ok
}

// FaultByID looks up a fault by its 12-char hex ID.
func (s *CorpusStore) FaultByID(id string) (Fault, bool) {
	f, ok := s.faultsByID[strings.TrimSpace(id)]
	return f, ok
}

// FeaturedFaults picks up to limit representative kernel-proved faults across
// distinct laws and fault kinds for the landing page.
func (s *CorpusStore) FeaturedFaults(limit int) []Fault {
	if limit <= 0 {
		return []Fault{}
	}
	out := make([]Fault, 0, limit)
	seenID := make(map[string]bool, limit)
	seenLaw := make(map[string]bool, limit)

	// Pass 1: proved danglingRef and refToInactive across distinct laws.
	for _, wantKind := range []string{"danglingRef", "refToInactive", "duplicateDesignation", "punctuation"} {
		for _, f := range s.Faults {
			if len(out) >= limit {
				return out
			}
			if !f.Proved || f.Kind != wantKind || seenID[f.ID] || seenLaw[f.SiteCode] {
				continue
			}
			out = append(out, f)
			seenID[f.ID] = true
			seenLaw[f.SiteCode] = true
		}
	}

	// Pass 2: remaining proved faults.
	for _, f := range s.Faults {
		if len(out) >= limit {
			return out
		}
		if !f.Proved || seenID[f.ID] {
			continue
		}
		out = append(out, f)
		seenID[f.ID] = true
	}

	// Pass 3: fill with any remaining faults if needed.
	for _, f := range s.Faults {
		if len(out) >= limit {
			return out
		}
		if seenID[f.ID] {
			continue
		}
		out = append(out, f)
		seenID[f.ID] = true
	}
	return out
}

// RelatedFaults returns up to limit related faults, prioritizing other faults in
// the same law (proved first), then faults of the same kind.
func (s *CorpusStore) RelatedFaults(target Fault, limit int) []Fault {
	if limit <= 0 {
		return []Fault{}
	}
	out := make([]Fault, 0, limit)
	seen := map[string]bool{target.ID: true}

	addMatching := func(pred func(Fault) bool) {
		for _, f := range s.Faults {
			if len(out) >= limit {
				return
			}
			if seen[f.ID] || !pred(f) {
				continue
			}
			out = append(out, f)
			seen[f.ID] = true
		}
	}

	addMatching(func(f Fault) bool { return f.SiteCode == target.SiteCode && f.Proved })
	addMatching(func(f Fault) bool { return f.SiteCode == target.SiteCode })
	addMatching(func(f Fault) bool { return f.Kind == target.Kind && f.Proved })
	addMatching(func(f Fault) bool { return f.Kind == target.Kind })

	return out
}

// FilterFaults filters the corpus faults by optional query string, family, kind,
// law code/BOE ID, and proved status ("true" | "false").
func (s *CorpusStore) FilterFaults(q, family, kind, law, proved string) []Fault {
	q = strings.ToLower(strings.TrimSpace(q))
	family = strings.ToLower(strings.TrimSpace(family))
	kind = strings.ToLower(strings.TrimSpace(kind))
	law = strings.ToLower(strings.TrimSpace(law))
	proved = strings.ToLower(strings.TrimSpace(proved))

	var wantProved *bool
	switch proved {
	case "true", "1", "yes":
		b := true
		wantProved = &b
	case "false", "0", "no":
		b := false
		wantProved = &b
	}

	out := make([]Fault, 0)
	for _, f := range s.Faults {
		if family != "" && strings.ToLower(f.Family) != family {
			continue
		}
		if kind != "" && strings.ToLower(f.Kind) != kind {
			continue
		}
		if law != "" && strings.ToLower(f.SiteCode) != law && strings.ToLower(f.SiteBOE) != law {
			continue
		}
		if wantProved != nil && f.Proved != *wantProved {
			continue
		}
		if q != "" && !faultMatchesQuery(f, q) {
			continue
		}
		out = append(out, f)
	}
	return out
}

func faultMatchesQuery(f Fault, q string) bool {
	return strings.Contains(strings.ToLower(f.ID), q) ||
		strings.Contains(strings.ToLower(f.SiteCode), q) ||
		strings.Contains(strings.ToLower(f.SiteBOE), q) ||
		strings.Contains(strings.ToLower(f.SiteKey), q) ||
		strings.Contains(strings.ToLower(f.Kind), q) ||
		strings.Contains(strings.ToLower(f.Family), q) ||
		strings.Contains(strings.ToLower(f.Note), q) ||
		strings.Contains(strings.ToLower(f.Words), q) ||
		strings.Contains(strings.ToLower(f.IntroducedBy), q)
}

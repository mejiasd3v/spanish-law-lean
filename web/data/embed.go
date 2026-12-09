package data

import _ "embed"

//go:embed summary.json
var SummaryJSON []byte

//go:embed faults.jsonl
var FaultsJSONL []byte

//go:embed bills.json
var BillsJSON []byte

//go:embed corpus.json
var CorpusJSON []byte

package billlint

import (
	"go.laravel.com/inertia"
	"go.laravel.com/web"

	"app/services"
)

// BillLintFault matches the frontend BillLintFault contract and BillLint/DemoOriginal.lean.
type BillLintFault struct {
	Kind    string `json:"kind"`
	Site    string `json:"site"`
	Target  string `json:"target"`
	Message string `json:"message"`
	Fix     string `json:"fix"`
}

// Show renders the BillLint legislative linter demonstration and XV Legislatura bills feed.
func Show(r *web.Request) *web.Response {
	corpus := services.From(r).Corpus

	originalFaults := []BillLintFault{
		{
			Kind:    "duplicateDesignation",
			Site:    "Art. 1.Dos",
			Target:  "BOE-A-2015-10565/a35#1/i",
			Message: "La designación «1/i» ya existe en «BOE-A-2015-10565/a35» (LPACAP art. 35).",
			Fix:     "Añadir la letra «1/j» en lugar de duplicar la «1/i» existente.",
		},
		{
			Kind:    "designationGap",
			Site:    "Art. 1.Tres",
			Target:  "BOE-A-2015-10565/a53#4",
			Message: "Salto de numeración en «BOE-A-2015-10565/a53» (LPACAP art. 53): se añade «4» sin existir «3».",
			Fix:     "Designar el nuevo apartado como «3» para preservar la numeración correlativa.",
		},
		{
			Kind:    "missingWord",
			Site:    "Art. 2.Tres",
			Target:  "BOE-A-2000-323/a135#1",
			Message: "Redacción incompleta («previsto en el de la»): falta sustantivo («artículo»/«apartado») tras «previsto en el».",
			Fix:     "Restituir la cita completa: «previsto en el artículo 162 de la Ley 1/2000».",
		},
		{
			Kind:    "contradiction",
			Site:    "DF 2.1 / DT Única",
			Target:  "proyecto",
			Message: "Fechas de entrada en vigor contradictorias para «proyecto»: 2027-01-01 (DF 2.1) frente a 2026-07-01 (DT Única).",
			Fix:     "Armonizar ambas disposiciones de entrada en vigor al 2027-01-01.",
		},
		{
			Kind:    "danglingRef",
			Site:    "Art. 1.Uno",
			Target:  "BOE-A-2015-10565/a30#7",
			Message: "La referencia viva «LPACAP art. 31 → art. 30.7» queda huérfana tras suprimir «BOE-A-2015-10565/a30#7».",
			Fix:     "Sustituir la supresión por una nueva redacción (`replaceText`) que conserve vigente el apartado 30.7.",
		},
		{
			Kind:    "wrongReference",
			Site:    "Art. 2.Uno",
			Target:  "BOE-A-2000-323/a250#3",
			Message: "La referencia viva «LEC art. 249 → art. 250.3» sigue citando «3» en «BOE-A-2000-323/a250», renumerado a «4» sin disposición de concordancia.",
			Fix:     "Incorporar una disposición de concordancia (`DF 1.Uno` / `updateRef`) que actualice LEC art. 249 para remitir al nuevo art. 250.4.",
		},
		{
			Kind:    "refToInactive",
			Site:    "Art. 3.Uno",
			Target:  "BOE-A-1995-25444/a80",
			Message: "La referencia viva «CP art. 81 → art. 80» queda apuntando a un precepto suprimido («BOE-A-1995-25444/a80»).",
			Fix:     "Conservar vigente el art. 80 CP y actualizar únicamente su apartado 1 mediante `replaceText`.",
		},
	}

	// Proved empty in Lean 4 via BillLint.DemoRevised.revised_passes (decide +kernel).
	revisedFaults := []BillLintFault{}

	return inertia.Render("BillLint/Show", inertia.Props{
		"originalFaults": originalFaults,
		"revisedFaults":  revisedFaults,
		"bills":          corpus.BillsDataset.Bills,
		"billsMeta": map[string]any{
			"fetched_at":   corpus.BillsDataset.FetchedAt,
			"source":       corpus.BillsDataset.Source,
			"source_url":   corpus.BillsDataset.SourceURL,
			"legislatura":  corpus.BillsDataset.Legislatura,
			"total_bills":  corpus.BillsDataset.TotalBills,
			"active_bills": corpus.BillsDataset.ActiveBills,
		},
	})
}

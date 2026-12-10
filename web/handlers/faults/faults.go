package faults

import (
	"fmt"
	"net/http"
	"strings"

	"go.laravel.com/head"
	"go.laravel.com/inertia"
	"go.laravel.com/web"

	"app/services"
)

func readFilters(r *web.Request) map[string]string {
	q := r.URL.Query()
	return map[string]string{
		"q":      strings.TrimSpace(q.Get("q")),
		"family": strings.TrimSpace(q.Get("family")),
		"kind":   strings.TrimSpace(q.Get("kind")),
		"law":    strings.TrimSpace(q.Get("law")),
		"proved": strings.TrimSpace(q.Get("proved")),
	}
}

// Index renders the Inertia Faults Explorer with all 243 corpus faults and
// initial query-string filters for zero-latency client-side filtering & deep links.
func Index(r *web.Request) *web.Response {
	corpus := services.From(r).Corpus

	head.Merge(r, head.Head{
		Title: "Errores en el BOE: remisiones rotas y preceptos derogados",
		Description: fmt.Sprintf(
			"%d errores en %d leyes españolas vigentes: remisiones a artículos inexistentes o derogados, numeración duplicada, pesetas y órganos extintos. %d probados en Lean 4.",
			corpus.Summary.FaultsTotal, corpus.Summary.LawsModelled, corpus.Summary.FaultsProvedInLean,
		),
	})

	return inertia.Render("Faults/Index", inertia.Props{
		"faults":  corpus.Faults,
		"summary": corpus.Summary,
		"corpus":  corpus.Laws,
		"filters": readFilters(r),
	})
}

// Show renders a single fault detail page or returns 404 if the ID is unknown.
func Show(r *web.Request) *web.Response {
	corpus := services.From(r).Corpus

	fault, ok := corpus.FaultByID(r.PathValue("id"))
	if !ok {
		return web.Abort(http.StatusNotFound)
	}

	var law any
	found, hasLaw := corpus.LawByCode(fault.SiteCode)
	if hasLaw {
		law = found
	}
	head.Merge(r, faultHead(r, fault, found.Name))

	return inertia.Render("Faults/Show", inertia.Props{
		"fault":         fault,
		"law":           law,
		"relatedFaults": corpus.RelatedFaults(fault, 6),
	})
}

// APISummary returns the corpus verification summary as JSON.
func APISummary(r *web.Request) *web.Response {
	return web.JSON(services.From(r).Corpus.Summary)
}

// APIIndex returns filtered faults as JSON.
func APIIndex(r *web.Request) *web.Response {
	corpus := services.From(r).Corpus
	f := readFilters(r)
	filtered := corpus.FilterFaults(f["q"], f["family"], f["kind"], f["law"], f["proved"])

	return web.JSON(map[string]any{
		"faults": filtered,
		"total":  len(filtered),
	})
}

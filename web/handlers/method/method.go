package method

import (
	"go.laravel.com/inertia"
	"go.laravel.com/web"

	"app/services"
)

// Show renders the method and trust-base page. Fault counts come from the
// embedded corpus so the page cannot drift from the data it describes.
func Show(r *web.Request) *web.Response {
	corpus := services.From(r).Corpus

	return inertia.Render("Method/Show", inertia.Props{
		"summary":          corpus.Summary,
		"recordedBySource": recordedBySource(corpus.Faults),
		"provedByKind":     provedByKind(corpus.Faults),
	})
}

func recordedBySource(faults []services.Fault) map[string]int {
	counts := map[string]int{}
	for _, f := range faults {
		if f.Proved {
			continue
		}
		source, _ := f.Evidence["type"].(string)
		counts[source]++
	}

	return counts
}

func provedByKind(faults []services.Fault) map[string]int {
	counts := map[string]int{}
	for _, f := range faults {
		if f.Proved {
			counts[f.Kind]++
		}
	}

	return counts
}

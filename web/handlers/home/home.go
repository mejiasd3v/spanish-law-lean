package home

import (
	"fmt"

	"go.laravel.com/config"
	"go.laravel.com/head"
	"go.laravel.com/head/jsonld"
	"go.laravel.com/inertia"
	"go.laravel.com/web"

	"app/calculators"
	"app/services"
)

func Show(r *web.Request) *web.Response {
	corpus := services.From(r).Corpus

	head.Merge(r, head.Head{
		Title:         "Ley Probada · Leyes del BOE verificadas en Lean 4",
		TitleTemplate: "%s",
		Description: fmt.Sprintf(
			"%d leyes españolas del BOE modeladas en Lean 4: %d errores detectados, %d de ellos probados por el núcleo de Lean, calculadora de IRPF exacta y análisis de la Constitución.",
			corpus.Summary.LawsModelled, corpus.Summary.FaultsTotal, corpus.Summary.FaultsProvedInLean,
		),
		Schemas: []head.Schema{jsonld.WebSite{Name: config.From(r).App.Name, URL: r.Root() + "/"}},
	})

	return inertia.Render("Home", inertia.Props{
		"summary":        corpus.Summary,
		"corpus":         corpus.Laws,
		"featuredFaults": corpus.FeaturedFaults(6),
		"calculators":    calculators.Registry(),
	})
}

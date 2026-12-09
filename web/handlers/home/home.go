package home

import (
	"go.laravel.com/inertia"
	"go.laravel.com/web"

	"app/calculators"
	"app/services"
)

func Show(r *web.Request) *web.Response {
	corpus := services.From(r).Corpus

	return inertia.Render("Home", inertia.Props{
		"summary":        corpus.Summary,
		"corpus":         corpus.Laws,
		"featuredFaults": corpus.FeaturedFaults(6),
		"calculators":    calculators.Registry(),
	})
}

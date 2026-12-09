package routes

import (
	laravel "go.laravel.com"
	"go.laravel.com/config"
	"go.laravel.com/routing"
	"go.laravel.com/web"

	"app/handlers/calculators"
	"app/handlers/faults"
)

func API(route *routing.Router, cfg *config.Config) {
	route.Get("/version", version)
	route.Get("/summary", faults.APISummary)
	route.Get("/faults", faults.APIIndex)
	route.Get("/calculators/irpf", calculators.APIIrpfGet)
	route.Post("/calculators/irpf", calculators.APIIrpfPost)
}

func version(*web.Request) *web.Response {
	return web.JSON(map[string]string{"laravel": laravel.Version})
}

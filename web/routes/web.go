package routes

import (
	"net/http"

	"go.laravel.com/config"
	"go.laravel.com/routing"
	"go.laravel.com/web"

	"app/handlers/billlint"
	"app/handlers/calculators"
	"app/handlers/faults"
	"app/handlers/home"
	"app/handlers/taxmandate"
	"app/handlers/titlex"
)

func Web(route *routing.Router, cfg *config.Config) {
	route.Get("/", home.Show).Name("home")
	route.Get("/errores", faults.Index).Name("faults.index")
	route.Get("/errores/{id}", faults.Show).Name("faults.show")
	route.Get("/calculadoras", calculators.Index).Name("calculators.index")
	route.Get("/calculadoras/irpf", calculators.IrpfShow).Name("calculators.irpf")
	route.Get("/deber-tributario", taxmandate.Show).Name("taxmandate.show")
	route.Get("/titulo-x", titlex.Show).Name("titlex.show")
	route.Get("/linter", billlint.Show).Name("billlint.show")

	route.Fallback(func(*web.Request) *web.Response {
		return web.Abort(http.StatusNotFound)
	})
}

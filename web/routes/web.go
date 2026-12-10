package routes

import (
	"net/http"

	"go.laravel.com/config"
	"go.laravel.com/head"
	"go.laravel.com/routing"
	"go.laravel.com/web"

	"app/handlers/billlint"
	"app/handlers/calculators"
	"app/handlers/faults"
	"app/handlers/home"
	"app/handlers/method"
	"app/handlers/seo"
	"app/handlers/taxmandate"
	"app/handlers/titlex"
)

func Web(route *routing.Router, cfg *config.Config) {
	route.Get("/", home.Show).Name("home")
	route.Get("/errores", faults.Index).Name("faults.index")
	route.Get("/errores/{id}", faults.Show).Name("faults.show")
	route.Get("/calculadoras", calculators.Index).Name("calculators.index").WithHead(head.Head{
		Title:       "Calculadoras fiscales verificadas",
		Description: "Calculadoras de impuestos españoles verificadas formalmente en Lean 4. Empieza por el IRPF 2026, con aritmética exacta al céntimo.",
	})
	route.Get("/calculadoras/irpf", calculators.IrpfShow).Name("calculators.irpf").WithHead(head.Head{
		Title:       "Calculadora IRPF 2026 exacta al céntimo",
		Description: "Calcula tu IRPF 2026 según la Ley 35/2006: cuota estatal y autonómica, mínimos familiares y reducción del art. 20, con resultados verificados en Lean 4.",
	})
	route.Get("/deber-tributario", taxmandate.Show).Name("taxmandate.show").WithHead(head.Head{
		Title:       "¿Es obligatorio pagar impuestos en España? Prueba formal",
		Description: "Prueba en Lean 4, con preceptos vigentes del BOE, de que la Constitución, la LGT y la Ley del IRPF obligan al contribuyente típico a pagar impuestos, y qué argumentos no se sostienen.",
	})
	route.Get("/titulo-x", titlex.Show).Name("titlex.show").WithHead(head.Head{
		Title:       "Título X de la Constitución: la laguna de Gödel",
		Description: "Análisis formal en Lean 4 de los artículos 166 a 169 de la Constitución Española: la reforma en dos pasos, el bloqueo del art. 169 y las reformas aprobadas.",
	})
	route.Get("/linter", billlint.Show).Name("billlint.show").WithHead(head.Head{
		Title:       "BillLint: errores en proyectos de ley antes del BOE",
		Description: "Linter formal para proyectos de ley de las Cortes Generales: detecta remisiones rotas, numeración duplicada y otros defectos antes de su publicación en el BOE.",
	})

	route.Get("/metodo", method.Show).Name("method.show").WithHead(head.Head{
		Title:       "Método: qué prueba Lean y qué no",
		Description: "Cómo se convierten las leyes del BOE en Lean 4, qué garantiza una prueba del núcleo de Lean, qué queda fuera de ella y qué fuentes usa Ley Probada.",
	})

	route.Get("/robots.txt", seo.Robots).Name("seo.robots")
	route.Get("/sitemap.xml", seo.Sitemap).Name("seo.sitemap")

	route.Fallback(func(*web.Request) *web.Response {
		return web.Abort(http.StatusNotFound)
	})
}

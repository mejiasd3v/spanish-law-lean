package feature_test

import (
	"testing"

	"go.laravel.com/laraveltest"

	"app/tests"
)

func newSEOClient(t *testing.T) *laraveltest.Client {
	return tests.New(t, laraveltest.Env(map[string]string{
		"APP_NAME": "Ley Probada",
	}))
}

func TestPagesRenderServerSideHeadWithCanonicalURLs(t *testing.T) {
	client := newSEOClient(t)

	client.Get("/").AssertOK().
		AssertTitle("Ley Probada · Leyes del BOE verificadas en Lean 4").
		AssertLink("canonical", "http://example.com/").
		AssertMeta("og:image", "http://example.com/og.png").
		AssertSchema("WebSite")

	client.Get("/errores?law=IRPF").AssertOK().
		AssertTitle("Errores en el BOE: remisiones rotas y preceptos derogados · Ley Probada").
		AssertLink("canonical", "http://example.com/errores")

	client.Get("/errores/21e14cf3e56a").AssertOK().
		AssertTitle("Remisión a precepto derogado en LECrim Art. 746 · Ley Probada").
		AssertSchema("BreadcrumbList")

	client.Get("/calculadoras/irpf").AssertOK().
		AssertTitle("Calculadora IRPF 2026 exacta al céntimo · Ley Probada")

	client.Get("/no-existe").AssertNotFound().
		AssertMeta("robots", "noindex, follow").
		AssertLinkMissing("canonical")
}

func TestRobotsAndSitemapListEveryPublicPage(t *testing.T) {
	client := newSEOClient(t)

	client.Get("/robots.txt").AssertOK().
		AssertSee("Sitemap: http://example.com/sitemap.xml")

	client.Get("/sitemap.xml").AssertOK().
		AssertHeaderContains("Content-Type", "application/xml").
		AssertSee("<loc>http://example.com/calculadoras/irpf</loc>").
		AssertSee("<loc>http://example.com/metodo</loc>").
		AssertSee("<loc>http://example.com/errores/21e14cf3e56a</loc>")
}

package bootstrap

import (
	"net/http"
	"net/url"

	laravel "go.laravel.com"
	"go.laravel.com/config"
	"go.laravel.com/head"
	"go.laravel.com/inertia"
	"go.laravel.com/middleware"
	"go.laravel.com/web"

	"app/resources"
	"app/routes"
	"app/services"
)

func Options() laravel.Options {
	return laravel.Options{
		Routes: laravel.Routes{
			Web:    routes.Web,
			API:    routes.API,
			Health: "/up",
		},
		Middleware: func(m *laravel.Middleware, cfg *config.Config) {
			// Trust Railway's HTTPS proxy and allow Railway / custom deployment hosts.
			m.Proxies = []string{"*"}
			m.Replace(middleware.TrustHosts{Hosts: []string{"*"}})

			m.Global.Append(responseHeaders(cfg.App.Env == config.Production), web.MiddlewareFunc(compress))
			m.Web.Append(web.MiddlewareFunc(canonicalHost))
			m.Web.Append(inertia.Middleware{
				Share:     share,
				ErrorPage: "Error",
			})
		},
		Views: resources.Views,
		Head:  siteHead,

		Services: laravel.BuildServices(services.New),
	}
}

func share(r *web.Request) (inertia.Props, error) {
	return inertia.Props{
		"name":   config.From(r).App.Name,
		"status": r.Session().Get("status"),
		// The footer states the BOE update dates, as the BOE reuse conditions require.
		"boeSnapshot": services.From(r).Corpus.Summary.Snapshot,
	}, nil
}

// canonicalHost sends production traffic on other hosts, such as the
// *.up.railway.app domain, to APP_URL so search engines index one copy of
// each page. Head metadata builds canonical URLs from the request host.
// Railway's health check calls /up on its own host, so /up is exempt.
func canonicalHost(r *web.Request, next web.Next) *web.Response {
	app := config.From(r).App
	canonical, err := url.Parse(app.URL)
	if app.Env != config.Production || err != nil || canonical.Host == "" || r.Host == canonical.Host || r.URL.Path == "/up" {
		return next(r)
	}

	return web.Redirect(app.URL + r.URL.RequestURI()).WithStatus(http.StatusMovedPermanently)
}

const siteName = "Ley Probada"

var siteHead = head.Config{
	Defaults: head.Head{
		Description: "Legislación española verificada con pruebas formales en Lean 4: errores en el BOE, calculadora de IRPF exacta y análisis constitucional.",
		Canonical:   head.CurrentURL(),
		Type:        "website",
		SiteName:    siteName,
		TwitterCard: "summary_large_image",
		Images: []head.Image{
			{URL: "/og.png", Alt: "Ley Probada: leyes del BOE, revisadas con pruebas formales", Width: 1200, Height: 630},
		},
		Meta:        map[string]string{"og:locale": "es_ES"},
		ThemeColors: []head.ThemeColor{{Color: "#F7F7F5"}},
		Icons: []head.Icon{
			{Href: "/favicon.svg", Type: "image/svg+xml"},
			{Href: "/favicon.ico", Sizes: "32x32"},
			head.AppleTouchIcon("/apple-touch-icon.png", "180x180"),
		},
	},
	Errors: func(status int) head.Head {
		if status == http.StatusNotFound {
			return head.Head{
				Title:       "Página no encontrada",
				Description: "La página que buscas no existe en Ley Probada.",
				Robots:      "noindex, follow",
			}
		}

		return head.Head{Title: "Error", Robots: "noindex, follow"}
	},
}

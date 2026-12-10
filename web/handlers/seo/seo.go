package seo

import (
	"encoding/xml"

	"go.laravel.com/web"

	"app/services"
)

var staticPaths = []string{
	"/",
	"/errores",
	"/calculadoras",
	"/calculadoras/irpf",
	"/deber-tributario",
	"/titulo-x",
	"/linter",
	"/metodo",
}

func Robots(r *web.Request) *web.Response {
	root := r.Root()

	return web.Text("User-agent: *\nAllow: /\n\nSitemap: " + root + "/sitemap.xml\n")
}

type urlSet struct {
	XMLName xml.Name   `xml:"urlset"`
	XMLNS   string     `xml:"xmlns,attr"`
	URLs    []urlEntry `xml:"url"`
}

type urlEntry struct {
	Loc string `xml:"loc"`
}

func Sitemap(r *web.Request) *web.Response {
	root := r.Root()
	faults := services.From(r).Corpus.Faults

	set := urlSet{XMLNS: "http://www.sitemaps.org/schemas/sitemap/0.9"}
	for _, path := range staticPaths {
		set.URLs = append(set.URLs, urlEntry{Loc: root + path})
	}
	for _, f := range faults {
		set.URLs = append(set.URLs, urlEntry{Loc: root + "/errores/" + f.ID})
	}

	body, err := xml.Marshal(set)
	if err != nil {
		return web.Fail(err)
	}

	return web.Text(xml.Header+string(body)).WithHeader("Content-Type", "application/xml; charset=utf-8")
}

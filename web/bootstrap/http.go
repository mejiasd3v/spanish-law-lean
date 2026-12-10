package bootstrap

import (
	"bytes"
	"compress/gzip"
	"mime"
	"net/http"
	"strings"

	"go.laravel.com/web"
)

// responseHeaders adds the headers that the framework's SecurityHeaders
// middleware leaves out. Vite fingerprints every file in /build/assets, so
// browsers may keep those files for a year.
func responseHeaders(production bool) web.MiddlewareFunc {
	return func(r *web.Request, next web.Next) *web.Response {
		res := next(r)
		res.Header.Set("Referrer-Policy", "strict-origin-when-cross-origin")
		res.Header.Set("Permissions-Policy", "camera=(), microphone=(), geolocation=(), interest-cohort=()")
		if production {
			res.Header.Set("Strict-Transport-Security", "max-age=31536000")
		}
		if strings.HasPrefix(r.URL.Path, "/build/assets/") && cacheable(res.Status) {
			res.Header.Set("Cache-Control", "public, max-age=31536000, immutable")
		}

		return res
	}
}

// cacheable reports whether a status is safe to cache for a year. Status 0
// means the handler left the default 200.
func cacheable(status int) bool {
	return status == 0 || (status >= http.StatusOK && status < http.StatusMultipleChoices) || status == http.StatusNotModified
}

// minCompressSize skips bodies too small for gzip to pay off.
const minCompressSize = 1024

var compressibleTypes = map[string]bool{
	"text/html":              true,
	"text/plain":             true,
	"text/css":               true,
	"application/json":       true,
	"application/xml":        true,
	"application/javascript": true,
	"text/javascript":        true,
}

// compress gzips responses that handlers build in memory, such as Inertia
// pages and the JSON API. Static files are streamed by the framework, so
// their bodies pass through unchanged.
func compress(r *web.Request, next web.Next) *web.Response {
	res := next(r)
	if vary := res.Header.Get("Vary"); vary != "" {
		res.Header.Set("Vary", vary+", Accept-Encoding")
	} else {
		res.Header.Set("Vary", "Accept-Encoding")
	}
	if !acceptsGzip(r) || len(res.Body) < minCompressSize || res.Header.Get("Content-Encoding") != "" {
		return res
	}
	mediaType, _, _ := mime.ParseMediaType(res.Header.Get("Content-Type"))
	if !compressibleTypes[mediaType] {
		return res
	}

	var buf bytes.Buffer
	gz := gzip.NewWriter(&buf)
	if _, err := gz.Write(res.Body); err != nil {
		return res
	}
	if err := gz.Close(); err != nil {
		return res
	}
	res.Body = buf.Bytes()
	res.Header.Set("Content-Encoding", "gzip")
	res.Header.Del("Content-Length")

	return res
}

func acceptsGzip(r *web.Request) bool {
	for part := range strings.SplitSeq(r.Header.Get("Accept-Encoding"), ",") {
		coding, params, _ := strings.Cut(strings.TrimSpace(part), ";")
		if strings.EqualFold(strings.TrimSpace(coding), "gzip") {
			return strings.ReplaceAll(params, " ", "") != "q=0"
		}
	}

	return false
}

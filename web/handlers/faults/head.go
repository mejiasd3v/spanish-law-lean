package faults

import (
	"regexp"
	"strings"
	"unicode/utf8"

	"go.laravel.com/head"
	"go.laravel.com/head/jsonld"
	"go.laravel.com/web"

	"app/services"
)

// kindLabels mirrors KIND_LABELS in resources/js/lib/format.ts.
var kindLabels = map[string]string{
	"danglingRef":           "Remisión inexistente",
	"refToInactive":         "Remisión a precepto derogado",
	"duplicateDesignation":  "Numeración duplicada",
	"designationGap":        "Salto de numeración",
	"extraWord":             "Palabra duplicada",
	"missingWord":           "Palabra omitida",
	"punctuation":           "Puntuación desequilibrada",
	"heldUnconstitutional":  "Inconstitucional (TC)",
	"staleName":             "Denominación obsoleta",
	"expired":               "Plazo vencido",
	"conflictingDefinition": "Definición divergente",
	"contradiction":         "Contradicción interna",
	"wrongReference":        "Remisión errónea",
}

var (
	articleKey     = regexp.MustCompile(`^a(\d+)([a-z]+)?$`)
	dispositionKey = regexp.MustCompile(`^(da|dt|df|dd)(\d+)?([a-z]+)?$`)
)

// provisionLabel mirrors formatProvisionKey in resources/js/lib/format.ts.
func provisionLabel(key string) string {
	if m := articleKey.FindStringSubmatch(key); m != nil {
		return strings.TrimSpace("Art. " + m[1] + " " + m[2])
	}
	if m := dispositionKey.FindStringSubmatch(key); m != nil {
		label := map[string]string{"da": "D.A.", "dt": "D.T.", "df": "D.F.", "dd": "D.D."}[m[1]]
		if m[2] != "" {
			label += " " + m[2] + ".ª"
		}
		return strings.TrimSpace(label + " " + m[3])
	}
	if strings.HasPrefix(key, "an") {
		return strings.TrimSpace("Anexo " + strings.ToUpper(key[2:]))
	}
	return key
}

func faultHead(r *web.Request, f services.Fault, lawName string) head.Head {
	kind := kindLabels[f.Kind]
	if kind == "" {
		kind = f.Kind
	}
	provision := provisionLabel(f.SiteKey)
	where := f.SiteCode + " " + provision
	if lawName != "" {
		where = lawName + ", " + provision
	}

	verdict := "Registrado, sin prueba en Lean."
	if f.Proved {
		verdict = "Probado en Lean 4."
	}

	root := r.Root()

	return head.Head{
		Title:       kind + " en " + f.SiteCode + " " + provision,
		Description: truncate(where+": "+f.Words, 150-len(verdict)) + " " + verdict,
		Type:        "article",
		Schemas: []head.Schema{jsonld.Breadcrumbs{
			{Name: "Inicio", URL: root + "/"},
			{Name: "Errores en el BOE", URL: root + "/errores"},
			{Name: f.SiteCode + " " + provision, URL: root + "/errores/" + f.ID},
		}},
	}
}

func truncate(s string, max int) string {
	s = strings.Join(strings.Fields(s), " ")
	if utf8.RuneCountInString(s) <= max {
		return strings.TrimRight(s, ".") + "."
	}
	runes := []rune(s)[:max]
	if i := strings.LastIndex(string(runes), " "); i > 0 {
		return strings.TrimRight(string(runes)[:i], " ,;:") + "…"
	}
	return string(runes) + "…"
}

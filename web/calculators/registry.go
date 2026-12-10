// Package calculators holds the modular registry of Spanish fiscal calculators
// backed by Lean 4 formalizations of BOE statutory law.
package calculators

// CalculatorMeta describes a fiscal calculator (live or planned) in the EsLaw hub.
type CalculatorMeta struct {
	Slug        string   `json:"slug"`
	Name        string   `json:"name"`
	LawCode     string   `json:"lawCode"`
	LawRef      string   `json:"lawRef"`
	BoeID       string   `json:"boeId"`
	Status      string   `json:"status"` // "live" | "planned"
	Description string   `json:"description"`
	Href        string   `json:"href"`
	Highlights  []string `json:"highlights"`
}

// Registry returns all registered calculators in display order.
func Registry() []CalculatorMeta {
	return []CalculatorMeta{
		{
			Slug:        "irpf",
			Name:        "IRPF",
			LawCode:     "IRPF",
			LawRef:      "Ley 35/2006 (BOE 2026)",
			BoeID:       "BOE-A-2006-20764",
			Status:      "live",
			Description: "Tributación individual 2026 al céntimo: rendimientos del trabajo, mínimos personales y familiares, escalas estatales, deducción de la DA 61.ª y obligación de declarar. La parte autonómica usa una escala de referencia, no la de tu comunidad.",
			Href:        "/calculadoras/irpf",
			Highlights: []string{
				"Escalas de los Arts. 63, 65, 66 y 76",
				"Art. 20 y DA 61.ª: marginal del 86 % a 18.400 €",
				"Motor Go contrastado con 333 casos de Lean 4",
			},
		},
		{
			Slug:        "iva",
			Name:        "IVA",
			LawCode:     "IVA",
			LawRef:      "Ley 37/1992",
			BoeID:       "BOE-A-1992-28740",
			Status:      "planned",
			Description: "Tipos impositivos (21 %, 10 %, 4 %), prorrata general y especial, y recargo de equivalencia.",
			Href:        "/calculadoras",
			Highlights: []string{
				"Tipos general, reducido y superreducido",
				"Prorrata general y especial",
				"Recargo de equivalencia",
			},
		},
		{
			Slug:        "is",
			Name:        "Impuesto sobre Sociedades",
			LawCode:     "IS",
			LawRef:      "Ley 27/2014",
			BoeID:       "BOE-A-2014-12328",
			Status:      "planned",
			Description: "Tipo general (25 %), microempresas, compensación de bases negativas y reserva de capitalización.",
			Href:        "/calculadoras",
			Highlights: []string{
				"Microempresas y ERD",
				"Compensación de BINs (Art. 26)",
				"Tributación mínima 15 %",
			},
		},
		{
			Slug:        "ip",
			Name:        "Impuesto sobre el Patrimonio",
			LawCode:     "IP",
			LawRef:      "Ley 19/1991",
			BoeID:       "BOE-A-1991-14392",
			Status:      "planned",
			Description: "Tarifa estatal progresiva, exención de vivienda habitual y límite conjunto IRPF + IP (Art. 31).",
			Href:        "/calculadoras",
			Highlights: []string{
				"Mínimo exento y vivienda habitual",
				"Límite conjunto del 60 % (Art. 31)",
				"Verificación de no confiscatoriedad",
			},
		},
		{
			Slug:        "isd",
			Name:        "Sucesiones y Donaciones",
			LawCode:     "ISD",
			LawRef:      "Ley 29/1987",
			BoeID:       "BOE-A-1987-28141",
			Status:      "planned",
			Description: "Reducciones estatales por parentesco, tarifa progresiva y coeficientes por patrimonio preexistente.",
			Href:        "/calculadoras",
			Highlights: []string{
				"Reducciones por parentesco (Art. 20)",
				"Tarifa estatal del 7,65 % al 34 %",
				"Coeficientes multiplicadores",
			},
		},
		{
			Slug:        "itpajd",
			Name:        "ITP y AJD",
			LawCode:     "ITPAJD",
			LawRef:      "RDL 1/1993",
			BoeID:       "BOE-A-1993-25359",
			Status:      "planned",
			Description: "Transmisiones Patrimoniales Onerosas, Actos Jurídicos Documentados y compatibilidad con IVA.",
			Href:        "/calculadoras",
			Highlights: []string{
				"Transmisiones Patrimoniales Onerosas",
				"Cuota fija y variable AJD",
				"Compatibilidad IVA / TPO",
			},
		},
	}
}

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
			Name:        "IRPF · Impuesto sobre la Renta de las Personas Físicas",
			LawCode:     "IRPF",
			LawRef:      "Ley 35/2006 (texto BOE 2026)",
			BoeID:       "BOE-A-2006-20764",
			Status:      "live",
			Description: "Liquidación exacta al céntimo en aritmética entera (Arts. 19, 20, 56–60, 63, 66, 74, 76 y 96), con visualización del salto del tipo marginal del 66% y verificación diferencial contra Lean 4.",
			Href:        "/calculadoras/irpf",
			Highlights: []string{
				"Escalas 2026 estatal, autonómica y del ahorro (Ley 7/2024)",
				"Reducción Art. 20 RDL 4/2024 y curva del salto marginal",
				"8 teoremas demostrados en el núcleo de Lean 4",
			},
		},
		{
			Slug:        "iva",
			Name:        "IVA · Impuesto sobre el Valor Añadido",
			LawCode:     "IVA",
			LawRef:      "Ley 37/1992",
			BoeID:       "BOE-A-1992-28740",
			Status:      "planned",
			Description: "Cálculo verificado de tipos impositivos (21%, 10%, 4%), regla de prorrata general/especial, recargo de equivalencia y deducibilidad de cuotas soportadas.",
			Href:        "/calculadoras",
			Highlights: []string{
				"Tipos general, reducido y superreducido (Arts. 90–91)",
				"Prorrata general y especial (Arts. 102–106)",
				"Régimen especial de recargo de equivalencia",
			},
		},
		{
			Slug:        "is",
			Name:        "IS · Impuesto sobre Sociedades",
			LawCode:     "IS",
			LawRef:      "Ley 27/2014",
			BoeID:       "BOE-A-2014-12328",
			Status:      "planned",
			Description: "Liquidación societaria formalizada: tipo general (25%), microempresas y ERD, compensación de bases imponibles negativas y reserva de capitalización.",
			Href:        "/calculadoras",
			Highlights: []string{
				"Escalas de microempresas y entidades de reducida dimensión",
				"Límites de compensación de BINs (Art. 26)",
				"Tributación mínima del 15% (Art. 30 bis)",
			},
		},
		{
			Slug:        "ip",
			Name:        "IP · Impuesto sobre el Patrimonio",
			LawCode:     "IP",
			LawRef:      "Ley 19/1991",
			BoeID:       "BOE-A-1991-14392",
			Status:      "planned",
			Description: "Tarifa estatal progresiva, exención de vivienda habitual y empresa familiar, y comprobación del escudo fiscal del límite conjunto IRPF + IP (Art. 31).",
			Href:        "/calculadoras",
			Highlights: []string{
				"Mínimo exento estatal y vivienda habitual (300.000 €)",
				"Escudo fiscal conjunto del 60% (Art. 31 LIP)",
				"Verificación formal de no confiscatoriedad",
			},
		},
		{
			Slug:        "isd",
			Name:        "ISD · Impuesto sobre Sucesiones y Donaciones",
			LawCode:     "ISD",
			LawRef:      "Ley 29/1987",
			BoeID:       "BOE-A-1987-28141",
			Status:      "planned",
			Description: "Reducciones estatales por parentesco (Grupos I–IV), tarifa estatal progresiva y coeficientes multiplicadores por patrimonio preexistente.",
			Href:        "/calculadoras",
			Highlights: []string{
				"Reducciones por parentesco, edad y discapacidad (Art. 20)",
				"Tarifa estatal progresiva del 7,65% al 34%",
				"Coeficientes multiplicadores por patrimonio preexistente",
			},
		},
		{
			Slug:        "itpajd",
			Name:        "ITP y AJD · Transmisiones Patrimoniales",
			LawCode:     "ITPAJD",
			LawRef:      "RDL 1/1993",
			BoeID:       "BOE-A-1993-25359",
			Status:      "planned",
			Description: "Modalidades TPO, Operaciones Societarias y Actos Jurídicos Documentados con reglas de incompatibilidad con el IVA formalizadas.",
			Href:        "/calculadoras",
			Highlights: []string{
				"Transmisiones Patrimoniales Onerosas (inmuebles y muebles)",
				"Cuota fija y variable de documentos notariales (AJD)",
				"Compatibilidad e incompatibilidad IVA / TPO",
			},
		},
	}
}

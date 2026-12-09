package titlex

import (
	"go.laravel.com/inertia"
	"go.laravel.com/web"

	"app/irpf"
)

// ConstitutionalReform matches the frontend ConstitutionalReform contract.
type ConstitutionalReform struct {
	Year      int    `json:"year"`
	Article   string `json:"article"`
	BoeID     string `json:"boeId"`
	Summary   string `json:"summary"`
	Procedure string `json:"procedure"`
}

// ProtectedPart matches the frontend ProtectedPart contract.
type ProtectedPart struct {
	ID             string `json:"id"`
	Title          string `json:"title"`
	Articles       string `json:"articles"`
	ProtectedBy168 bool   `json:"protectedBy168"`
}

// Show renders the Title X constitutional reform & Spanish Gödel loophole page.
func Show(r *web.Request) *web.Response {
	reforms := []ConstitutionalReform{
		{
			Year:      1992,
			Article:   "Art. 13.2 CE",
			BoeID:     "BOE-A-1992-20403",
			Summary:   "Sufragio pasivo en elecciones municipales para ciudadanos de la UE (Tratado de Maastricht; DTC 1/1992).",
			Procedure: "Art. 167",
		},
		{
			Year:      2011,
			Article:   "Art. 135 CE",
			BoeID:     "BOE-A-2011-15210",
			Summary:   "Principio de estabilidad presupuestaria y prioridad absoluta del pago de la deuda pública.",
			Procedure: "Art. 167",
		},
		{
			Year:      2024,
			Article:   "Art. 49 CE",
			BoeID:     "BOE-A-2024-3099",
			Summary:   "Derechos de las personas con discapacidad; sustitución del término «disminuidos» y refuerzo de garantías sociales.",
			Procedure: "Art. 167",
		},
		{
			Year:      2026,
			Article:   "Art. 69.3 CE",
			BoeID:     "BOE-A-2026-10881",
			Summary:   "Circunscripciones senatoriales independientes para Ibiza y Formentera (iniciativa del Parlamento de las Illes Balears).",
			Procedure: "Art. 167",
		},
	}

	theorems := []irpf.TheoremInfo{
		{
			Name:    "no_popular_initiative",
			Module:  "TitleX.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "Art. 166 + Art. 87.3 CE: la iniciativa legislativa popular queda permanentemente excluida de cualquier reforma constitucional.",
		},
		{
			Name:    "art169_emergency_lock",
			Module:  "TitleX.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "Art. 169 + Art. 116 CE: no existe ninguna transición válida de reforma en tiempo de guerra ni durante los estados de alarma, excepción o sitio.",
		},
		{
			Name:    "art167_cannot_directly_touch_protected",
			Module:  "TitleX.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "En un solo paso desde la CE de 1978, el procedimiento ordinario (Art. 167) no puede modificar Título Preliminar, Arts. 15–29, La Corona ni la revisión total.",
		},
		{
			Name:    "literal_reading_two_step_loophole",
			Module:  "TitleX.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "Bajo la lectura literal del Art. 168.1 (que omite el Título X), existe una secuencia válida en 2 pasos solo por Art. 167 (sin disolución de Cortes ni referéndum) que vacía el Art. 168.1 y reforma cualquier parte protegida.",
		},
		{
			Name:    "entrenched_reading_blocks_loophole",
			Module:  "TitleX.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "Bajo la doctrina mayoritaria de autoprotección (selfEntrenched = true), ninguna secuencia finita de pasos Art. 167 de longitud arbitraria puede debilitar el Art. 168 ni alterar las cláusulas protegidas.",
		},
		{
			Name:    "art168_permits_any_part_amendment",
			Module:  "TitleX.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "Ausencia de cláusulas de intangibilidad: siguiendo el procedimiento agravado del Art. 168 (2/3, disolución, ratificación y referéndum), cualquier parte de la CE es reformable.",
		},
		{
			Name:    "historical_reforms_chain_valid",
			Module:  "TitleX.Theorems",
			Axioms:  "Ninguno (puro núcleo Lean 4)",
			Summary: "Verifica formalmente las cuatro reformas constitucionales españolas (1992, 2011, 2024 y 2026) como cadena cronológica válida bajo el Art. 167 CE.",
		},
	}

	protectedParts := []ProtectedPart{
		{
			ID:             "tituloPreliminar",
			Title:          "Título Preliminar",
			Articles:       "Arts. 1–9 CE",
			ProtectedBy168: true,
		},
		{
			ID:             "derechosFundamentales",
			Title:          "Derechos fundamentales y libertades públicas",
			Articles:       "Arts. 15–29 CE (Tít. I, Cap. II, Sec. 1.ª)",
			ProtectedBy168: true,
		},
		{
			ID:             "laCorona",
			Title:          "La Corona",
			Articles:       "Arts. 56–65 CE (Título II)",
			ProtectedBy168: true,
		},
		{
			ID:             "totalRevision",
			Title:          "Revisión total de la Constitución",
			Articles:       "Texto íntegro de la CE",
			ProtectedBy168: true,
		},
		{
			ID:             "tituloX",
			Title:          "Título X · De la reforma constitucional",
			Articles:       "Arts. 166–169 CE (omitido en el tenor literal del Art. 168.1)",
			ProtectedBy168: false,
		},
		{
			ID:             "otherPart",
			Title:          "Resto del articulado constitucional",
			Articles:       "Arts. 10–14, 30–55 y 66–165 CE",
			ProtectedBy168: false,
		},
	}

	return inertia.Render("TitleX/Show", inertia.Props{
		"reforms":        reforms,
		"theorems":       theorems,
		"protectedParts": protectedParts,
	})
}

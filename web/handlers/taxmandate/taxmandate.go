package taxmandate

import (
	"go.laravel.com/inertia"
	"go.laravel.com/web"

	"app/irpf"
)

type NormativeTier struct {
	Tier       int    `json:"tier"`
	Title      string `json:"title"`
	Statute    string `json:"statute"`
	BoeID      string `json:"boeId"`
	Anchor     string `json:"anchor"`
	LocCount   int    `json:"locCount"`
	Provisions string `json:"provisions"`
	Role       string `json:"role"`
	Quote      string `json:"quote"`
}

type ProfileScenario struct {
	ID                string `json:"id"`
	Group             string `json:"group"`
	Label             string `json:"label"`
	Subtitle          string `json:"subtitle"`
	Territory         string `json:"territory"`
	SpanishNational   bool   `json:"spanishNational"`
	DaysInSpain       int    `json:"daysInSpain"`
	GrossSalaryEuros  int    `json:"grossSalaryEuros"`
	ConsumptionEuros  int    `json:"consumptionEuros"`
	VatRateLabel      string `json:"vatRateLabel"`
	IrpfCents         int64  `json:"irpfCents"`
	IrpfFormatted     string `json:"irpfFormatted"`
	IvaCents          int64  `json:"ivaCents"`
	IvaFormatted      string `json:"ivaFormatted"`
	IsContribuyente   bool   `json:"isContribuyente"`
	MustFile          bool   `json:"mustFile"`
	MustWithhold      bool   `json:"mustWithhold"`
	HasIrpfDirect     bool   `json:"hasIrpfDirect"`
	HasIrpfFiling     bool   `json:"hasIrpfFiling"`
	HasIva            bool   `json:"hasIva"`
	HasBindingMandate bool   `json:"hasBindingMandate"`
	EnforcementLabel  string `json:"enforcementLabel"`
	TheoremName       string `json:"theoremName"`
	Verdict           string `json:"verdict"`
	Explanation       string `json:"explanation"`
}

type Stats struct {
	LocsInForce   int `json:"locsInForce"`
	RefsSound     int `json:"refsSound"`
	Statutes      int `json:"statutes"`
	TheoremsCount int `json:"theoremsCount"`
}

func Show(r *web.Request) *web.Response {
	tiers := []NormativeTier{
		{
			Tier:       1,
			Title:      "Sujeción constitucional y deber de contribuir",
			Statute:    "Constitución Española (1978)",
			BoeID:      "BOE-A-1978-31229",
			Anchor:     "a31",
			LocCount:   11,
			Provisions: "Arts. 9.1, 9.3, 31.1, 31.3, 53.1, 66.2, 91, 133.1-2, 149.1.14.ª, DA 1.ª",
			Role:       "Sujeta a ciudadanos y poderes públicos al ordenamiento, impone a «todos» contribuir según capacidad económica, exige reserva de ley y atribuye al Estado la potestad originaria tributaria.",
			Quote:      "Todos contribuirán al sostenimiento de los gastos públicos de acuerdo con su capacidad económica mediante un sistema tributario justo inspirado en los principios de igualdad y progresividad que, en ningún caso, tendrá alcance confiscatorio.",
		},
		{
			Tier:       2,
			Title:      "Vigencia de la ley y obligaciones legales",
			Statute:    "Código Civil",
			BoeID:      "BOE-A-1889-4763",
			Anchor:     "art6",
			LocCount:   6,
			Provisions: "Arts. 1.1, 2.1, 6.1-2, 1089, 1090",
			Role:       "Sitúa la ley como fuente primaria tras su publicación en el BOE, descarta la ignorancia o renuncia contraria al orden público y declara exigibles las obligaciones expresamente establecidas por leyes especiales.",
			Quote:      "La ignorancia de las leyes no excusa de su cumplimiento.",
		},
		{
			Tier:       3,
			Title:      "Obligación tributaria principal e indisponibilidad",
			Statute:    "Ley 58/2003, General Tributaria (LGT)",
			BoeID:      "BOE-A-2003-23186",
			Anchor:     "a19",
			LocCount:   32,
			Provisions: "Arts. 1.1, 2, 4, 7-8, 17-21, 23, 29, 35-36, 58, 60-62",
			Role:       "Vincula la realización del hecho imponible al nacimiento de la obligación principal de pago de la cuota (Art. 19), incluye a retenidos y repercutidos como obligados tributarios (Art. 35.2) e impide alterarla por pacto privado (Art. 17.5).",
			Quote:      "La obligación tributaria principal tiene por objeto el pago de la cuota tributaria.",
		},
		{
			Tier:       4,
			Title:      "Impuesto directo sobre la renta (IRPF y retenciones)",
			Statute:    "Ley 35/2006 (LIRPF) y RD 439/2007 (RIRPF)",
			BoeID:      "BOE-A-2006-20764",
			Anchor:     "a97",
			LocCount:   38,
			Provisions: "LIRPF Arts. 1-2, 4, 6, 8-9, 12, 17, 19-20, 56-57, 62-63, 73-74, 79, 96-97, 99, 101; RIRPF Arts. 74-76, 80-81",
			Role:       "Atribuye la condición de contribuyente al residente habitual (> 183 días o centro económico), ordena autoliquidar e ingresar la deuda (Art. 97.1) e impone retenciones en origen sobre salarios (Art. 99).",
			Quote:      "Los contribuyentes, al tiempo de presentar su declaración, deberán determinar la deuda tributaria correspondiente e ingresarla en el lugar, forma y plazos determinados.",
		},
		{
			Tier:       5,
			Title:      "Impuesto indirecto sobre el consumo (IVA)",
			Statute:    "Ley 37/1992, del IVA (LIVA)",
			BoeID:      "BOE-A-1992-28740",
			Anchor:     "a88",
			LocCount:   9,
			Provisions: "Arts. 1.a, 3, 4.Uno, 84.Uno.1.º, 88.Uno, 88.Seis, 90.Uno",
			Role:       "En Península y Baleares obliga al consumidor a soportar íntegramente el IVA repercutido con independencia de cualquier pacto privado, clasificando las controversias como tributarias.",
			Quote:      "Los sujetos pasivos deberán repercutir íntegramente el importe del impuesto sobre aquel para quien se realice la operación gravada, quedando éste obligado a soportarlo... cualesquiera que fueran las estipulaciones existentes entre ellos.",
		},
		{
			Tier:       6,
			Title:      "Ejecución forzosa, sanciones y delito fiscal",
			Statute:    "LGT (Arts. 160-191) y Código Penal (LO 10/1995)",
			BoeID:      "BOE-A-1995-25444",
			Anchor:     "a305",
			LocCount:   14,
			Provisions: "LGT Arts. 160.2, 161, 167, 183, 191; CP Art. 305.1",
			Role:       "Convierte el mandato en deber coactivo: providencia de apremio con fuerza de sentencia judicial y embargo de bienes (Art. 167), multas proporcionales del 50% a 150% (Art. 191) y prisión de 1 a 5 años si lo defraudado supera 120.000 € (Art. 305 CP).",
			Quote:      "La providencia de apremio será título suficiente para iniciar el procedimiento de apremio y tendrá la misma fuerza ejecutiva que la sentencia judicial para proceder contra los bienes y derechos de los obligados tributarios.",
		},
	}

	medianRes := irpf.Compute(irpf.IrpfInput{Salary: 23350, SS: 1506, Age: 44, Payers: 1})
	taper1Res := irpf.Compute(irpf.IrpfInput{Salary: 18400, SS: 1000, Age: 35, Payers: 1})
	taper2Res := irpf.Compute(irpf.IrpfInput{Salary: 18400, SS: 1000, Age: 35, Payers: 2, SecondPayer: 5000})
	smiRes := irpf.Compute(irpf.IrpfInput{Salary: 15876, SS: 1024, Age: 35, Payers: 1})
	foreignRes := irpf.Compute(irpf.IrpfInput{Salary: 25000, SS: 1600, Age: 35, Payers: 1})
	canariasRes := irpf.Compute(irpf.IrpfInput{Salary: 28000, SS: 1800, Age: 40, Payers: 1})

	scenarios := []ProfileScenario{
		{
			ID:                "typical_median",
			Group:             "positive",
			Label:             "Español mediano (23.350 €)",
			Subtitle:          "Salario mediano INE · Península/Baleares · 1 pagador",
			Territory:         "Territorio común (Península / Baleares)",
			SpanishNational:   true,
			DaysInSpain:       365,
			GrossSalaryEuros:  23350,
			ConsumptionEuros:  10000,
			VatRateLabel:      "21% general (Art. 90.Uno LIVA)",
			IrpfCents:         medianRes.CuotaResultanteCents,
			IrpfFormatted:     irpf.FormatEuros(medianRes.CuotaResultanteCents),
			IvaCents:          210000,
			IvaFormatted:      irpf.FormatEuros(210000),
			IsContribuyente:   true,
			MustFile:          medianRes.MustFile,
			MustWithhold:      true,
			HasIrpfDirect:     true,
			HasIrpfFiling:     true,
			HasIva:            true,
			HasBindingMandate: true,
			EnforcementLabel:  "Apremio, embargo y sanción Art. 191 LGT (50% a 150%)",
			TheoremName:       "typical_median_spaniard_mandate",
			Verdict:           "MANDATO PLENO (IRPF + IVA)",
			Explanation:       "Cumple los tres cauces a la vez: contribuyente habitual (> 183 días), obligado a declarar e ingresar (Art. 96-97 LIRPF), sometido a retención en nómina (Art. 99) y obligado a soportar IVA en su consumo diario (Art. 88.Uno LIVA).",
		},
		{
			ID:                "under_22k_single",
			Group:             "boundary",
			Label:             "18.400 € · 1 pagador",
			Subtitle:          "Exento de declarar (Art. 96), pero paga IRPF vía retención",
			Territory:         "Territorio común (Península / Baleares)",
			SpanishNational:   true,
			DaysInSpain:       365,
			GrossSalaryEuros:  18400,
			ConsumptionEuros:  8000,
			VatRateLabel:      "21% general (Art. 90.Uno LIVA)",
			IrpfCents:         taper1Res.CuotaResultanteCents,
			IrpfFormatted:     irpf.FormatEuros(taper1Res.CuotaResultanteCents),
			IvaCents:          168000,
			IvaFormatted:      irpf.FormatEuros(168000),
			IsContribuyente:   true,
			MustFile:          taper1Res.MustFile,
			MustWithhold:      true,
			HasIrpfDirect:     true,
			HasIrpfFiling:     false,
			HasIva:            true,
			HasBindingMandate: true,
			EnforcementLabel:  "Retención obligatoria Art. 99 LIRPF + LGT Arts. 23 y 35.2.h",
			TheoremName:       "below_22k_exempt_from_filing_but_owes_irpf",
			Verdict:           "SIN DECLARACIÓN, PERO CON MANDATO DE IRPF",
			Explanation:       "Refuta el mito «por debajo de 22.000 € no se paga IRPF»: aunque el Art. 96.2.a exime de presentar autoliquidación con un solo pagador, la cuota es estrictamente positiva: 1.006,99 € (cuota íntegra de 1.336,68 € menos 329,69 € de la deducción de la DA 61.ª para 2026) y se exige mediante retención en origen.",
		},
		{
			ID:                "under_22k_two_payers",
			Group:             "positive",
			Label:             "18.400 € · 2 pagadores",
			Subtitle:          "2.º pagador = 5.000 € (> 1.500 €) · Umbral baja a 15.876 €",
			Territory:         "Territorio común (Península / Baleares)",
			SpanishNational:   true,
			DaysInSpain:       365,
			GrossSalaryEuros:  18400,
			ConsumptionEuros:  8000,
			VatRateLabel:      "21% general (Art. 90.Uno LIVA)",
			IrpfCents:         taper2Res.CuotaResultanteCents,
			IrpfFormatted:     irpf.FormatEuros(taper2Res.CuotaResultanteCents),
			IvaCents:          168000,
			IvaFormatted:      irpf.FormatEuros(168000),
			IsContribuyente:   true,
			MustFile:          taper2Res.MustFile,
			MustWithhold:      true,
			HasIrpfDirect:     true,
			HasIrpfFiling:     true,
			HasIva:            true,
			HasBindingMandate: true,
			EnforcementLabel:  "Autoliquidación obligatoria Art. 96.3.a y 97.1 + apremio",
			TheoremName:       "two_payer_18400_must_file_and_pay",
			Verdict:           "OBLIGADO A DECLARAR E INGRESAR",
			Explanation:       "Con exactamente el mismo salario bruto y la misma cuota (1.006,99 € tras la deducción de la DA 61.ª), repartir los ingresos entre dos pagadores con > 1.500 € del segundo activa la obligación formal de declarar (Art. 96.3.a LIRPF).",
		},
		{
			ID:                "smi",
			Group:             "boundary",
			Label:             "Trabajador SMI (15.876 €)",
			Subtitle:          "Cuota IRPF = 0,00 € (RDL 4/2024), pero soporta IVA",
			Territory:         "Territorio común (Península / Baleares)",
			SpanishNational:   true,
			DaysInSpain:       365,
			GrossSalaryEuros:  15876,
			ConsumptionEuros:  6000,
			VatRateLabel:      "10% reducido (Art. 91 LIVA)",
			IrpfCents:         smiRes.CuotaResultanteCents,
			IrpfFormatted:     irpf.FormatEuros(smiRes.CuotaResultanteCents),
			IvaCents:          60000,
			IvaFormatted:      irpf.FormatEuros(60000),
			IsContribuyente:   true,
			MustFile:          smiRes.MustFile,
			MustWithhold:      false,
			HasIrpfDirect:     false,
			HasIrpfFiling:     false,
			HasIva:            true,
			HasBindingMandate: true,
			EnforcementLabel:  "Sin cuota IRPF; repercusión obligatoria IVA Art. 88.Uno LIVA",
			TheoremName:       "smi_resident_no_direct_irpf_but_iva_mandate",
			Verdict:           "0 € EN IRPF · MANDATO INDIRECTO (IVA)",
			Explanation:       "Muestra el suelo de capacidad económica (Art. 31.1 CE): la reducción del Art. 20 (7.302 €) iguala la base al mínimo personal (5.550 €), anulando la obligación directa de pago de IRPF; pero el consumo gravado sí genera mandato legal de IVA.",
		},
		{
			ID:                "emigrant",
			Group:             "boundary",
			Label:             "Español en el extranjero",
			Subtitle:          "Nacional español · 30 días en España · 100.000 € fuera",
			Territory:         "Extranjero (fuera de territorio español)",
			SpanishNational:   true,
			DaysInSpain:       30,
			GrossSalaryEuros:  100000,
			ConsumptionEuros:  0,
			VatRateLabel:      "No aplicable fuera de TAI",
			IrpfCents:         0,
			IrpfFormatted:     irpf.FormatEuros(0),
			IvaCents:          0,
			IvaFormatted:      irpf.FormatEuros(0),
			IsContribuyente:   false,
			MustFile:          false,
			MustWithhold:      false,
			HasIrpfDirect:     false,
			HasIrpfFiling:     false,
			HasIva:            false,
			HasBindingMandate: false,
			EnforcementLabel:  "Ninguna (no sujeto a LIRPF ni LIVA)",
			TheoremName:       "spanish_nationality_alone_not_sufficient",
			Verdict:           "SIN MANDATO ESPAÑOL (DISPROOF)",
			Explanation:       "Refuta la tributación por mera ciudadanía: a diferencia de EE. UU., la nacionalidad española por sí sola no basta para ser contribuyente del IRPF si se reside en el extranjero (sin cuarentena fiscal del Art. 8.2 ni destino diplomático del Art. 10).",
		},
		{
			ID:                "foreign_resident",
			Group:             "positive",
			Label:             "Extranjero residente (25.000 €)",
			Subtitle:          "Sin nacionalidad española · 300 días/año en España",
			Territory:         "Territorio común (Península / Baleares)",
			SpanishNational:   false,
			DaysInSpain:       300,
			GrossSalaryEuros:  25000,
			ConsumptionEuros:  8000,
			VatRateLabel:      "21% general (Art. 90.Uno LIVA)",
			IrpfCents:         foreignRes.CuotaResultanteCents,
			IrpfFormatted:     irpf.FormatEuros(foreignRes.CuotaResultanteCents),
			IvaCents:          168000,
			IvaFormatted:      irpf.FormatEuros(168000),
			IsContribuyente:   true,
			MustFile:          foreignRes.MustFile,
			MustWithhold:      true,
			HasIrpfDirect:     true,
			HasIrpfFiling:     true,
			HasIva:            true,
			HasBindingMandate: true,
			EnforcementLabel:  "Apremio, embargo y sanción Art. 191 LGT",
			TheoremName:       "foreign_resident_has_tax_mandate",
			Verdict:           "MANDATO PLENO (ART. 31.1 CE «TODOS»)",
			Explanation:       "El Art. 31.1 CE utiliza «Todos» (a diferencia de «Los españoles» en el Art. 30.1) y el Art. 8.1.a LIRPF fija el punto de conexión en la residencia habitual (> 183 días): el residente extranjero no diplomático soporta idéntico mandato fiscal.",
		},
		{
			ID:                "foral",
			Group:             "boundary",
			Label:             "País Vasco / Navarra",
			Subtitle:          "Régimen foral (DA 1.ª CE, Art. 4.2 LIRPF) + IVA estatal",
			Territory:         "Territorios Históricos (País Vasco / Navarra)",
			SpanishNational:   true,
			DaysInSpain:       365,
			GrossSalaryEuros:  30000,
			ConsumptionEuros:  10000,
			VatRateLabel:      "21% general (Art. 90.Uno LIVA)",
			IrpfCents:         0,
			IrpfFormatted:     "Norma foral (Concierto/Convenio)",
			IvaCents:          210000,
			IvaFormatted:      irpf.FormatEuros(210000),
			IsContribuyente:   false,
			MustFile:          false,
			MustWithhold:      false,
			HasIrpfDirect:     false,
			HasIrpfFiling:     false,
			HasIva:            true,
			HasBindingMandate: true,
			EnforcementLabel:  "IVA estatal Art. 88.Uno LIVA + normativa foral IRPF propia",
			TheoremName:       "foral_resident_common_irpf_carveout_but_iva",
			Verdict:           "IRPF FORAL · IVA ESTATAL APLICABLE",
			Explanation:       "La Ley 35/2006 (Art. 4.2) y la LGT (Art. 1.1) dejan expresamente a salvo el Concierto y el Convenio Económico (DA 1.ª CE), donde rige el IRPF foral; sin embargo, el IVA de la Ley 37/1992 sí resulta directamente aplicable.",
		},
		{
			ID:                "canarias",
			Group:             "boundary",
			Label:             "Residente en Canarias (28.000 €)",
			Subtitle:          "IRPF estatal (Art. 4.3 LIRPF) · Excluido de IVA (aplica IGIC)",
			Territory:         "Canarias (territorio común IRPF / fuera TAI IVA)",
			SpanishNational:   true,
			DaysInSpain:       365,
			GrossSalaryEuros:  28000,
			ConsumptionEuros:  10000,
			VatRateLabel:      "Excluido de IVA (Art. 3.Dos.1.º.b LIVA → IGIC)",
			IrpfCents:         canariasRes.CuotaResultanteCents,
			IrpfFormatted:     irpf.FormatEuros(canariasRes.CuotaResultanteCents),
			IvaCents:          0,
			IvaFormatted:      "0,00 € IVA (aplica IGIC)",
			IsContribuyente:   true,
			MustFile:          canariasRes.MustFile,
			MustWithhold:      true,
			HasIrpfDirect:     true,
			HasIrpfFiling:     true,
			HasIva:            false,
			HasBindingMandate: true,
			EnforcementLabel:  "Apremio y sanción LGT para IRPF estatal",
			TheoremName:       "canarias_irpf_yes_iva_no",
			Verdict:           "IRPF ESTATAL SÍ · IVA NO (IGIC)",
			Explanation:       "En Canarias rige plenamente el IRPF estatal (Art. 4.3 LIRPF), generando mandato directo de declaración e ingreso; en cambio, el Art. 3.Dos.1.º.b LIVA excluye el archipiélago del IVA estatal (rige el IGIC).",
		},
		{
			ID:                "zero_capacity",
			Group:             "boundary",
			Label:             "Sin renta ni consumo gravado",
			Subtitle:          "Dependiente / menor · 365 días en España · 0 € renta y 0 € IVA",
			Territory:         "Territorio común (Península / Baleares)",
			SpanishNational:   true,
			DaysInSpain:       365,
			GrossSalaryEuros:  0,
			ConsumptionEuros:  0,
			VatRateLabel:      "Sin consumo gravado",
			IrpfCents:         0,
			IrpfFormatted:     irpf.FormatEuros(0),
			IvaCents:          0,
			IvaFormatted:      irpf.FormatEuros(0),
			IsContribuyente:   true,
			MustFile:          false,
			MustWithhold:      false,
			HasIrpfDirect:     false,
			HasIrpfFiling:     false,
			HasIva:            false,
			HasBindingMandate: false,
			EnforcementLabel:  "Ninguna (ausencia de hecho imponible y capacidad económica)",
			TheoremName:       "zero_income_zero_consumption_no_mandate",
			Verdict:           "SIN MANDATO (SIN IMPUESTO DE CAPITACIÓN)",
			Explanation:       "Demuestra que España no impone un impuesto incondicional por existir o residir: sin realización de hecho imponible (Art. 20.1 LGT) ni capacidad económica (Art. 31.1 CE), no nace obligación tributaria alguna.",
		},
	}

	theorems := []irpf.TheoremInfo{
		{
			Name:    "allMandateLocs_inForce",
			Module:  "TaxMandate.Corpus",
			Axioms:  "propext, Classical.choice, Quot.sound",
			Summary: "Verifica directamente sobre los objetos BOE de EsLaw que los 110 preceptos y subdivisiones de las 7 normas de la cadena (CE, CC, LGT, LIRPF, RIRPF, LIVA, CP) existen y están vigentes (.inForce).",
		},
		{
			Name:    "mandateRefs_sound",
			Module:  "TaxMandate.Corpus",
			Axioms:  "propext, Classical.choice, Quot.sound",
			Summary: "Prueba mediante Ref.all_sound que las 27 remisiones normativas que enlazan CE → LGT → LIRPF/RIRPF/LIVA → ejecución y sanción resuelven a preceptos vivos del BOE.",
		},
		{
			Name:    "universal_typical_wage_earner_mandate",
			Module:  "TaxMandate.Theorems",
			Axioms:  "propext, Classical.choice, Quot.sound",
			Summary: "Teorema universal: todo asalariado residente habitual en territorio común por encima del umbral del Art. 96 cuya base supere el mínimo personal/familiar en ≥ 1 € soporta un mandato coactivo de IRPF, con independencia de su CC.AA.",
		},
		{
			Name:    "typical_median_spaniard_mandate",
			Module:  "TaxMandate.Theorems",
			Axioms:  "propext, Classical.choice, Quot.sound",
			Summary: "Testigo constructivo del trabajador mediano INE (23.350 € brutos, 1.506 € SS, 10.000 € consumo): cuota IRPF exacta de 3.085,56 €, IVA de 2.100,00 €, obligación de declarar e ingresar y ejecutividad vía apremio.",
		},
		{
			Name:    "universal_iva_consumer_mandate",
			Module:  "TaxMandate.Theorems",
			Axioms:  "propext, Classical.choice, Quot.sound",
			Summary: "Todo adquirente de bienes o servicios no exentos (≥ 1 €, tipo ≥ 4%) en Península o Baleares (incluidos territorios forales) soporta un mandato legal indirecto de IVA (Art. 88.Uno LIVA y Art. 35.2.g LGT), incluso con renta 0 €.",
		},
		{
			Name:    "spanish_nationality_alone_not_sufficient",
			Module:  "TaxMandate.Theorems",
			Axioms:  "propext, Classical.choice, Quot.sound",
			Summary: "Disproof de tributación por ciudadanía: un nacional español residente en el extranjero (30 días en España, 100.000 € fuera) no soporta mandato de IRPF ni IVA español.",
		},
		{
			Name:    "below_22k_exempt_from_filing_but_owes_irpf",
			Module:  "TaxMandate.Theorems",
			Axioms:  "propext, Classical.choice, Quot.sound",
			Summary: "Refuta el mito de los 22.000 €: a 18.400 € con un pagador no existe obligación de declarar (Art. 96.2.a), pero sí un mandato directo de IRPF de 1.006,99 € (cuota íntegra de 1.336,68 € menos la deducción de la DA 61.ª) exigido vía retención obligatoria (Art. 99).",
		},
		{
			Name:    "mandate_independent_of_subject_claims",
			Module:  "TaxMandate.Theorems",
			Axioms:  "Ninguno",
			Summary: "Invarianza formal frente a ignorancia de la ley (Art. 6.1 CC), renuncia unilateral (Art. 9.1 CE, Art. 18 LGT) o pactos privados de exclusión (Art. 17.5 LGT, Art. 88.Uno LIVA).",
		},
		{
			Name:    "no_tax_without_formal_law",
			Module:  "TaxMandate.Theorems",
			Axioms:  "Ninguno",
			Summary: "Reserva de ley constitucional (Arts. 31.3 y 133.1 CE; Art. 8 LGT): sin ley formal aprobada por las Cortes, ninguna exigencia administrativa puede generar un mandato tributario válido.",
		},
		{
			Name:    "spanish_tax_mandate_main_theorem",
			Module:  "TaxMandate.Theorems",
			Axioms:  "propext, Classical.choice, Quot.sound",
			Summary: "Teorema maestro que une la integridad BOE (110 preceptos, 27 remisiones), las pruebas universales y constructivas de existencia y las seis fronteras negativas y constitucionales.",
		},
	}

	return inertia.Render("TaxMandate/Show", inertia.Props{
		"tiers":     tiers,
		"scenarios": scenarios,
		"theorems":  theorems,
		"stats": Stats{
			LocsInForce:   110,
			RefsSound:     27,
			Statutes:      7,
			TheoremsCount: len(theorems),
		},
	})
}

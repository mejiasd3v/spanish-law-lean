package calculators

import (
	"strconv"
	"strings"

	"go.laravel.com/inertia"
	"go.laravel.com/web"

	"app/calculators"
	"app/irpf"
)

// Index renders the modular hub of live and planned Spanish fiscal calculators.
func Index(r *web.Request) *web.Response {
	return inertia.Render("Calculators/Index", inertia.Props{
		"calculators": calculators.Registry(),
	})
}

// IrpfShow renders the interactive IRPF calculator page with initial settlement,
// marginal/effective rate curve, canonical presets, and Lean 4 theorems.
func IrpfShow(r *web.Request) *web.Response {
	input := parseIrpfQuery(r)
	result := irpf.Compute(input)
	curve := irpf.BuildCurve(input)

	return inertia.Render("Calculators/Irpf", inertia.Props{
		"initialInput":  input,
		"initialResult": result,
		"curve":         curve,
		"presets":       irpf.Presets(),
		"theorems":      irpf.Theorems(),
	})
}

// APIIrpfGet computes an IRPF settlement from query parameters.
func APIIrpfGet(r *web.Request) *web.Response {
	input := parseIrpfQuery(r)
	return irpfJSONResponse(input)
}

// APIIrpfPost computes an IRPF settlement from a JSON or form request body.
func APIIrpfPost(r *web.Request) *web.Response {
	input := irpf.IrpfInput{
		Age:        35,
		Disability: irpf.DisabilityNone,
		Payers:     1,
	}
	if err := r.BindInto(&input); err != nil {
		return web.Fail(err)
	}
	return irpfJSONResponse(input.Normalize())
}

func irpfJSONResponse(input irpf.IrpfInput) *web.Response {
	input = input.Normalize()
	return web.JSON(map[string]any{
		"input":  input,
		"result": irpf.Compute(input),
		"curve":  irpf.BuildCurve(input),
	})
}

func parseIrpfQuery(r *web.Request) irpf.IrpfInput {
	q := r.URL.Query()
	if len(q) == 0 {
		return irpf.DefaultInput()
	}

	in := irpf.IrpfInput{
		Age:        35,
		Disability: strings.TrimSpace(q.Get("disability")),
		Payers:     1,
	}
	if v, ok := parseIntParam(q.Get("salary")); ok {
		in.Salary = v
	}
	if v, ok := parseIntParam(q.Get("ss")); ok {
		in.SS = v
	}
	if v, ok := parseIntParam(q.Get("other")); ok {
		in.Other = v
	}
	if v, ok := parseIntParam(q.Get("savings")); ok {
		in.Savings = v
	}
	if v, ok := parseIntParam(q.Get("children")); ok {
		in.Children = v
	}
	if v, ok := parseIntParam(q.Get("under3")); ok {
		in.Under3 = v
	}
	if v, ok := parseIntParam(q.Get("age")); ok {
		in.Age = v
	}
	if v, ok := parseIntParam(q.Get("asc65")); ok {
		in.Asc65 = v
	}
	if v, ok := parseIntParam(q.Get("asc75")); ok {
		in.Asc75 = v
	}
	if v, ok := parseIntParam(q.Get("payers")); ok {
		in.Payers = v
	}
	if v, ok := parseIntParam(q.Get("secondPayer")); ok {
		in.SecondPayer = v
	} else if v, ok := parseIntParam(q.Get("second_payer")); ok {
		in.SecondPayer = v
	}
	return in.Normalize()
}

func parseIntParam(raw string) (int, bool) {
	raw = strings.TrimSpace(raw)
	if raw == "" {
		return 0, false
	}
	v, err := strconv.Atoi(raw)
	if err != nil {
		return 0, false
	}
	return v, true
}

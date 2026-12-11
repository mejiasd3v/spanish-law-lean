# Ley Probada: web app

The public Spanish-language site for the Lean 4 formalization in this repository. It shows the
EsLaw corpus results (laws, cross-references, detected faults), the verified IRPF calculator, the
TaxMandate and TitleX analyses, and the BillLint demo.

Stack: [Laravel for Go](https://laravel.com/go/docs) backend, Inertia + React + TypeScript +
Tailwind frontend. There is no database: the corpus is embedded into the binary from `data/`.

## Data

`data/*.json(l)` is generated. Do not edit it by hand. Regenerate it from the pipeline with
`tools/sync_web_data.py` at the repository root. `services/corpus.go` decodes it at startup.

## Run locally

```sh
npm ci
npm run build          # or `npm run dev` for Vite + Go with live reload
cp .env.example .env
go run . key:generate  # writes APP_KEY to .env
go run .               # http://localhost:8000
```

## Checks

```sh
go vet ./...
go test ./...
npm run types:check
npm run check
```

## Routes

| Path | Page |
| --- | --- |
| `/` | Summary, featured faults, law table |
| `/errores`, `/errores/{id}` | Fault explorer and fault detail |
| `/calculadoras`, `/calculadoras/irpf` | Calculators |
| `/deber-tributario` | TaxMandate |
| `/titulo-x` | TitleX |
| `/linter` | BillLint |
| `/metodo` | Method, trust base, and sources |
| `/api/summary`, `/api/faults`, `/api/calculators/irpf` | JSON API |

## Deploy

`Dockerfile` builds a single image (assets, SSR bundle, Go binary). `railway.json` points Railway
at it and uses `/up` as the health check.

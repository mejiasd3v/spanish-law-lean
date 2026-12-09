package services

import (
	"context"

	laravel "go.laravel.com"
	"go.laravel.com/config"
)

type Services struct {
	Corpus *CorpusStore
}

func New(env *config.Env, app *laravel.App) Services {
	corpus, err := NewCorpusStore()
	if err != nil {
		panic(err)
	}

	return Services{
		Corpus: corpus,
	}
}

func From(ctx context.Context) *Services {
	return laravel.ServicesOf[*Services](ctx)
}

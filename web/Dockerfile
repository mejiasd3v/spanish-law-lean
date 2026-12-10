# syntax=docker/dockerfile:1

# Stage 1: Build Vite + React + Inertia frontend assets and the self-contained SSR bundle
FROM node:22-slim AS assets
WORKDIR /build

COPY package.json package-lock.json ./
RUN npm ci

COPY tsconfig.json vite.config.ts ./
COPY resources ./resources
COPY public ./public
RUN npm run build:ssr

# Stage 2: Build stateless single-binary Laravel Go backend (with embedded corpus data & views)
FROM golang:1.27-bookworm AS backend
WORKDIR /build

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /build/app .

# Stage 3: Minimal production runtime
FROM debian:bookworm-slim AS runtime
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=backend /build/app /app/app
COPY --from=assets /build/public /app/public
COPY --from=assets /build/bootstrap/ssr /app/bootstrap/ssr
COPY --from=assets /usr/local/bin/node /usr/local/bin/node
RUN mkdir -p /app/storage/framework/sessions /app/storage/logs

RUN cat <<'EOF' > /app/entrypoint.sh && chmod +x /app/entrypoint.sh
#!/bin/sh
set -eu

export SERVER_PORT="${PORT:-8000}"

if [ -z "${APP_URL:-}" ] && [ -n "${RAILWAY_PUBLIC_DOMAIN:-}" ]; then
  export APP_URL="https://${RAILWAY_PUBLIC_DOMAIN}"
fi

if [ -z "${APP_KEY:-}" ]; then
  export APP_KEY="$(/app/app key:generate --show)"
fi

# Inertia SSR server on 127.0.0.1:13714. If it is down, the app falls back to client rendering.
node /app/bootstrap/ssr/app.js &

exec /app/app
EOF

ENV APP_NAME="Ley Probada" \
    APP_URL="https://leyprobada.mejiasdev.com" \
    APP_ENV=production \
    APP_DEBUG=false \
    LOG_CHANNEL=stderr \
    SESSION_DRIVER=cookie \
    CACHE_STORE=memory \
    QUEUE_CONNECTION=sync \
    FEATURE_STORE=memory \
    WORKFLOW_STORE=memory \
    SEARCH_ENGINE=discard \
    BROADCAST_CONNECTION=discard \
    INERTIA_SSR=true \
    NODE_ENV=production \
    SERVER_HOST=0.0.0.0

EXPOSE 8000

ENTRYPOINT ["/app/entrypoint.sh"]

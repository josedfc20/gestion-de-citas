# syntax=docker/dockerfile:1
# Imagen de producción de la web (paso 7a): la web compilada dentro de Caddy, que
# la sirve, reenvía /api al backend y consigue solo el certificado HTTPS.

# Etapa 1: compilar la web. Los archivos que salen son los mismos para Intel y
# ARM, así que corre en la arquitectura de quien construye (BUILDPLATFORM).
FROM --platform=$BUILDPLATFORM node:26.15.1-alpine AS compilar
WORKDIR /fuente
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci
COPY . .
RUN npm run build

# Etapa 2: el programa Caddy, compilado aquí con un Go y unas librerías más nuevas
# que las de la imagen oficial, que traen avisos de seguridad ya arreglados
# (golang.org/x/net y la librería estándar de Go). Es la misma versión de Caddy.
# Cuando la imagen oficial traiga las versiones arregladas, esta etapa se borra.
# Guía: docs/guias/dependencias.md, "Caddy compilado".
FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine AS caddy
ARG TARGETOS
ARG TARGETARCH
RUN go install github.com/caddyserver/xcaddy/cmd/xcaddy@v0.4.7
RUN --mount=type=cache,target=/root/go/pkg/mod \
    GOOS=$TARGETOS GOARCH=$TARGETARCH CGO_ENABLED=0 xcaddy build v2.11.9 \
        --output /caddy \
        --replace golang.org/x/net=golang.org/x/net@v0.64.0 \
        --replace github.com/klauspost/compress=github.com/klauspost/compress@v1.20.2

# Etapa 3: la imagen oficial de Caddy con nuestro programa, la web en /srv y su
# configuración.
FROM caddy:2.11.9-alpine
COPY --from=caddy /caddy /usr/bin/caddy
# Los parches de seguridad de Alpine (busybox, openssl...) salen antes que una imagen
# nueva de Caddy: se aplican al construir para que Trivy no encuentre avisos con arreglo.
# PARCHES cambia cada día en la CI: así la caché no guarda parches viejos.
ARG PARCHES=
RUN apk upgrade --no-cache
COPY Caddyfile /etc/caddy/Caddyfile
COPY --from=compilar /fuente/dist/ /srv/

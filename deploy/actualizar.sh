#!/usr/bin/env bash
# Actualiza el servidor a otra versión publicada (paso 7e).
#   deploy/actualizar.sh 1.0.1
# Hace una copia de seguridad, trae los scripts y el Compose de esa versión,
# cambia VERSION en .env.prod, descarga las imágenes y reinicia lo que haya cambiado.
# shellcheck source=deploy/comun.sh
source "$(dirname "$0")/comun.sh"

# Todo dentro de una función: git cambia este mismo archivo a mitad de la ejecución,
# y bash ya lo habrá leído entero.
principal() {
    version="${1:-}"
    if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]]; then
        echo "Uso: deploy/actualizar.sh <versión sin la v>, por ejemplo 1.0.1. Ahora: $(valor VERSION)" >&2
        exit 1
    fi

    # La primera vez aún no hay base de datos que copiar.
    if [[ -n "$(compose ps --status running -q postgres)" ]]; then
        mensaje "Copia de seguridad antes de actualizar..."
        "$RAIZ/deploy/copia-seguridad.sh"
    fi

    mensaje "Trayendo la versión v$version del repositorio..."
    git fetch --quiet --tags origin
    git checkout --quiet "v$version"

    sed -i "s/^VERSION=.*/VERSION=$version/" .env.prod
    mensaje "Descargando las imágenes $version..."
    compose pull --quiet
    compose up -d --wait --remove-orphans
    mensaje "Actualizado a la versión $version."
}

principal "$@"
exit

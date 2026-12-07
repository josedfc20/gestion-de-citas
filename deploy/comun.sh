# shellcheck shell=bash
# Funciones comunes de los scripts de deploy/. No se ejecuta solo: lo cargan los demás.
# Todo se hace desde la raíz del repositorio, con el Compose y el .env.prod de producción.

set -euo pipefail

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$RAIZ"

if [[ ! -f .env.prod ]]; then
    echo "No encuentro $RAIZ/.env.prod. Créalo a partir de .env.prod.example (docs/guias/desplegar.md)." >&2
    exit 1
fi

compose() {
    docker compose -f docker-compose.prod.yml --env-file .env.prod "$@"
}

# Lee una variable de .env.prod sin ejecutar el archivo (la última si se repite).
valor() {
    grep -E "^$1=" .env.prod | tail -n 1 | cut -d= -f2- || true
}

# Ejecuta un comando de PostgreSQL dentro de su contenedor, con su usuario.
en_postgres() {
    compose exec -T postgres "$@"
}

mensaje() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $*"
}

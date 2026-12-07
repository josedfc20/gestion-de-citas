#!/usr/bin/env bash
# Vuelve a cargar una copia de seguridad (paso 7e). Sustituye TODOS los datos actuales.
#   deploy/restaurar.sh copias/gestion_de_citas-2026-12-08_030000.sql.gz
#   deploy/restaurar.sh --si copias/...   (sin preguntar; lo usa la CI)
# shellcheck source=deploy/comun.sh
source "$(dirname "$0")/comun.sh"

confirmar=true
if [[ "${1:-}" == "--si" ]]; then
    confirmar=false
    shift
fi
copia="${1:-}"
if [[ -z "$copia" || ! -f "$copia" ]]; then
    echo "Uso: deploy/restaurar.sh <copia .sql.gz>. Copias disponibles:" >&2
    { ls -1t "${COPIAS_DIR:-$RAIZ/copias}"/gestion_de_citas-*.sql.gz 2> /dev/null || echo "  (ninguna)"; } >&2
    exit 1
fi

if $confirmar; then
    read -r -p "Se borrarán los datos actuales y se cargará $copia. Escribe SI para seguir: " respuesta
    [[ "$respuesta" == "SI" ]] || { echo "Cancelado."; exit 1; }
fi

mensaje "Parando el backend..."
compose stop backend
# Una sola transacción: si algo falla, la base de datos se queda como estaba.
# shellcheck disable=SC2016 # Las variables se expanden dentro del contenedor, no aquí.
gunzip -c "$copia" | en_postgres sh -c \
    'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" --quiet -v ON_ERROR_STOP=1 --single-transaction' > /dev/null
mensaje "Copia cargada. Arrancando el backend..."
compose up -d --wait backend
mensaje "Restauración terminada."

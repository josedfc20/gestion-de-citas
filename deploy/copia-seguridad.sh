#!/usr/bin/env bash
# Copia de seguridad de la base de datos (paso 7e). Cada noche desde cron.
# Guarda un .sql.gz en copias/ y borra los de más de COPIAS_DIAS días (7 por defecto).
#   deploy/copia-seguridad.sh
# shellcheck source=deploy/comun.sh
source "$(dirname "$0")/comun.sh"

DESTINO="${COPIAS_DIR:-$RAIZ/copias}"
DIAS="${COPIAS_DIAS:-7}"

umask 077
mkdir -p "$DESTINO"
archivo="$DESTINO/gestion_de_citas-$(date +%Y-%m-%d_%H%M%S).sql.gz"

# --clean --if-exists: al restaurar, borra lo que haya antes de crearlo de nuevo.
# Con pipefail, si pg_dump falla no queda una copia a medias.
# shellcheck disable=SC2016 # Las variables se expanden dentro del contenedor, no aquí.
en_postgres sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" --clean --if-exists --no-owner' \
    | gzip > "$archivo.parcial"
mv "$archivo.parcial" "$archivo"

find "$DESTINO" -name 'gestion_de_citas-*.sql.gz' -mtime +"$((DIAS - 1))" -delete
mensaje "Copia creada: $archivo ($(du -h "$archivo" | cut -f1)). Copias guardadas: $(find "$DESTINO" -name 'gestion_de_citas-*.sql.gz' | wc -l)."

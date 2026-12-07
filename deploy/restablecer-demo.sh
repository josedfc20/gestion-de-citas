#!/usr/bin/env bash
# Restablece la demo pública (paso 7e). Cada noche desde cron.
# Borra la base de datos y la crea vacía; al arrancar, el backend aplica las
# migraciones y vuelve a crear el administrador (ADMIN_*) y los datos de demo.
# Lo que hayan cambiado los visitantes (y la contraseña del admin) vuelve al principio.
#   deploy/restablecer-demo.sh
# shellcheck source=deploy/comun.sh
source "$(dirname "$0")/comun.sh"

if [[ "$(valor PERFILES)" != *demo* ]]; then
    echo "PERFILES no incluye 'demo' en .env.prod: no restablezco una base de datos que no es de demostración." >&2
    exit 1
fi

mensaje "Parando el backend..."
compose stop backend
# shellcheck disable=SC2016 # Las variables se expanden dentro del contenedor, no aquí.
en_postgres sh -c 'psql -U "$POSTGRES_USER" -d postgres --quiet -v ON_ERROR_STOP=1 \
    -c "DROP DATABASE IF EXISTS \"$POSTGRES_DB\" WITH (FORCE)" \
    -c "CREATE DATABASE \"$POSTGRES_DB\""'
mensaje "Base de datos vacía. Arrancando el backend (crea de nuevo los datos de demo)..."
compose up -d --wait backend
mensaje "Demo restablecida."

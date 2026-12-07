#!/usr/bin/env bash
# Avisa a DuckDNS de la IP pública del servidor (paso 7e). Cada 5 minutos desde cron.
# Necesita DUCKDNS_SUBDOMINIO y DUCKDNS_TOKEN en .env.prod. Solo escribe si falla.
#   deploy/duckdns.sh
# shellcheck source=deploy/comun.sh
source "$(dirname "$0")/comun.sh"

subdominio="$(valor DUCKDNS_SUBDOMINIO)"
token="$(valor DUCKDNS_TOKEN)"
if [[ -z "$subdominio" || -z "$token" ]]; then
    echo "Faltan DUCKDNS_SUBDOMINIO o DUCKDNS_TOKEN en .env.prod." >&2
    exit 1
fi

# La dirección va por la entrada estándar para que el token no salga en la lista de procesos.
# ip= vacío: DuckDNS usa la IP desde la que llega la petición.
respuesta="$(printf 'url = "https://www.duckdns.org/update?domains=%s&token=%s&ip="\n' "$subdominio" "$token" \
    | curl -fsS --max-time 20 -K -)"
if [[ "$respuesta" != "OK" ]]; then
    echo "DuckDNS respondió '$respuesta': revisa DUCKDNS_SUBDOMINIO y DUCKDNS_TOKEN." >&2
    exit 1
fi

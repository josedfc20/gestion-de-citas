#!/usr/bin/env bash
# Prepara un servidor Ubuntu nuevo (paso 7e). Se ejecuta UNA vez, con sudo:
#   curl -fsSL https://raw.githubusercontent.com/josedfc20/gestion-de-citas/main/deploy/preparar-servidor.sh -o preparar.sh
#   sudo bash preparar.sh
# Instala Docker y git, abre 80 y 443 en el cortafuegos de Ubuntu, añade 2 GB de
# swap, pone la hora de Madrid, activa las actualizaciones de seguridad automáticas, descarga el
# repositorio en /opt/gestion-de-citas e instala las tareas de cron.
set -euo pipefail

REPO="https://github.com/josedfc20/gestion-de-citas.git"
DESTINO="/opt/gestion-de-citas"
USUARIO="${SUDO_USER:-ubuntu}"

if [[ $EUID -ne 0 ]]; then
    echo "Ejecútalo con sudo: sudo bash $0" >&2
    exit 1
fi
paso() { echo; echo "==> $*"; }

paso "Actualizando el sistema"
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get upgrade -yq
apt-get install -yq ca-certificates curl git unattended-upgrades iptables-persistent

paso "Instalando Docker (repositorio oficial)"
if ! command -v docker > /dev/null; then
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    chmod a+r /etc/apt/keyrings/docker.asc
    # shellcheck source=/dev/null
    codename="$(. /etc/os-release && echo "$VERSION_CODENAME")"
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $codename stable" \
        > /etc/apt/sources.list.d/docker.list
    apt-get update -q
    apt-get install -yq docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi
systemctl enable --now docker
usermod -aG docker "$USUARIO"

paso "Abriendo los puertos 80 y 443 en el cortafuegos de Ubuntu"
# Las imágenes de Ubuntu de Oracle cierran todo salvo el 22 con una regla REJECT
# al final de INPUT. Las reglas nuevas van justo antes de ella.
abrir() {
    local protocolo="$1" puerto="$2"
    if ! iptables -C INPUT -p "$protocolo" --dport "$puerto" -m state --state NEW -j ACCEPT 2> /dev/null; then
        local posicion
        posicion="$(iptables -L INPUT --line-numbers -n | awk '$2 == "REJECT" { print $1; exit }')"
        iptables -I INPUT "${posicion:-1}" -p "$protocolo" --dport "$puerto" -m state --state NEW -j ACCEPT
    fi
}
abrir tcp 80
abrir tcp 443
abrir udp 443
netfilter-persistent save

paso "Memoria de intercambio (swap) de 2 GB, por si algún día falta memoria"
if ! swapon --show | grep -q /swapfile; then
    fallocate -l 2G /swapfile
    chmod 600 /swapfile
    mkswap /swapfile > /dev/null
    swapon /swapfile
    grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

paso "Zona horaria de Madrid (para las horas de cron)"
timedatectl set-timezone Europe/Madrid

paso "Actualizaciones de seguridad automáticas"
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'CONF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
CONF

paso "Descargando la aplicación en $DESTINO"
if [[ ! -d "$DESTINO/.git" ]]; then
    git clone --quiet "$REPO" "$DESTINO"
fi
chown -R "$USUARIO:$USUARIO" "$DESTINO"

paso "Instalando las tareas automáticas (copia, demo y DuckDNS)"
crontab -u "$USUARIO" "$DESTINO/deploy/crontab"

echo
echo "Listo. Ahora:"
echo "  1. Cierra la sesión y vuelve a entrar (para usar docker sin sudo)."
echo "  2. Crea $DESTINO/.env.prod (docs/guias/desplegar.md, apartado 5) y protégelo: chmod 600 .env.prod"
echo "  3. Arranca: cd $DESTINO && deploy/actualizar.sh <versión>"

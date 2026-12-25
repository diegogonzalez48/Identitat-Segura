#!/bin/bash
# Instal·la Keycloak a AlmaLinux 10. Es pot tornar a executar: no esborra res.
# Abans: /etc/keycloak/sso.crt, sso.key i empresa-ca.crt al seu lloc (L2).
set -euo pipefail
VERSIO=26.8.4
SHA256=2668ac3b86df262d3ee1356ab90610606d2648ef7f0cce7b718d62be52e9f9cd
AQUI=$(cd "$(dirname "$0")" && pwd)
[ "$(id -u)" = 0 ] || { echo "Cal ser root: sudo $0" >&2; exit 1; }
for f in sso.crt sso.key empresa-ca.crt; do
  [ -s "/etc/keycloak/$f" ] || { echo "Falta /etc/keycloak/$f (mira la L2)" >&2; exit 1; }
done

echo "1 · Paquets"
dnf install -y -q java-21-openjdk-headless postgresql-server postgresql tar gzip openssl curl

echo "2 · Baixar i comprovar Keycloak $VERSIO"
if [ ! -d "/opt/keycloak-$VERSIO" ]; then
  tmp=$(mktemp -d)
  curl -fsSL -o "$tmp/kc.tgz" "https://github.com/keycloak/keycloak/releases/download/$VERSIO/keycloak-$VERSIO.tar.gz"
  echo "$SHA256  $tmp/kc.tgz" | sha256sum -c -
  tar -xzf "$tmp/kc.tgz" -C /opt
  rm -rf "$tmp"
fi
ln -sfn "/opt/keycloak-$VERSIO" /opt/keycloak
id keycloak >/dev/null 2>&1 || useradd --system --home-dir /opt/keycloak --no-create-home --shell /sbin/nologin keycloak
mkdir -p /opt/keycloak/data

echo "3 · Secrets"
if [ ! -f /etc/keycloak/secrets.env ]; then
  umask 077
  {
    echo "KC_DB_PASSWORD=$(openssl rand -hex 24)"
    echo "KC_BOOTSTRAP_ADMIN_USERNAME=temporal"
    echo "KC_BOOTSTRAP_ADMIN_PASSWORD=$(openssl rand -hex 16)"
  } > /etc/keycloak/secrets.env
  umask 022
fi
# shellcheck source=/dev/null
. /etc/keycloak/secrets.env

echo "4 · Base de dades"
[ -f /var/lib/pgsql/data/PG_VERSION ] || PGSETUP_INITDB_OPTIONS="--auth-host=scram-sha-256" postgresql-setup --initdb
systemctl enable --now postgresql
cd /
if ! runuser -u postgres -- psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='keycloak'" | grep -q 1; then
  runuser -u postgres -- psql -q <<SQL
CREATE ROLE keycloak LOGIN PASSWORD '$KC_DB_PASSWORD';
CREATE DATABASE keycloak OWNER keycloak;
SQL
fi

echo "5 · Configuració i servei"
install -m 640 -g keycloak "$AQUI/keycloak.conf" /etc/keycloak/keycloak.conf
install -m 644 "$AQUI/keycloak.service" /etc/systemd/system/keycloak.service
chgrp keycloak /etc/keycloak /etc/keycloak/sso.key
chmod 750 /etc/keycloak
chmod 640 /etc/keycloak/sso.key
/opt/keycloak/bin/kc.sh --config-file=/etc/keycloak/keycloak.conf build
chown -R root:root "/opt/keycloak-$VERSIO"
chown -R keycloak:keycloak /opt/keycloak/data
command -v restorecon >/dev/null && restorecon -R "/opt/keycloak-$VERSIO" /etc/keycloak || true
systemctl daemon-reload
systemctl enable --now keycloak

if systemctl is-active -q firewalld; then
  firewall-cmd -q --permanent --add-port=8443/tcp
  firewall-cmd -q --reload
fi

echo "6 · Esperar que respongui"
for _ in $(seq 60); do
  if curl -fs http://127.0.0.1:9000/health/ready >/dev/null; then
    echo "LLEST: https://sso.empresa.lab:8443/admin/"
    echo "Usuari «temporal»; la contrasenya és a /etc/keycloak/secrets.env"
    exit 0
  fi
  sleep 3
done
echo "No respon. Mira: journalctl -u keycloak -n 50" >&2
exit 1

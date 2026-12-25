#!/bin/bash
# Còpia xifrada de Keycloak: la base de dades i /etc/keycloak.
# La base guarda en clar la contrasenya del compte de servei: una còpia sense xifrar és una filtració.
# Cal la clau PÚBLICA de qui custodia les còpies a /etc/keycloak/copies.pub. La privada, mai en aquest servidor.
set -euo pipefail
DESTI=${1:-/var/backups/keycloak}
CLAU=/etc/keycloak/copies.pub
[ "$(id -u)" = 0 ] || { echo "Cal ser root" >&2; exit 1; }
[ -s "$CLAU" ] || { echo "Falta $CLAU (mira la L8)" >&2; exit 1; }
umask 077
mkdir -p "$DESTI"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cd /
runuser -u postgres -- pg_dump -Fc keycloak > "$tmp/keycloak.dump"
tar -C /etc -cf "$tmp/etc-keycloak.tar" keycloak
FITXER="$DESTI/keycloak-$(date +%Y%m%d-%H%M%S).tar.gpg"
tar -C "$tmp" -cf - keycloak.dump etc-keycloak.tar | gpg --homedir "$tmp" --batch --quiet --trust-model always --encrypt --recipient-file "$CLAU" --output "$FITXER"
echo "Feta: $FITXER ($(du -h "$FITXER" | cut -f1))"

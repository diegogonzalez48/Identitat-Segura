#!/bin/bash
# A sso01: fa una còpia xifrada, esborra el regne i el recupera amb els passos de la L8.
set -euo pipefail
export GNUPGHOME=/root/custodia; mkdir -p "$GNUPGHOME"; chmod 700 "$GNUPGHOME"
gpg --batch --quiet --passphrase '' --quick-gen-key copies@empresa.lab default default 1y 2>/dev/null
gpg --armor --export copies@empresa.lab > /etc/keycloak/copies.pub
/curs/exemples/keycloak/copia.sh /root/copies
F=$(ls /root/copies/*.gpg)
/opt/keycloak/bin/kcadm.sh delete realms/empresa
D=$(mktemp -d); gpg --batch --quiet --decrypt "$F" | tar -xf - -C "$D"
systemctl stop keycloak; cd /
runuser -u postgres -- psql -q -c 'DROP DATABASE keycloak WITH (FORCE)' -c 'CREATE DATABASE keycloak OWNER keycloak'
runuser -u postgres -- pg_restore -d keycloak < "$D/keycloak.dump"
systemctl start keycloak
for _ in $(seq 60); do curl -fs http://127.0.0.1:9000/health/ready >/dev/null && break; sleep 2; done
curl -fsS --cacert /etc/keycloak/empresa-ca.crt -o /dev/null https://sso.empresa.lab:8443/realms/empresa && echo "El regne ha tornat"

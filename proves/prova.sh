#!/bin/bash
# Munta dc01 (Samba), sso01 i web01 (AlmaLinux 10) en contenidors, executa els guions del curs i ho prova tot. Cal Docker i root.
set -euo pipefail
cd "$(dirname "$0")/.."
CLAU="Prova-$(openssl rand -hex 8)"; export CLAU
T=$(mktemp -d); chmod 755 "$T"; C=$T/certs; mkdir "$C"
neteja() { docker rm -f dc01 sso01 web01 >/dev/null 2>&1 || true; docker network rm identitat >/dev/null 2>&1 || true; }
neteja; trap neteja EXIT

echo "== Certificats"
openssl req -x509 -newkey rsa:3072 -nodes -days 30 -keyout "$C/ca.key" -out "$C/ca.crt" -subj "/CN=Empresa CA" -addext "keyUsage=critical,keyCertSign,cRLSign" 2>/dev/null
for n in dc01 sso intranet tiquets; do
  openssl req -newkey rsa:2048 -nodes -keyout "$C/$n.key" -out "$C/$n.csr" -subj "/CN=$n.empresa.lab" 2>/dev/null
  openssl x509 -req -in "$C/$n.csr" -CA "$C/ca.crt" -CAkey "$C/ca.key" -CAcreateserial -days 30 -out "$C/$n.crt" -extfile <(echo "subjectAltName=DNS:$n.empresa.lab") 2>/dev/null
done
chmod 644 "$C"/*

echo "== Màquines"
docker network create --subnet 10.10.10.0/24 identitat >/dev/null
docker build -q -t dc01 proves/dc01; docker build -q -t alma -f proves/alma.Dockerfile proves
NOMS=(--add-host dc01.empresa.lab:10.10.10.10 --add-host sso.empresa.lab:10.10.10.20 --add-host intranet.empresa.lab:10.10.10.21 --add-host tiquets.empresa.lab:10.10.10.21)
docker run -d --name dc01 --hostname dc01 --network identitat --ip 10.10.10.10 --privileged -e CLAU -v "$C:/certs:ro" -v "$PWD/exemples/windows/persones.csv:/persones.csv:ro" dc01 >/dev/null
for m in sso01:20 web01:21; do
  docker run -d --name "${m%:*}" --hostname "${m%:*}.empresa.lab" --network identitat --ip "10.10.10.${m#*:}" --privileged --cgroupns=host "${NOMS[@]}" -v /sys/fs/cgroup:/sys/fs/cgroup:rw -v "$PWD:/curs:ro" -v "$C:/certs:ro" alma >/dev/null
done
for _ in $(seq 60); do docker logs dc01 2>&1 | grep -q LLEST && break; sleep 2; done
docker logs dc01 2>&1 | grep -q LLEST || { docker logs dc01; exit 1; }
sso() { docker exec -i -e CLAU "$@"; }

echo "== sso01: installa.sh"
docker exec sso01 bash -ec 'cat /etc/almalinux-release; cp /certs/ca.crt /etc/pki/ca-trust/source/anchors/; update-ca-trust; mkdir -p /etc/keycloak; cp /certs/sso.crt /certs/sso.key /etc/keycloak/; cp /certs/ca.crt /etc/keycloak/empresa-ca.crt; /curs/exemples/keycloak/installa.sh' 2>&1 | grep -v '^$'
docker exec sso01 bash -c 'systemctl is-active keycloak; systemd-analyze security keycloak --no-pager | tail -1; grep "^MemTotal" /proc/meminfo; ps -o rss= -C java' || true

echo "== Regne, domini, aplicacions i segon factor"
sso sso01 bash -ec '. /etc/keycloak/secrets.env; export TEMPORAL=$KC_BOOTSTRAP_ADMIN_PASSWORD CLAU_ADMIN=una-frase-llarga-de-prova CLAU_SVC=$CLAU; cd /curs/exemples/keycloak; ./01-regne.sh; ./02-domini.sh'
docker exec web01 bash -ec 'mkdir -p /etc/empresa; cp /certs/intranet.* /certs/tiquets.* /etc/empresa/; cp /certs/ca.crt /etc/empresa/empresa-ca.crt; /curs/exemples/web/installa-web.sh'
docker cp -q web01:/etc/empresa/mellon/sp.xml "$T/sp.xml"; docker cp -q "$T/sp.xml" sso01:/tmp/sp.xml
docker exec sso01 bash -ec 'cd /curs/exemples/keycloak; METADADES=/tmp/sp.xml SORTIDA=/root/intranet.secret ./03-apps.sh; ./04-mfa.sh'
docker cp -q sso01:/root/intranet.secret "$T/s"; docker cp -q "$T/s" web01:/etc/empresa/intranet.secret; docker exec sso01 rm /root/intranet.secret
docker exec web01 /curs/exemples/web/installa-web.sh

echo "== Proves"
for n in sso:20 intranet:21 tiquets:21; do echo "10.10.10.${n#*:} ${n%:*}.empresa.lab" >> /etc/hosts; done
export CA=$C/ca.crt DOM="docker exec dc01" SSO="docker exec sso01" COPIA=/curs/proves/prova-copia.sh
python3 proves/prova.py

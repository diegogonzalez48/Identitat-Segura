#!/bin/bash
set -e
samba-tool domain provision --realm=EMPRESA.LAB --domain=EMPRESA --adminpass="$CLAU" --server-role=dc --use-rfc2307 --option="tls enabled = yes" \
  --option="tls certfile = /certs/dc01.crt" --option="tls keyfile = /certs/dc01.key" --option="tls cafile = /certs/ca.crt" >/dev/null 2>&1
install -m 600 /certs/dc01.key /var/lib/samba/private/tls.key
sed -i 's#^\(\s*tls keyfile = \).*#\1/var/lib/samba/private/tls.key#' /etc/samba/smb.conf
samba-tool ou create OU=Empresa >/dev/null
for o in Persones Grups Serveis Baixes; do samba-tool ou create "OU=$o,OU=Empresa" >/dev/null; done
for g in g-intranet g-tiquets g-sso-admins; do samba-tool group add "$g" --groupou=OU=Grups,OU=Empresa >/dev/null; done
tail -n +2 /persones.csv | tr -d '\r' | while IFS=, read -r usuari nom cognom grups; do
  samba-tool user create "$usuari" "$CLAU" --given-name="$nom" --surname="$cognom" --mail-address="$usuari@empresa.lab" --userou="OU=Persones,OU=Empresa" >/dev/null
  for g in ${grups//;/ }; do samba-tool group addmembers "$g" "$usuari" >/dev/null; done
done
samba-tool user create svc-keycloak "$CLAU" --userou="OU=Serveis,OU=Empresa" >/dev/null
echo LLEST
exec samba -F --no-process-group

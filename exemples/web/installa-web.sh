#!/bin/bash
# web01, AlmaLinux 10: Apache amb OpenID Connect i SAML.
# Abans, a /etc/empresa: intranet.crt/.key, tiquets.crt/.key, empresa-ca.crt i intranet.secret.
set -euo pipefail
AQUI=$(cd "$(dirname "$0")" && pwd)
SSO=${SSO:-https://sso.empresa.lab:8443/realms/empresa}
E=/etc/empresa
[ "$(id -u)" = 0 ] || { echo "Cal ser root: sudo $0" >&2; exit 1; }
dnf install -y -q epel-release   # mod_auth_mellon no és als repositoris d'AlmaLinux 10: el porta EPEL
dnf install -y -q httpd mod_ssl mod_auth_openidc mod_auth_mellon openssl curl
umask 077
mkdir -p "$E/mellon"

if [ ! -f "$E/mellon/sp.key" ]; then
  tmp=$(mktemp -d)
  (cd "$tmp" && /usr/libexec/mod_auth_mellon/mellon_create_metadata.sh https://tiquets.empresa.lab/mellon/metadata https://tiquets.empresa.lab/mellon >/dev/null)
  for x in key cert xml; do mv "$tmp"/*."$x" "$E/mellon/sp.$x"; done
  rm -rf "$tmp"
  echo "Metadades de SAML fetes: $E/mellon/sp.xml. Porta-les a sso01 per a 03-apps.sh"
fi
[ -s "$E/intranet.secret" ] || [ -s "$E/intranet-secrets.conf" ] || { echo "Falta $E/intranet.secret: executa 03-apps.sh a sso01 i torna aquí"; exit 0; }

curl -fsS --cacert "$E/empresa-ca.crt" "$SSO/protocol/saml/descriptor" -o "$E/mellon/idp.xml"
if [ ! -f "$E/intranet-secrets.conf" ]; then
  { echo "OIDCClientSecret $(cat "$E/intranet.secret")"; echo "OIDCCryptoPassphrase $(openssl rand -hex 32)"; } > "$E/intranet-secrets.conf"
  rm -f "$E/intranet.secret"
fi
umask 022
# L'Apache llegeix les claus del web com a root, però les de SAML i l'autoritat amb el seu usuari.
chmod 600 "$E"/*.key "$E/intranet-secrets.conf"
chgrp apache "$E" "$E/empresa-ca.crt"
chgrp -R apache "$E/mellon"
chmod 750 "$E" "$E/mellon"
chmod 640 "$E"/mellon/* "$E/empresa-ca.crt"
mkdir -p /srv/intranet /srv/tiquets
install -m 644 "$AQUI/pagina-intranet.html" /srv/intranet/index.html
install -m 644 "$AQUI/pagina-tiquets.html" /srv/tiquets/index.html
echo '<!doctype html><html lang="ca"><meta charset="utf-8"><title>Adeu</title><h1>Has sortit</h1></html>' > /srv/intranet/adeu.html
install -m 644 "$AQUI/intranet.conf" "$AQUI/tiquets.conf" /etc/httpd/conf.d/
if command -v getenforce >/dev/null && [ "$(getenforce)" != Disabled ]; then
  setsebool -P httpd_can_network_connect on   # l'Apache ha de poder parlar amb sso01
  restorecon -R /etc/empresa /srv 2>/dev/null || true
fi
systemctl start httpd-init   # el certificat de mostra de mod_ssl: sense, httpd -t falla el primer cop
httpd -t
systemctl enable --now httpd
systemctl restart httpd
if systemctl is-active -q firewalld; then firewall-cmd -q --permanent --add-service=https; firewall-cmd -q --reload; fi
echo "LLEST: https://intranet.empresa.lab i https://tiquets.empresa.lab"

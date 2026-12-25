#!/bin/bash
# Dues aplicacions: la intranet, amb OpenID Connect, i els tiquets, amb SAML.
. "$(dirname "$0")/comu.sh"
INTRANET=${INTRANET:-https://intranet.empresa.lab}
TIQUETS=${TIQUETS:-https://tiquets.empresa.lab}
SORTIDA=${SORTIDA:-./intranet.secret}

avis "OpenID Connect: la intranet"
CID=$(kc create clients -r "$REGNE" -i -f - <<JSON
{
  "clientId": "intranet", "name": "Intranet", "protocol": "openid-connect", "publicClient": false,
  "standardFlowEnabled": true, "implicitFlowEnabled": false, "directAccessGrantsEnabled": false, "serviceAccountsEnabled": false,
  "rootUrl": "$INTRANET", "redirectUris": ["$INTRANET/oidc/torna"], "webOrigins": [],
  "fullScopeAllowed": false,
  "attributes": {
    "pkce.code.challenge.method": "S256",
    "post.logout.redirect.uris": "$INTRANET/adeu.html",
    "backchannel.logout.url": "$INTRANET/oidc/torna?logout=backchannel",
    "backchannel.logout.session.required": "true"
  },
  "protocolMappers": [{
    "name": "grups", "protocol": "openid-connect", "protocolMapper": "oidc-group-membership-mapper",
    "config": {"claim.name": "groups", "full.path": "false", "id.token.claim": "true", "access.token.claim": "false", "userinfo.token.claim": "true"}
  }]
}
JSON
)
umask 077
kc get "clients/$CID/client-secret" -r "$REGNE" --fields value --format csv --noquotes > "$SORTIDA"
avis "El secret és a $SORTIDA: porta'l al servidor web i esborra'l d'aquí"

avis "SAML: els tiquets"
[ -s "${METADADES:-}" ] || mor "Cal METADADES=fitxer.xml, el que crea mellon_create_metadata (L4)"
CERT=$(tr -d '\n\r ' < "$METADADES" | grep -oP '(?<=X509Certificate>)[^<]+' | head -1)
kc create clients -r "$REGNE" -f - <<JSON
{
  "clientId": "$TIQUETS/mellon/metadata", "name": "Tiquets", "protocol": "saml", "frontchannelLogout": true,
  "rootUrl": "$TIQUETS", "redirectUris": ["$TIQUETS/mellon/postResponse"], "fullScopeAllowed": false,
  "attributes": {
    "saml.assertion.signature": "true", "saml.server.signature": "true", "saml.client.signature": "true",
    "saml.signature.algorithm": "RSA_SHA256", "saml.signing.certificate": "$CERT", "saml.authnstatement": "true",
    "saml.force.post.binding": "true", "saml_force_name_id_format": "true", "saml_name_id_format": "username",
    "saml_assertion_consumer_url_post": "$TIQUETS/mellon/postResponse",
    "saml_single_logout_service_url_redirect": "$TIQUETS/mellon/logout"
  },
  "protocolMappers": [{
    "name": "grups", "protocol": "saml", "protocolMapper": "saml-group-membership-mapper",
    "config": {"attribute.name": "groups", "attribute.nameformat": "Basic", "full.path": "false", "single": "true"}
  }]
}
JSON

#!/bin/bash
# Talla l'accés d'una persona ara mateix. Primer desactiva-la al domini: ./05-baixa.sh marta.puig
. "$(dirname "$0")/comu.sh"
QUI=${1:-}; [ -n "$QUI" ] || mor "Ús: $0 usuari"
ID=$(kc get users -r "$REGNE" -q username="$QUI" -q exact=true --fields id --format csv --noquotes)
[ -n "$ID" ] || mor "Keycloak no coneix «$QUI»"
avis "Sessions obertes abans:"
kc get "users/$ID/sessions" -r "$REGNE" | jq -r '.[] | "  \(.ipAddress)  \([.clients[]] | join(", "))"'
avis "Tancar-les totes, i avisar les aplicacions que en saben"
kc create "users/$ID/logout" -r "$REGNE"
avis "Esborrar les claus que tenia a Keycloak (codis i passkeys)"
for c in $(kc get "users/$ID/credentials" -r "$REGNE" | jq -r '.[] | select(.type!="password") | .id'); do
  kc delete "users/$ID/credentials/$c" -r "$REGNE"
done
avis "Sessions obertes ara: $(kc get "users/$ID/sessions" -r "$REGNE" | jq length)"
avis "Estat segons el domini: enabled=$(kc get "users/$ID" -r "$REGNE" --fields enabled --format csv --noquotes)"
echo "Comprova-ho: que provi d'obrir cada aplicació. Les de SAML poden conservar la sessió fins que caduqui."

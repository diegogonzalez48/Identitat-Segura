#!/bin/bash
# Segon factor per a tothom, i passkeys per a qui en vulgui. Qui entra amb passkey no ha de posar cap codi més.
. "$(dirname "$0")/comu.sh"
FLUX=navegador-empresa
passos() { kc get "authentication/flows/$FLUX/executions" -r "$REGNE"; }
posa() { # nom del pas, requisit
  passos | jq -c --arg n "$1" --arg r "$2" '.[] | select(.displayName==$n) | .requirement=$r' | tail -1 | kc update "authentication/flows/$FLUX/executions" -r "$REGNE" -f - -n
}
command -v jq >/dev/null || mor "Cal jq: sudo dnf install jq"

if ! kc get authentication/flows -r "$REGNE" --fields alias --format csv --noquotes | grep -qx "$FLUX"; then
  avis "Copiar el flux d'entrada (l'original no es pot canviar)"
  kc create authentication/flows/browser/copy -r "$REGNE" -s newName="$FLUX"
fi
avis "Codi obligatori, tret de qui entra amb passkey"
# «user configured» només demanava el codi a qui ja el tenia: qui no l'havia activat, passava.
passos | jq -c '[.[] | select(.providerId=="conditional-user-configured")][-1] | .requirement="DISABLED"' | kc update "authentication/flows/$FLUX/executions" -r "$REGNE" -f - -n
posa "Condition - credential" REQUIRED
posa "OTP Form" REQUIRED

avis "Passkeys"
kc update "realms/$REGNE" -f - <<JSON
{
  "browserFlow": "$FLUX",
  "webAuthnPolicyPasswordlessRpEntityName": "Empresa",
  "webAuthnPolicyPasswordlessRpId": "sso.empresa.lab",
  "webAuthnPolicyPasswordlessResidentKey": "required",
  "webAuthnPolicyPasswordlessUserVerificationRequirement": "required",
  "webAuthnPolicyPasswordlessPasskeysEnabled": true
}
JSON
kc update authentication/required-actions/webauthn-register-passwordless -r "$REGNE" -s enabled=true
passos | jq -r '.[] | "\("  " * .level)\(.displayName): \(.requirement)"'

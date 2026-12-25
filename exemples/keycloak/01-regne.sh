#!/bin/bash
# El regne «empresa», amb les proteccions que Keycloak porta apagades. I un administrador de debò en lloc del temporal.
. "$(dirname "$0")/comu.sh"
ADMIN=${ADMIN:-anna.admin}
demana TEMPORAL "Contrasenya de l'usuari «temporal»"
demana CLAU_ADMIN "Contrasenya nova per a $ADMIN (15 caràcters o més)"
[ ${#CLAU_ADMIN} -ge 15 ] || mor "Massa curta"

KC_CLI_PASSWORD=$TEMPORAL kc config credentials --server "$KC_URL" --realm master --user temporal

avis "Administrador amb nom i cognoms"
if [ "$(kc get users -r master -q username="$ADMIN" -q exact=true --fields id --format csv --noquotes)" = "" ]; then
  kc create users -r master -s username="$ADMIN" -s enabled=true -s email="$ADMIN@empresa.lab" -s emailVerified=true -s firstName=Admin -s lastName=Admin
fi
ID=$(kc get users -r master -q username="$ADMIN" -q exact=true --fields id --format csv --noquotes)
# La contrasenya va per l'entrada estàndard: com a argument, la veuria qualsevol amb «ps».
printf '{"type":"password","temporary":false,"value":"%s"}' "$CLAU_ADMIN" | kc update "users/$ID/reset-password" -r master -f - -n
kc add-roles -r master --uusername "$ADMIN" --rolename admin
# A partir d'ara, segon factor obligatori per administrar.
kc update "users/$ID" -r master -s 'requiredActions=["CONFIGURE_TOTP"]'

avis "El regne «$REGNE»"
kc get "realms/$REGNE" >/dev/null 2>&1 || kc create realms -s realm="$REGNE" -s enabled=true
for r in master "$REGNE"; do
  kc update "realms/$r" -f - <<'JSON'
{
  "sslRequired": "all",
  "registrationAllowed": false,
  "resetPasswordAllowed": false,
  "rememberMe": false,
  "bruteForceProtected": true,
  "permanentLockout": false,
  "failureFactor": 5,
  "waitIncrementSeconds": 60,
  "maxFailureWaitSeconds": 900,
  "maxDeltaTimeSeconds": 43200,
  "accessTokenLifespan": 300,
  "ssoSessionIdleTimeout": 1800,
  "ssoSessionMaxLifespan": 28800,
  "revokeRefreshToken": true,
  "refreshTokenMaxReuse": 0,
  "eventsEnabled": true,
  "eventsExpiration": 7776000,
  "adminEventsEnabled": true,
  "adminEventsDetailsEnabled": true
}
JSON
done
kc update "realms/$REGNE" -s displayName="Empresa" -s internationalizationEnabled=true -s 'supportedLocales=["ca","es","en"]' -s defaultLocale=ca
echo "LLEST. Entra a $KC_URL/admin/ amb $ADMIN, configura el segon factor i DESPRÉS esborra «temporal»."

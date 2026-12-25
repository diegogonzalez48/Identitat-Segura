# shellcheck shell=bash
# Peces comunes dels guions 01 a 05. Es carrega amb «. comu.sh».
set -euo pipefail
export KC_URL=${KC_URL:-https://sso.empresa.lab:8443}
REGNE=${REGNE:-empresa}
kc() { "${KCADM:-/opt/keycloak/bin/kcadm.sh}" "$@"; }
avis() { echo "· $*"; }
mor() { echo "ERROR: $*" >&2; exit 1; }
# Demana una contrasenya sense mostrar-la. Si la variable ja té valor, no pregunta.
demana() { if [ -z "${!1:-}" ]; then read -rsp "$2: " "${1?}"; echo; fi; [ -n "${!1}" ] || mor "Buida"; }

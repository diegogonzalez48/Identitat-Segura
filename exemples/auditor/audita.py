#!/usr/bin/env python3
"""Revisa l'exportació d'un regne de Keycloak i diu què cal corregir. No es connecta enlloc.

  /opt/keycloak/bin/kcadm.sh create "realms/empresa/partial-export?exportClients=true" -o > empresa.json
  python3 audita.py empresa.json
"""
import json
import sys

PROPIS = {"account", "account-console", "admin-cli", "broker", "realm-management", "security-admin-console"}


def cert(x):
    return str(x).lower() == "true"


def regne(r):
    if r.get("sslRequired") == "none":
        yield "ALT", "Accepta connexions sense xifrar", "sslRequired: all"
    if not r.get("bruteForceProtected"):
        yield "ALT", "No limita els intents de contrasenya", "Realm settings > Security defenses > Brute force detection"
    if r.get("registrationAllowed"):
        yield "ALT", "Qualsevol es pot crear un compte", "Realm settings > Login > User registration: Off"
    if not r.get("eventsEnabled"):
        yield "MITJÀ", "No guarda qui entra ni qui falla", "Realm settings > Events > User events settings"
    if not r.get("adminEventsEnabled"):
        yield "MITJÀ", "No guarda què canvien els administradors", "Realm settings > Events > Admin events settings"
    if r.get("ssoSessionMaxLifespan", 0) > 43200:
        yield "MITJÀ", f"La sessió dura {r['ssoSessionMaxLifespan'] // 3600} hores", "Realm settings > Sessions: 8 a 10 hores"
    if r.get("accessTokenLifespan", 0) > 900:
        yield "MITJÀ", f"Els tokens duren {r['accessTokenLifespan'] // 60} minuts", "Realm settings > Tokens: 5 minuts"


def segon_factor(r):
    fluxos = {f["alias"]: f for f in r.get("authenticationFlows", [])}

    def passos(nom, vist=()):
        for e in fluxos.get(nom, {}).get("authenticationExecutions", []):
            if e.get("requirement") == "DISABLED":
                continue
            if e.get("authenticatorFlow") and e.get("flowAlias") not in vist:
                yield from passos(e["flowAlias"], (*vist, nom))
            yield nom, e

    tots = list(passos(r.get("browserFlow", "browser")))
    codi = [n for n, e in tots if e.get("authenticator") in ("auth-otp-form", "webauthn-authenticator")]
    si_en_te = {n for n, e in tots if e.get("authenticator") == "conditional-user-configured"}
    if not codi:
        yield "ALT", "No hi ha segon factor", "04-mfa.sh"
    elif all(n in si_en_te for n in codi):
        yield "ALT", "El segon factor és voluntari: qui no l'ha activat, entra només amb la contrasenya", "04-mfa.sh"


def aplicacions(r):
    for c in r.get("clients", []):
        nom, a = c.get("clientId", "?"), c.get("attributes", {})
        if nom in PROPIS or not c.get("enabled", True) or nom.endswith("-realm"):
            continue
        for u in c.get("redirectUris", []):
            if u == "*" or u.split("//")[-1].startswith("*") or (u.endswith("*") and u.count("/") <= 3):
                yield "ALT", f"{nom}: adreça de retorn massa oberta ({u})", "L'adreça exacta, sense asterisc"
            elif u.startswith("http://") and "localhost" not in u:
                yield "ALT", f"{nom}: adreça de retorn sense xifrar ({u})", "https://"
        if "*" in c.get("webOrigins", []):
            yield "MITJÀ", f"{nom}: admet peticions des de qualsevol web", "Web origins: només el seu"
        if c.get("fullScopeAllowed"):
            yield "BAIX", f"{nom}: rep tots els rols de la persona", "Client scopes > Dedicated > Full scope allowed: Off"
        if c.get("protocol") == "saml":
            if not (cert(a.get("saml.assertion.signature")) or cert(a.get("saml.server.signature"))):
                yield "ALT", f"{nom}: les respostes SAML no van signades", "Keys i Settings > Sign assertions: On"
            if not cert(a.get("saml.client.signature")):
                yield "BAIX", f"{nom}: no comprova la signatura de les peticions", "Keys > Client signature required: On"
            continue
        if c.get("directAccessGrantsEnabled"):
            yield "ALT", f"{nom}: demana la contrasenya ella mateixa i se salta el segon factor", "Direct access grants: Off"
        if c.get("implicitFlowEnabled"):
            yield "ALT", f"{nom}: flux implícit, retirat per insegur", "Implicit flow: Off"
        if c.get("standardFlowEnabled") and a.get("pkce.code.challenge.method") != "S256":
            yield "MITJÀ" if not c.get("publicClient") else "ALT", f"{nom}: sense PKCE", "Advanced > PKCE method: S256"


def directori(r):
    for d in r.get("components", {}).get("org.keycloak.storage.UserStorageProvider", []):
        c = {k: (v or [""])[0] for k, v in d.get("config", {}).items()}
        if c.get("connectionUrl", "").startswith("ldap://") and not cert(c.get("startTls")):
            yield "ALT", f"{d['name']}: les contrasenyes viatgen sense xifrar fins al domini", "ldaps://…:636"
        if c.get("editMode") == "WRITABLE":
            yield "MITJÀ", f"{d['name']}: Keycloak pot escriure al domini", "Edit mode: READ_ONLY"
        dn = c.get("bindDn", "").lower()
        if dn.startswith(("administrator", "administrador", "cn=administrator", "cn=administrador")):
            yield "ALT", f"{d['name']}: es connecta amb l'administrador del domini", "Un compte de servei sense permisos"


def audita(r):
    ordre = {"ALT": 0, "MITJÀ": 1, "BAIX": 2}
    return sorted((x for f in (regne, segon_factor, aplicacions, directori) for x in f(r)), key=lambda x: ordre[x[0]])


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    with open(sys.argv[1], encoding="utf-8") as f:
        trobat = audita(json.load(f))
    for nivell, que, com in trobat:
        print(f"[{nivell}] {que}\n        → {com}")
    print(f"\n{len(trobat)} avisos" if trobat else "Cap avís. Això no vol dir que sigui perfecte: l'auditor només mira el que sap mirar.")
    return 1 if trobat else 0


if __name__ == "__main__":
    sys.exit(main())

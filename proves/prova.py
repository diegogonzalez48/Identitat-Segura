#!/usr/bin/env python3
"""Prova de principi a fi: entra com ho faria una persona i comprova què veu cadascú. Només biblioteca estàndard.
Variables: CLAU (la de les persones), CA (autoritat), DOM i SSO (com s'executen ordres a dc01 i a sso01)."""
import base64, hashlib, hmac, html, http.cookiejar, os, re, shlex, ssl, struct, subprocess, sys, time, urllib.error, urllib.parse, urllib.request

CLAU, CA = os.environ["CLAU"], os.environ["CA"]
fets = []


def diu(que, be):
    fets.append(be)
    print(("  BÉ   " if be else "  MAL  ") + que, flush=True)


def totp(llavor):
    clau = base64.b32decode(llavor.replace(" ", "") + "=" * (-len(llavor.replace(" ", "")) % 8))
    h = hmac.new(clau, struct.pack(">Q", int(time.time()) // 30), hashlib.sha1).digest()
    o = h[-1] & 15
    return f"{(struct.unpack('>I', h[o:o + 4])[0] & 0x7fffffff) % 10**6:06d}"


class Navegador:
    llavors = {}
    usat = {}

    def __init__(self):
        self.o = urllib.request.build_opener(urllib.request.ProxyHandler({}), urllib.request.HTTPSHandler(context=ssl.create_default_context(cafile=CA)),
                                             urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
        self.o.addheaders = [("User-Agent", "Mozilla/5.0"), ("Accept", "text/html")]  # sense això, l'Apache es pensa que és un programa i respon 401

    def va(self, url, dades=None):
        try:
            r = self.o.open(url, urllib.parse.urlencode(dades).encode() if dades else None, timeout=30)
        except urllib.error.HTTPError as e:
            r = e
        cos = r.read().decode(errors="replace")
        # SAML respon amb un formulari que el navegador envia sol.
        if "SAMLResponse" in cos or 'name="SAMLRequest"' in cos:
            return self.va(self.accio(cos), self.camps(cos))
        return r.status, r.geturl(), cos

    @staticmethod
    def accio(cos):
        return html.unescape(re.search(r'<form[^>]*action="([^"]+)"', cos, re.I | re.S)[1])

    @staticmethod
    def camps(cos):
        d = {}
        for i in re.findall(r"<input[^>]*>", cos, re.I | re.S):
            a = dict((k.lower(), html.unescape(v)) for k, v in re.findall(r'(\w+)="([^"]*)"', i))
            if a.get("type", "").lower() == "hidden" and "name" in a:
                d[a["name"]] = a.get("value", "")
        return d

    def entra(self, app, qui, clau=CLAU):
        codi, url, cos = self.va(f"https://{app}.empresa.lab/")
        if 'id="kc-form-login"' in cos:
            codi, url, cos = self.va(self.accio(cos), {"username": qui, "password": clau, "credentialId": ""})
        if "kc-totp-settings-form" in cos:
            secret = self.camps(cos)["totpSecret"]
            Navegador.llavors[qui] = base64.b32encode(secret.encode()).decode().rstrip("=")
            Navegador.usat[qui] = int(time.time()) // 30
            codi, url, cos = self.va(self.accio(cos), {"totp": totp(self.llavors[qui]), "totpSecret": secret, "userLabel": "prova"})
        elif "kc-otp-login-form" in cos:
            while int(time.time()) // 30 <= Navegador.usat[qui]:  # un codi no es pot fer servir dues vegades
                time.sleep(1)
            Navegador.usat[qui] = int(time.time()) // 30
            codi, url, cos = self.va(self.accio(cos), {**self.camps(cos), "otp": totp(self.llavors[qui])})
        return codi, cos

    def dins(self, app):
        return "Hola, <b>" in self.va(f"https://{app}.empresa.lab/")[2]


def ordre(on, que):
    r = subprocess.run([*shlex.split(os.environ[on]), "bash", "-c", que], capture_output=True, text=True)
    return r.returncode, (r.stdout + r.stderr).strip()


print("Qui entra a cada lloc")
SI, NO = "entra", 403
esperat = {"marta.puig": (SI, SI), "pere.vidal": (SI, NO), "joan.roca": (NO, NO)}
nav = {}
for qui, codis in esperat.items():
    n = nav[qui] = Navegador()
    vist = tuple(SI if "Hola, <b>" in cos else codi for codi, cos in (n.entra(a, qui) for a in ("intranet", "tiquets")))
    diu(f"{qui}: intranet i tiquets {vist}", vist == codis)
diu("s'ha demanat activar el segon factor a tothom", len(Navegador.llavors) == 3)
n = Navegador()
diu("l'endemà demana el codi i entra", "Hola, <b>" in n.entra("intranet", "pere.vidal")[1])
diu("amb una contrasenya dolenta no entra", "Hola" not in Navegador().entra("intranet", "joan.roca", "no-es-aquesta")[1])

print("La baixa de la Marta")
m = nav["marta.puig"]
ordre("DOM", "samba-tool user disable marta.puig")
diu("amb el compte desactivat ja no pot entrar de nou", "Hola" not in Navegador().entra("intranet", "marta.puig")[1])
diu("però les sessions obertes continuen: intranet i tiquets", m.dins("intranet") and m.dins("tiquets"))
rc, surt = ordre("SSO", "cd /curs/exemples/keycloak && ./05-baixa.sh marta.puig")
print("\n".join("       " + x for x in surt.splitlines()))
diu("05-baixa.sh acaba bé", rc == 0)
diu("la intranet (OpenID Connect) l'ha fet fora", not m.dins("intranet"))
diu("els tiquets (SAML) encara no", m.dins("tiquets"))

print("Auditoria i còpia")
rc, _ = ordre("SSO", '/opt/keycloak/bin/kcadm.sh create "realms/empresa/partial-export?exportClients=true" -o 2>/dev/null > /tmp/r.json && python3 /curs/exemples/auditor/audita.py /tmp/r.json')
diu("l'auditor no troba res", rc == 0)
if os.environ.get("COPIA"):
    rc, surt = ordre("SSO", os.environ["COPIA"])
    print("       " + surt.replace("\n", "\n       "))
    diu("còpia xifrada i restaurada", rc == 0)
print(f"\n{sum(fets)} de {len(fets)}")
sys.exit(not all(fets))

# L4 · Una sola entrada

!!! abstract "En 1 minut"
    Dues aplicacions, dos protocols i una sola contrasenya. La intranet fa servir **OpenID Connect** i els tiquets, **SAML**. Cap de les dues veu la contrasenya, i cadascuna decideix qui hi pot entrar.

## Com es muntaran

El que ha de saber cada banda de l'altra:

| | OpenID Connect | SAML |
| --- | --- | --- |
| Keycloak necessita | L'adreça de retorn exacta | Les **metadades** de l'aplicació, amb el seu certificat |
| L'aplicació necessita | Un nom i un **secret** | Les metadades de Keycloak |
| Què viatja | Un codi d'un sol ús, i després un token | Un XML **signat** |

## 1 · Certificats per a web01

Com a la [L2](l02-keycloak.md): una clau i una petició per a `intranet.empresa.lab` i una altra per a `tiquets.empresa.lab`. Deixa-ho a `/etc/empresa/`:

```text
empresa-ca.crt   intranet.crt   intranet.key   tiquets.crt   tiquets.key
```

## 2 · Anada i tornada

```bash
# web01: instal·la l'Apache i fa les metadades de SAML
sudo ./exemples/web/installa-web.sh
```

!!! warning "SAML ja no ve amb el sistema"
    AlmaLinux 10 porta `mod_auth_openidc`, però **no** `mod_auth_mellon`: el guió el treu d'EPEL, un repositori de la comunitat. És una pista de cap on va el sector. Per a una aplicació nova, OpenID Connect.

Porta `/etc/empresa/mellon/sp.xml` a `sso01`:

```bash
# sso01: dona d'alta les dues aplicacions
METADADES=sp.xml ./exemples/keycloak/03-apps.sh
```

Porta `intranet.secret` a `web01`, com a `/etc/empresa/intranet.secret`, i **esborra'l** de `sso01`:

```bash
# web01: acaba la configuració
sudo ./exemples/web/installa-web.sh
```

![Les aplicacions a Keycloak](assets/captures/clients.png)

## 3 · Qui pot entrar

=== "Intranet (OpenID Connect)"
    ```apache
    --8<-- "exemples/web/intranet.conf"
    ```

=== "Tiquets (SAML)"
    ```apache
    --8<-- "exemples/web/tiquets.conf"
    ```

La línia que compta és `Require claim groups:g-intranet`, i a SAML `MellonCond groups g-tiquets`. Sense, hi entraria **tothom qui tingui compte**. Keycloak no ho impedeix sol.

!!! danger "🔒 Seguretat: `Require valid-user` no és autoritzar"
    És l'error més comú en posar entrada única. Tot funciona, tothom és content, i les nòmines les pot obrir qualsevol amb un compte de l'empresa.

## Comprova-ho

Amb un navegador en mode privat per persona:

| Persona | Intranet | Tiquets |
| --- | --- | --- |
| `marta.puig` | Entra | Entra, **sense tornar a escriure res** |
| `pere.vidal` | Entra | 403 |
| `joan.roca` | 403 | 403 |

![La intranet](assets/captures/intranet.png)

Obre les eines del navegador (++f12++, *Xarxa*) i segueix l'entrada de la Marta. Busca `code=` a l'adreça de retorn i, a SAML, el camp `SAMLResponse`. La contrasenya només surt en una petició, i va a `sso.empresa.lab`.

## Què hi ha de segur a les fitxes

| Opció | Valor | Què evita |
| --- | --- | --- |
| Valid redirect URIs | L'adreça exacta, sense `*` | Que el codi vagi a parar a una altra web |
| PKCE | `S256` | Que serveixi un codi robat pel camí |
| Direct access grants | Apagat | Que l'aplicació demani la contrasenya i se salti el segon factor |
| Full scope allowed | Apagat | Que l'aplicació rebi més permisos dels que necessita |
| Sign assertions, Client signature required | Encès | Respostes o peticions falsificades |
| Backchannel logout URL | La de la intranet | Que ningú es quedi dins després d'una baixa |

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `Invalid parameter: redirect_uri` | L'adreça no és idèntica | Compara-les lletra per lletra, amb `https` i la barra |
| 500 a la intranet | L'Apache no arriba a `sso01` | SELinux: `setsebool -P httpd_can_network_connect on` |
| Un programa rep 401 i el navegador no | `mod_auth_openidc` només envia a Keycloak els navegadors | Amb `curl`: `-H 'Accept: text/html'` |
| SAML: `InvalidNameIDPolicy` o bucle | Les hores no quadren | `chronyc tracking` a les dues màquines |

??? question "Repte"
    Fes que l'Anna també pugui obrir els tiquets **sense tocar ni Keycloak ni l'Apache**. On ho has fet, i per què és bo que sigui allà?

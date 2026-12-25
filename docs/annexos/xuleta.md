# A · Full de referència

## Paraules

| Paraula | Què és |
| --- | --- |
| **IdP** | Qui comprova qui ets: Keycloak, Entra ID, Google |
| **SP**, *client*, *relying party* | L'aplicació que se'n refia |
| **Token** | Un paper signat que diu qui ets, amb data de caducitat |
| **Claim**, atribut | Una dada dins del token: nom, correu, grups |
| **SSO** | Entrar un cop i obrir-ho tot |
| **MFA**, 2FA | Demanar més d'una prova |
| **Passkey** | Clau lligada a un domini. No es pot dictar ni copiar a una web falsa |
| **PKCE** | Prova que qui bescanvia el codi és qui el va demanar |
| **SCIM** | Crear i esborrar comptes entre serveis |
| **Tenant**, regne | La teva organització dins del servei |

## Ordres

| Vull… | Ordre |
| --- | --- |
| Entrar per ordres | `kcadm.sh config credentials --server https://sso.empresa.lab:8443 --realm master --user …` |
| Buscar una persona | `kcadm.sh get users -r empresa -q username=marta.puig` |
| Veure les seves sessions | `kcadm.sh get users/ID/sessions -r empresa` |
| Fer-la fora | `./05-baixa.sh marta.puig` |
| Desbloquejar tothom | `kcadm.sh delete attack-detection/brute-force/users -r empresa` |
| Últims esdeveniments | `kcadm.sh get events -r empresa -q max=20` |
| Està viu? | `curl http://127.0.0.1:9000/health/ready` |
| Registre | `journalctl -u keycloak -f` |

`kcadm.sh` és a `/opt/keycloak/bin/`.

## Adreces

| Què | On |
| --- | --- |
| Administració | `https://sso.empresa.lab:8443/admin/` |
| El compte de cadascú | `https://sso.empresa.lab:8443/realms/empresa/account/` |
| Dades d'OpenID Connect | `…/realms/empresa/.well-known/openid-configuration` |
| Metadades de SAML | `…/realms/empresa/protocol/saml/descriptor` |

## Ports

| Port | Què | Qui hi ha d'arribar |
| --- | --- | --- |
| 636 | LDAPS a `dc01` | `sso01` |
| 8443 | Keycloak | Tothom |
| 443 | Aplicacions | Tothom, **i `sso01`** per avisar de les baixes |
| 9000 | Salut i mètriques | Només el mateix `sso01` |

# L3 · Connectar-los

!!! abstract "En 1 minut"
    Keycloak llegeix les persones i els grups del domini, i cada cop que algú entra li pregunta al domini si la contrasenya és bona. **Només lectura**: si algun dia entren a Keycloak, no podran canviar el domini.

```bash
./02-domini.sh
```

Demana la contrasenya de `svc-keycloak` i acaba amb la llista del que ha trobat:

```text
· La connexió
· Els grups que comencen per «g-», i cap més
· Sincronitzar
"anna.soler","anna.soler@empresa.lab",true
"joan.roca","joan.roca@empresa.lab",true
"marta.puig","marta.puig@empresa.lab",true
"pere.vidal","pere.vidal@empresa.lab",true
"g-intranet"
"g-sso-admins"
"g-tiquets"
```

`svc-keycloak` **no hi surt**: és a una altra carpeta. Els comptes de servei no han d'entrar a cap web.

## Què ha configurat

![La connexió amb el domini](assets/captures/federacio.png)

*User federation ‣ empresa.lab*:

| Camp | Valor | Per què |
| --- | --- | --- |
| Connection URL | `ldaps://dc01.empresa.lab:636` | Xifrat i amb el nom |
| Use Truststore SPI | *Always* | Comprova el certificat |
| Edit mode | `READ_ONLY` | Una sola font: el domini |
| Users DN | `OU=Persones,OU=Empresa,…` | Ni administradors ni serveis |
| Filtre de grups | `(cn=g-*)` | *Domain Admins* no viatja a les aplicacions |
| Cache policy | 60 segons | El temps que triga a veure un canvi |

!!! tip "No surt ningú?"
    A *Users*, amb un directori connectat, la llista comença **buida**. Escriu `*` al cercador.

## La memòria de 60 segons

Keycloak recorda cada persona un minut. A les proves, en tornar a activar un compte al domini, Keycloak encara el va rebutjar una estona: `user_disabled`. Si acabes de fer un canvi, espera un minut abans de buscar
l'error.

!!! danger "🔒 Seguretat: dues proteccions que se sumen"
    Cada contrasenya dolenta a Keycloak és també un intent al domini. Si el domini bloqueja als 3 errors i Keycloak als 5, qualsevol pot **deixar fora** una persona només escrivint el seu nom. Posa el límit de Keycloak
    més baix que el del domini. `Get-ADDefaultDomainPasswordPolicy` et diu el del domini.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `Can't connect to LDAP` | DNS o certificat | Repeteix l'`ldapsearch` de la [L1](l01-domini.md) des de `sso01` |
| Surten persones però no grups | La carpeta dels grups no és aquesta | *Mappers ‣ grups ‣ LDAP Groups DN* |
| `Ja hi ha una connexió` | El guió s'ha executat dues vegades | Esborra-la a *User federation* i torna-hi |

??? question "Repte"
    Treu en Pere de `g-intranet` al domini. Quant triga Keycloak a saber-ho? Mesura-ho i escriu on ho has mirat.

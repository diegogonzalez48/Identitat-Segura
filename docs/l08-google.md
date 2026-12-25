# L8 · Google Workspace

!!! abstract "En 1 minut"
    Google també és directori i proveïdor d'identitat. Molts centres el tenen **gratis** amb Education Fundamentals. Fa bé l'entrada única i el segon factor, però l'accés segons l'equip o el lloc és de pagament.

!!! note "Teoria"
    No s'ha provat en un Workspace. Dades de desembre de 2026: comprova-les a la [bibliografia](bibliografia.md).

## El que ja has fet, amb el seu nom

| Al laboratori | A Google |
| --- | --- |
| Regne | El compte de Google Workspace, amb el teu domini |
| Carpetes del domini | **Unitats organitzatives**: professorat, alumnat, administració |
| Grups `g-…` | Grups de Google |
| Client SAML | *Apps ‣ Web and mobile apps ‣ Add custom SAML app* |
| Client OpenID Connect | Un client OAuth a Google Cloud |
| Auditor | *Security health page*, a les edicions de pagament |

Una unitat organitzativa decideix **quins serveis i normes** té una persona. Cada persona és en una de sola, i pot ser a molts grups.

## Què dona cada edició d'educació

| | Fundamentals (gratuïta) | Standard i Plus |
| --- | --- | --- |
| Entrada única amb SAML i OIDC | Sí | Sí |
| Verificació en dos passos i claus de seguretat | Sí | Sí |
| **LDAP segur**, per a equips i serveis antics | Sí | Sí |
| Accés segons l'equip i el lloc | **No** | Sí |
| Eina d'investigació i pàgina d'estat de seguretat | **No** | Sí |

## Per on començar en un centre

1. **Verificació en dos passos obligatòria** per a administració i professorat, amb passkey o clau. Per a l'alumnat, segons l'edat i si té mòbil.
2. **Dos superadministradors**, amb comptes a part dels de cada dia, i un tercer d'emergència amb clau física.
3. *Security ‣ API controls*: decidir **quines aplicacions** poden demanar dades. És per on s'escapen, amb un «Permet» de més.
4. Compartir fora del domini a Drive: tancat per defecte a l'alumnat.
5. Amb menors, les aplicacions que no hagis configurat queden bloquejades. Autoritza-les una a una, i amb protecció de dades.

## LDAP segur

Serveix perquè un tallafocs o un Linux preguntin a Google com si fos un domini. S'identifica amb un **certificat** i té dues pegues:

- **No demana el segon factor.** Qui tingui la contrasenya, entra.
- El certificat és a cada equip. Si l'usuari n'és administrador, se'l pot emportar.

## La baixa, a Google

1. *Directory ‣ Users ‣ Suspend user*. No esborris: amb el compte s'esborren els fitxers.
2. *Reset sign-in cookies*, per tancar les sessions.
3. A la fitxa de seguretat, revocar **contrasenyes d'aplicació** i **aplicacions connectades**.
4. Traspassar els fitxers i, passat el termini que marqui el centre, esborrar.

## Google o Microsoft?

Per a un centre que ja té Google i pocs Windows, no cal muntar res més: Google **ja és** el directori. L'[ampliació A2](ampliacio/a2-google-ubuntu.md) ho aplica a equips amb Ubuntu.

??? question "Comprova què has après"
    1. Un centre amb Fundamentals vol que l'administració només entri des del centre. Pot?
    2. Per què suspendre és millor que esborrar?

    ??? success "Solució"
        1. No amb eines de Google: és accés segons el context, de Standard cap amunt. Pot exigir claus de seguretat, que protegeixen més.
        2. Es pot desfer, i no es perden els fitxers ni els registres.

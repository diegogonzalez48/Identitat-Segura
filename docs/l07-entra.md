# L7 · Microsoft Entra ID

!!! abstract "En 1 minut"
    Entra ID és el servei d'identitat de Microsoft 365 i Azure. Fa la feina del teu Keycloak **i** del directori, però al núvol, i hi afegeix una cosa que tu no pots tenir: veu atacs contra milions de comptes. Ja en
    saps més del que et penses.

!!! note "Teoria"
    Aquesta lliçó no s'ha provat en un tenant. Les funcions i les llicències canvien: comprova-les a la [bibliografia](bibliografia.md). Data de les dades: desembre de 2026.

## No és Active Directory al núvol

| | Active Directory | Entra ID |
| --- | --- | --- |
| On és | Al teu servidor | Al núvol de Microsoft |
| Parla | LDAP i Kerberos | OpenID Connect, SAML, SCIM i una API (Graph) |
| S'organitza en | Carpetes i boscos | Una llista plana i grups |
| Governa els equips amb | Directives de grup (GPO) | Intune, que és un altre producte |
| Si falla internet | Continua | Ningú entra |

El **tenant** és la teva organització dins d'Entra ID: el teu regne, però a casa d'un altre.

## El que ja has fet, amb el seu nom

| Al laboratori | A Entra ID |
| --- | --- |
| Regne `empresa` | Tenant |
| Client | *App registration* i *Enterprise application* |
| `Require claim groups:…` | *Assignment required* i assignar grups |
| Flux `navegador-empresa` | *Security defaults* o accés condicional |
| Passkeys | Passkeys (FIDO2), Windows Hello, Authenticator |
| `anna.admin` | Rols d'administració, i PIM per tenir-los només una estona |
| `05-baixa.sh` | *Block sign in* i *Revoke sessions* |
| Connexió amb el domini | Entra Connect Sync o Cloud Sync |

## Les llicències decideixen la seguretat

| | Free | P1 | P2 |
| --- | --- | --- | --- |
| Entrada única i segon factor | Sí | Sí | Sí |
| *Security defaults*: segon factor per a tothom, tot o res | Sí | — | — |
| **Accés condicional** | No | **Sí** | Sí |
| Accés segons el **risc** de la persona o de l'entrada | No | No | **Sí** |
| Rols d'administrador temporals (PIM) | No | No | **Sí** |

P1 ve amb Microsoft 365 Business Premium i E3; P2, amb E5. Amb la gratuïta, **activa almenys *Security defaults***.

## Accés condicional

Són normes de tipus «**si** passa això, **aleshores** demana allò»:

| Si… | Aleshores… |
| --- | --- |
| Qualsevol persona, a qualsevol aplicació | Segon factor |
| Un administrador | Només passkey o clau FIDO2 |
| Un protocol antic (IMAP, POP amb contrasenya) | Bloquejar: no sap demanar segon factor |
| Un equip que no és de l'empresa | Només pel navegador, sense baixar fitxers |
| Entrada amb **codi de dispositiu** | Bloquejar, tret d'on calgui de debò |

L'última fila importa. El codi de dispositiu serveix per a televisors i impressores: escrius un codi en una altra pantalla. Un correu que diu «entra a microsoft.com/devicelogin i escriu aquest codi» fa que la
persona, **a la web autèntica i amb el seu segon factor**, doni accés a qui li ha enviat.

!!! danger "🔒 Seguretat: que no et quedis fora"
    Dos **comptes d'emergència**, només al núvol, amb clau FIDO2, en un lloc tancat i **exclosos** de les normes. Amb un avís si algú els fa servir. I prova cada norma nova en mode *Report-only* abans d'engegar-la.

## El model híbrid

La majoria d'empreses tenen les dues coses:

```text
   Active Directory ──▶ Entra Connect Sync o Cloud Sync ──▶ Entra ID ──▶ Microsoft 365
   (aquí es creen)      (només en aquesta direcció)         (aquí s'entra)
```

| Com es comprova la contrasenya | Què fa | Quan |
| --- | --- | --- |
| **Sincronitzar el hash** (PHS) | Entra ID en té un derivat i ho comprova ell | **Gairebé sempre.** Funciona encara que caigui la teva oficina |
| Passar la pregunta (PTA) | Entra ID ho demana a un agent a casa teva | Si una norma prohibeix pujar el hash |
| Federar | Entra ID envia la persona a un altre IdP | Casos concrets. Si cau l'IdP, cau Microsoft 365 |

| | Connect Sync | Cloud Sync |
| --- | --- | --- |
| Què s'instal·la | Un servidor amb base de dades | Un agent lleuger, i en pots posar tres |
| On es configura | Al servidor | Al núvol |
| Per a | Casos complexos | Començar de nou |

Dos detalls si ho vols muntar:

- **`empresa.lab` no serveix.** Cal un domini públic verificat; si no, tothom queda com a `…@empresa.onmicrosoft.com`.
- Microsoft recomana Windows Server 2025 o 2022 per a l'agent de Cloud Sync, però la seva pàgina encara té un apartat que no esmenta el 2025. Comprova-ho el dia que ho facis.

### I amb Keycloak pel mig?

| Combinació | Va bé? |
| --- | --- |
| Tots dos llegeixen el mateix domini i cadascun porta les seves aplicacions | Sí. Hi ha dues portes i dos segons factors |
| **Keycloak accepta Entra ID** com a proveïdor | Sí, és la bona per tenir una sola porta |
| Entra ID envia la gent a Keycloak | Es pot, però si cau Keycloak no hi ha correu |

## La baixa, a Entra ID

```powershell
Connect-MgGraph -Scopes User.ReadWrite.All, User.RevokeSessions.All
Update-MgUser -UserId marta.puig@exemple.cat -AccountEnabled:$false
Revoke-MgUserSignInSession -UserId marta.puig@exemple.cat
```

El mateix problema que al teu laboratori: els tokens ja donats duren una estona, normalment prop d'una hora. Outlook, Teams i SharePoint ho saben gairebé a l'instant, perquè fan **avaluació contínua**; una aplicació
SAML d'un tercer, no.

En un entorn híbrid, desactiva-la **al domini i també al núvol**: la sincronització triga.

??? question "Comprova què has après"
    1. L'empresa té la llicència gratuïta i vol demanar segon factor només fora de l'oficina. Pot?
    2. Per què els comptes d'emergència no poden ser del domini sincronitzat?

    ??? success "Solució"
        1. No. Això és accés condicional, i cal P1. Amb la gratuïta, *Security defaults* i per a tothom.
        2. Perquè si el problema és el domini, o l'han atacat, tampoc no servirien.
